import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';

class Campo {
  final String id;
  final String nome;
  final String indirizzo;
  final String citta;
  final double prezzo;
  final String descrizione;
  final DateTime orarioApertura;
  final DateTime orarioChiusura;
  final String fotoUrl;
  final double latitudine;
  final double longitudine;
  final String tipologia;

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
  });

  // 🔥 Factory per caricare da Firestore
  factory Campo.fromFirestore(Map<String, dynamic> data, String id) {
  return Campo(
    id: id,
    nome: data['nome'] ?? 'Senza nome',
    indirizzo: data['indirizzo'] ?? 'Indirizzo non disponibile',
    citta: data['citta'] ?? '',
    prezzo: (data['prezzo'] ?? 0).toDouble(),
    descrizione: data['descrizione'] ?? '',
    orarioApertura: (data['orarioApertura'] as Timestamp?)?.toDate() ?? DateTime.now(),
    orarioChiusura: (data['orarioChiusura'] as Timestamp?)?.toDate() ?? DateTime.now(),
    fotoUrl: data['fotoUrl'] ?? "",
    latitudine: (data['latitudine'] ?? 0).toDouble(),
    longitudine: (data['longitudine'] ?? 0).toDouble(),
    tipologia: data['tipologia'] ?? "Tutti",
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
