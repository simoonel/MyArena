import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart'; // Fondamentale per formattare le date

class MatchmakingProvider extends ChangeNotifier {
  bool isOnline = false; // stato globale switch

  void toggleOnline() {
    isOnline = !isOnline;
    notifyListeners();
  }

  // STREAM: Ascolta le disponibilità dentro la sottocollezione dell'utente
  Stream<QuerySnapshot> get myAvailabilities {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Stream.empty();

    // PERCORSO: users -> UID -> disponibilita
    return FirebaseFirestore.instance
        .collection('users') 
        .doc(user.uid)
        .collection('disponibilita')
        .orderBy('data')
        .snapshots();
  }

  // AGGIUNGI DISPONIBILITÀ (Ritorna true se successo, false se conflitto)
  Future<bool> addDisponibilita({
    required DateTime data,
    required TimeOfDay oraInizio,
    required TimeOfDay oraFine,
    required String sport,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;

    // 1. FORMATTAZIONE DATI
    // La data deve coincidere col formato salvato negli inviti ("dd/MM/yyyy")
    final dataStr = DateFormat('dd/MM/yyyy').format(data);
    
    // Gli orari devono avere lo zero davanti (es. "09:00") per i confronti corretti
    final startStr = "${oraInizio.hour.toString().padLeft(2,'0')}:${oraInizio.minute.toString().padLeft(2,'0')}";
    final endStr = "${oraFine.hour.toString().padLeft(2,'0')}:${oraFine.minute.toString().padLeft(2,'0')}";

    try {
      // 2. CONTROLLO CONFLITTI
      // Verifichiamo se esiste un invito ACCETTATO per questo giorno
      final conflittiSnapshot = await FirebaseFirestore.instance
          .collection('inviti')
          .where('toUserId', isEqualTo: user.uid)
          .where('stato', isEqualTo: 'accepted') // Solo partite confermate
          .where('dataPartita', isEqualTo: dataStr) // Stesso giorno
          .get();

      // Controlliamo se l'orario coincide (Semplificazione: basta che inizi alla stessa ora)
      for (var doc in conflittiSnapshot.docs) {
        final matchData = doc.data();
        // Se l'orario di inizio è lo stesso, c'è un conflitto
        if (matchData['oraInizio'] == startStr) {
          print("CONFLITTO RILEVATO: Hai già una partita alle $startStr");
          return false; // Blocca l'inserimento
        }
      }

      // 3. SALVATAGGIO (Se non ci sono conflitti)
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

      // Attiva lo switch visivo se era spento
      if (!isOnline) {
        isOnline = true;
        notifyListeners();
      }

      return true; // Successo

    } catch (e) {
      print("ERRORE INSERIMENTO: $e");
      return false; // Errore generico
    }
  }

  // ELIMINA DISPONIBILITÀ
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