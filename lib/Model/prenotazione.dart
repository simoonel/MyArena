import 'package:cloud_firestore/cloud_firestore.dart';

class Prenotazione {
  final String id;
  final String campoId;
  final String campoNome;
  final DateTime start;
  final DateTime end;
  final String userId;

  Prenotazione({
    required this.id,
    required this.campoId,
    required this.campoNome,
    required this.start,
    required this.end,
    required this.userId,
  });

  factory Prenotazione.fromFirestore(Map<String, dynamic> data, String id) {
    return Prenotazione(
      id: id,
      campoId: data['campoId'],
      campoNome: data['campoNome'],
      start: (data['start'] as Timestamp).toDate(),
      end: (data['end'] as Timestamp).toDate(),
      userId: data['userId'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'campoId': campoId,
      'campoNome': campoNome,
      'start': Timestamp.fromDate(start),
      'end': Timestamp.fromDate(end),
      'userId': userId,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  bool get isFuture => start.isAfter(DateTime.now());

  Duration get timeToStart => start.difference(DateTime.now());
}
