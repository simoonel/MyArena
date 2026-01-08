import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../model/prenotazione.dart';
import '../model/slot.dart';
import '../model/campo.dart';
import '../services/notification_service.dart';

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
    
    String? bookingId;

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
      bookingId = bookingRef.id;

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

    // 🔔 4. INVIA NOTIFICA ALL'AMMINISTRATORE
    if (campo.gestoreId != null && campo.gestoreId!.isNotEmpty) {
      final dateStr = DateFormat('dd/MM/yyyy').format(start);
      final timeStr = DateFormat('HH:mm').format(start);
      
      await NotificationService.saveNotificationToFirestore(
        userId: campo.gestoreId!,
        titolo: '🏟️ Nuova Prenotazione',
        messaggio: '${campo.nome} - $dateStr alle $timeStr',
        tipo: 'prenotazione',
        prenotazioneId: bookingId,
      );
    }
  }


  void pianificaPromemoria(Prenotazione p) {
    if (!p.isFuture) return;

    final reminderTime = p.start.subtract(const Duration(hours: 1));

    // 🔔 QUI in futuro:
    // Firebase Cloud Function
    // o local notification
  }

  /// Modifica una prenotazione esistente con un nuovo slot/data
  Future<void> modificaPrenotazione({
    required Prenotazione oldPrenotazione,
    required Slot newSlot,
  }) async {
    final newStart = newSlot.start;
    final newEnd = newStart.add(const Duration(minutes: 60));

    final campoRef = _firestore.collection('campi').doc(oldPrenotazione.campoId);
    final userRef = _firestore.collection('users').doc(oldPrenotazione.userId);

    await _firestore.runTransaction((transaction) async {
      final prenotazioniCampoRef = campoRef.collection('prenotazioni');

      // 1. CONTROLLO CONFLITTI (escludendo la prenotazione corrente)
      final conflictQuery = await prenotazioniCampoRef
          .where('start', isLessThan: Timestamp.fromDate(newEnd))
          .where('end', isGreaterThan: Timestamp.fromDate(newStart))
          .get();

      for (var doc in conflictQuery.docs) {
        if (doc.id != oldPrenotazione.id) {
          throw Exception("Slot già prenotato da un'altra partita");
        }
      }

      // 2. AGGIORNA IN CAMPI/PRENOTAZIONI
      transaction.update(
        prenotazioniCampoRef.doc(oldPrenotazione.id),
        {
          'start': Timestamp.fromDate(newStart),
          'end': Timestamp.fromDate(newEnd),
        },
      );

      // 3. AGGIORNA IN USERS/PRENOTAZIONI
      transaction.update(
        userRef.collection('prenotazioni').doc(oldPrenotazione.id),
        {
          'start': Timestamp.fromDate(newStart),
          'end': Timestamp.fromDate(newEnd),
        },
      );
    });

    // 4. ELIMINA INVITI COLLEGATI (fuori dalla transazione)
    final invitiSnapshot = await _firestore
        .collection('inviti')
        .where('prenotazioneId', isEqualTo: oldPrenotazione.id)
        .get();

    final batch = _firestore.batch();
    for (var doc in invitiSnapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
