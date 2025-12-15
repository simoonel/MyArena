import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/prenotazione.dart';
import '../model/slot.dart';
import '../model/campo.dart';

class PrenotazioneController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> prenota({
    required Campo campo,
    required Slot slot,
    required String userId,
  }) async {
    final start = slot.start;
    final end = start.add(const Duration(minutes: 60));

    final campoRef = _firestore.collection('campi').doc(campo.id);
    final userRef = _firestore.collection('users').doc(userId);

    await _firestore.runTransaction((transaction) async {
      final prenotazioniCampoRef = campoRef.collection('prenotazioni');

      // 🔴 1. CONTROLLO CONFLITTI
      final conflictQuery = await prenotazioniCampoRef
          .where('start', isLessThan: Timestamp.fromDate(end))
          .where('end', isGreaterThan: Timestamp.fromDate(start))
          .get();

      if (conflictQuery.docs.isNotEmpty) {
        throw Exception("Slot già prenotato");
      }

      // 🔴 2. CREA BOOKING ID
      final bookingRef = prenotazioniCampoRef.doc();

      final prenotazione = Prenotazione(
        id: bookingRef.id,
        campoId: campo.id,
        campoNome: campo.nome,
        start: start,
        end: end,
        userId: userId,
      );

      // 🔴 3. SCRITTURA DOPPIA
      transaction.set(
        campoRef.collection('prenotazioni').doc(bookingRef.id),
        prenotazione.toFirestore(),
      );

      transaction.set(
        userRef.collection('prenotazioni').doc(bookingRef.id),
        prenotazione.toFirestore(),
      );
    });
  }

  void pianificaPromemoria(Prenotazione p) {
    if (!p.isFuture) return;

    final reminderTime = p.start.subtract(const Duration(hours: 1));

    // 🔔 QUI in futuro:
    // Firebase Cloud Function
    // o local notification
  }
}
