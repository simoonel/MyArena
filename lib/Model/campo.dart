import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';

class Campo {
  final String id;
  final String nome;
  final String indirizzo;
  final String citta;
  final double prezzo;
  final String descrizione;
  // 🔥 MODIFICA 1: Usiamo String per gli orari, non DateTime!
  final String orarioApertura; 
  final String orarioChiusura;
  final String fotoUrl;
  final double latitudine;
  final double longitudine;
  final String tipologia;
  final String? gestoreId; // ID dell'amministratore del campo

  Campo({
    required this.id,
    required this.nome,
    required this.indirizzo,
    required this.citta,
    required this.prezzo,
    required this.descrizione,
    required this.orarioApertura,
    required this.orarioChiusura,
    required this.fotoUrl,
    required this.latitudine,
    required this.longitudine,
    required this.tipologia,
    this.gestoreId,
  });

  // Carica da Firestore
  factory Campo.fromFirestore(Map<String, dynamic> data, String id) {
    
    // Helper per convertire numeri (legge int, double e stringhe numeriche)
    double toDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    // Helper per gli orari: legge SIA Stringhe CHE Timestamp
    String parseOrario(dynamic value, String defaultTime) {
      if (value == null) return defaultTime;
      // Se è già stringa ("09:00"), la usa
      if (value is String) return value;
      // Se è un Timestamp vecchio, lo converte in stringa HH:mm
      if (value is Timestamp) {
        DateTime d = value.toDate();
        String h = d.hour.toString().padLeft(2, '0');
        String m = d.minute.toString().padLeft(2, '0');
        return "$h:$m";
      }
      return defaultTime;
    }

    return Campo(
      id: id,
      // Gestisce varianti di nomi (maiuscole/minuscole)
      nome: data['nome'] ?? data['Nome'] ?? 'Senza nome',
      indirizzo: data['indirizzo'] ?? 'Indirizzo non disponibile',
      
      // Gestisce "città" con o senza accento
      citta: data['città'] ?? data['citta'] ?? '',
      
      prezzo: toDouble(data['prezzo']),
      descrizione: data['descrizione'] ?? '',
      
      // 🔥 Qui avviene la correzione fondamentale
      orarioApertura: parseOrario(data['orarioApertura'] ?? data['apertura'], "09:00"),
      orarioChiusura: parseOrario(data['orarioChiusura'] ?? data['chiusura'], "23:00"),
      
      fotoUrl: data['fotoUrl'] ?? "",
      latitudine: toDouble(data['latitudine']),
      longitudine: toDouble(data['longitudine']),
      
      // Gestisce "tipologia" e "Tipologia"
      tipologia: data['tipologia'] ?? data['Tipologia'] ?? "Tutti",
      // Legge sia 'gestoreId' che 'id_creatore' per compatibilità
      gestoreId: data['gestoreId'] ?? data['id_creatore'],
    );
  }

  // 🔥 Metodo per calcolare la distanza dall’utente
  double distanzaDa(double latUtente, double lonUtente) {
    const R = 6371000; // raggio terra in metri

    double dLat = (latitudine - latUtente) * (pi / 180);
    double dLon = (longitudine - lonUtente) * (pi / 180);

    double a = 
      sin(dLat / 2) * sin(dLat / 2) +
      cos(latUtente * (pi / 180)) *
      cos(latitudine * (pi / 180)) *
      sin(dLon / 2) * sin(dLon / 2);

    double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return R * c; // distanza in metri
  }
}