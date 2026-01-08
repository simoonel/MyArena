import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../model/prenotazione.dart';

class OrganizzatoreController {
  final Prenotazione prenotazione;

  OrganizzatoreController({required this.prenotazione});

  // Recupera i dati dell'organizzatore da Firestore
  Future<Map<String, dynamic>?> getOrganizzatoreData() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(prenotazione.userId) // userId contiene l'organizzerId per gli inviti
          .get();

      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      debugPrint("Errore caricamento organizzatore: $e");
      return null;
    }
  }

  // Getters per i dati
  String get nomeCompleto {
    return ""; // Sarà popolato dopo il caricamento
  }

  String formatNomeCompleto(Map<String, dynamic>? data) {
    if (data == null) return "Organizzatore sconosciuto";
    final nome = data['nome'] ?? '';
    final cognome = data['cognome'] ?? '';
    return "$nome $cognome".trim();
  }

  String getTelefono(Map<String, dynamic>? data) {
    return data?['telefono'] ?? 'Non disponibile';
  }

  String getEmail(Map<String, dynamic>? data) {
    return data?['email'] ?? '';
  }
}