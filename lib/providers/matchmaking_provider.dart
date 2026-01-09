import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class MatchmakingProvider extends ChangeNotifier {
  bool isOnline = false;

  void toggleOnline() {
    isOnline = !isOnline;
    notifyListeners();
  }
  
  //aggiorna lo stato isOnline in base al conteggio delle disponibilità
  void updateOnlineStatus(int availabilityCount) {
    final shouldBeOnline = availabilityCount > 0;
    if (isOnline != shouldBeOnline) {
      isOnline = shouldBeOnline;
      notifyListeners();
    }
  }

  Stream<QuerySnapshot> get myAvailabilities {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Stream.empty();
    
    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);

    return FirebaseFirestore.instance
        .collection('users') 
        .doc(user.uid)
        .collection('disponibilita')
        .where('data', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfToday))
        .orderBy('data')
        .snapshots();
  }

  //elimina tutte le disponibilità passate dal database
  Future<void> deletePastAvailabilities() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);

    try {
      final pastDocs = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('disponibilita')
          .where('data', isLessThan: Timestamp.fromDate(startOfToday))
          .get();

      //elimina tutti i documenti passati
      for (var doc in pastDocs.docs) {
        await doc.reference.delete();
      }

      if (pastDocs.docs.isNotEmpty) {
        //? print('Eliminate ${pastDocs.docs.length} disponibilità passate');
      }
    } catch (e) {
      //? print('Errore eliminazione disponibilità passate: $e');
    }
  }

  //Ritorna String? (null = successo, Testo = errore)
  Future<String?> addDisponibilita({
    required DateTime data,
    required TimeOfDay oraInizio,
    required TimeOfDay oraFine,
    required String sport,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return "Errore utente non loggato";

    //FORMATTAZIONE DATI INPUT
    final dataStr = DateFormat('dd/MM/yyyy').format(data);
    final startStr = "${oraInizio.hour.toString().padLeft(2,'0')}:${oraInizio.minute.toString().padLeft(2,'0')}";
    final endStr = "${oraFine.hour.toString().padLeft(2,'0')}:${oraFine.minute.toString().padLeft(2,'0')}";

    final newStart = DateTime(data.year, data.month, data.day, oraInizio.hour, oraInizio.minute);
    final newEnd = DateTime(data.year, data.month, data.day, oraFine.hour, oraFine.minute);

    try {
      //CONTROLLO VALIDITÀ ORARI
      if (newStart.isBefore(DateTime.now())) {
        return "Non puoi inserire una disponibilità nel passato.\nScegli un orario futuro.";
      }
      //CONTROLLO CONFLITTO INVITI ACCETTATI
      final conflittiInviti = await FirebaseFirestore.instance
          .collection('inviti')
          .where('toUserId', isEqualTo: user.uid)
          .where('stato', isEqualTo: 'accepted')
          .where('dataPartita', isEqualTo: dataStr) 
          .get();

      for (var doc in conflittiInviti.docs) {
        final matchData = doc.data();
        try {
          final oraInvitoStr = matchData['oraInizio'] as String; 
          final parts = oraInvitoStr.split(':');
          final invHour = int.parse(parts[0]);
          final invMinute = int.parse(parts[1]);

          final invStart = DateTime(data.year, data.month, data.day, invHour, invMinute);
          final invEnd = invStart.add(const Duration(minutes: 60)); 

          if (newStart.isBefore(invEnd) && newEnd.isAfter(invStart)) {
            return "Hai già accettato un invito per una partita alle $oraInvitoStr!";
          }
        } catch (e) {
          continue;
        }
      }

      // CONTROLLO CONFLITTO PRENOTAZIONI MIE
      final startOfDay = DateTime(data.year, data.month, data.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      //collectionGroup per cercare ovunque
      final conflittiPrenotazioni = await FirebaseFirestore.instance
          .collectionGroup('prenotazioni') 
          .where('userId', isEqualTo: user.uid)
          .where('start', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('start', isLessThan: Timestamp.fromDate(endOfDay))
          .get();
      
      for (var doc in conflittiPrenotazioni.docs) {
        if (!doc.reference.path.contains('campi')) {
          continue; 
        }

        final pData = doc.data();
        final pStart = (pData['start'] as Timestamp).toDate();
        final pEnd = (pData['end'] as Timestamp).toDate();

        //sovrapposizione:
        if (newStart.isBefore(pEnd) && newEnd.isAfter(pStart)) {
          final orarioOccupato = "${pStart.hour}:${pStart.minute.toString().padLeft(2,'0')} - ${pEnd.hour}:${pEnd.minute.toString().padLeft(2,'0')}";
          return "Hai già prenotato un campo in questo orario ($orarioOccupato)!";
        }
      }

      // CONTROLLO CONFLITTO DISPONIBILITÀ ESISTENTI (stessa giornata)
      final disponibilitaEsistenti = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('disponibilita')
          .where('data', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('data', isLessThan: Timestamp.fromDate(endOfDay))
          .get();

      for (var doc in disponibilitaEsistenti.docs) {
        final dispData = doc.data();
        try {
          final existingStartStr = dispData['oraInizio'] as String;
          final existingEndStr = dispData['oraFine'] as String;
          
          final existingStartParts = existingStartStr.split(':');
          final existingEndParts = existingEndStr.split(':');
          
          final existingStart = DateTime(data.year, data.month, data.day,
              int.parse(existingStartParts[0]), int.parse(existingStartParts[1]));
          final existingEnd = DateTime(data.year, data.month, data.day,
              int.parse(existingEndParts[0]), int.parse(existingEndParts[1]));

          // Sovrapposizione
          if (newStart.isBefore(existingEnd) && newEnd.isAfter(existingStart)) {
            return "Hai già una disponibilità in questo orario ($existingStartStr - $existingEndStr)!";
          }
        } catch (e) {
          continue;
        }
      }

      //SALVATAGGIO DELLA DISPONIBILITÀ
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('disponibilita')
          .add({
        'data': Timestamp.fromDate(data),
        'oraInizio': startStr, 
        'oraFine': endStr,
        'sport': sport,
        'userEmail': user.email, 
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!isOnline) {
        isOnline = true;
        notifyListeners();
      }

      return null; // NULL = SUCCESSO

    } catch (e) {
      if (e.toString().contains('failed-precondition') || e.toString().contains('index')) {
        //?  print("ERRORE INDICE: $e");
      }
      return "Errore di connessione: $e";
    }
  }

  Future<void> deleteDisponibilita(String docId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('disponibilita')
        .doc(docId)
        .delete();
  }
}