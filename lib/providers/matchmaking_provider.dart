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

  Stream<QuerySnapshot> get myAvailabilities {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Stream.empty();

    return FirebaseFirestore.instance
        .collection('users') 
        .doc(user.uid)
        .collection('disponibilita')
        .orderBy('data')
        .snapshots();
  }

  // 🔄 MODIFICA: Ora ritorna String? (null = successo, Testo = errore)
  Future<String?> addDisponibilita({
    required DateTime data,
    required TimeOfDay oraInizio,
    required TimeOfDay oraFine,
    required String sport,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return "Errore utente non loggato";

    // 1. FORMATTAZIONE DATI INPUT
    final dataStr = DateFormat('dd/MM/yyyy').format(data);
    final startStr = "${oraInizio.hour.toString().padLeft(2,'0')}:${oraInizio.minute.toString().padLeft(2,'0')}";
    final endStr = "${oraFine.hour.toString().padLeft(2,'0')}:${oraFine.minute.toString().padLeft(2,'0')}";

    final newStart = DateTime(data.year, data.month, data.day, oraInizio.hour, oraInizio.minute);
    final newEnd = DateTime(data.year, data.month, data.day, oraFine.hour, oraFine.minute);

    try {
      // ---------------------------------------------------------
      // 🔥 1. CONTROLLO PASSATO
      // ---------------------------------------------------------
      if (newStart.isBefore(DateTime.now())) {
        return "Non puoi inserire una disponibilità nel passato.\nScegli un orario futuro.";
      }

      // ---------------------------------------------------------
      // 2. CONTROLLO CONFLITTO A: INVITI ACCETTATI
      // ---------------------------------------------------------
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

      // ---------------------------------------------------------
      // 3. CONTROLLO CONFLITTO B: PRENOTAZIONI MIE
      // ---------------------------------------------------------
      final startOfDay = DateTime(data.year, data.month, data.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final conflittiPrenotazioni = await FirebaseFirestore.instance
          .collection('prenotazioni')
          .where('userId', isEqualTo: user.uid)
          .where('start', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('start', isLessThan: Timestamp.fromDate(endOfDay))
          .get();
      
      for (var doc in conflittiPrenotazioni.docs) {
        final pData = doc.data();
        final pStart = (pData['start'] as Timestamp).toDate();
        final pEnd = (pData['end'] as Timestamp).toDate();

        if (newStart.isBefore(pEnd) && newEnd.isAfter(pStart)) {
          return "Hai già prenotato un campo in questo orario!";
        }
      }

      // ---------------------------------------------------------
      // 4. SALVATAGGIO
      // ---------------------------------------------------------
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

      return null; // NULL = SUCCESSO (Nessun errore)

    } catch (e) {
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