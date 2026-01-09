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

      //CONTROLLO CONFLITTI SULLO STESSO CAMPO
      final conflictQuery = await prenotazioniCampoRef
          .where('start', isLessThan: Timestamp.fromDate(end))
          .where('end', isGreaterThan: Timestamp.fromDate(start))
          .get();

      if (conflictQuery.docs.isNotEmpty) {
        throw Exception("Slot già prenotato");
      }

      //CONTROLLO CONFLITTI PER LO STESSO UTENTE (su qualsiasi campo)
      final userConflictQuery = await _firestore
          .collectionGroup('prenotazioni')
          .where('userId', isEqualTo: userId)
          .get();

      for (var doc in userConflictQuery.docs) {
        // Salta se non è una prenotazione valida (path deve contenere 'campi')
        if (!doc.reference.path.contains('campi')) continue;
        
        final data = doc.data();
        final existingStart = (data['start'] as Timestamp).toDate();
        final existingEnd = (data['end'] as Timestamp).toDate();
        
        // Verifica sovrapposizione: newStart < existingEnd AND newEnd > existingStart
        final hasOverlap = start.isBefore(existingEnd) && end.isAfter(existingStart);
        
        if (hasOverlap) {
          throw Exception("Hai già una prenotazione in questo orario");
        }
      }

      //CONTROLLO CONFLITTI CON INVITI ACCETTATI
      final dataStr = DateFormat('dd/MM/yyyy').format(start);
      final conflittiInviti = await _firestore
          .collection('inviti')
          .where('toUserId', isEqualTo: userId)
          .where('stato', isEqualTo: 'accepted')
          .where('dataPartita', isEqualTo: dataStr)
          .get();

      for (var doc in conflittiInviti.docs) {
        final invData = doc.data();
        try {
          final oraInvitoStr = invData['oraInizio'] as String;
          final parts = oraInvitoStr.split(':');
          final invHour = int.parse(parts[0]);
          final invMinute = int.parse(parts[1]);

          final invStart = DateTime(start.year, start.month, start.day, invHour, invMinute);
          final invEnd = invStart.add(const Duration(minutes: 60));

          if (start.isBefore(invEnd) && end.isAfter(invStart)) {
            throw Exception("Hai già accettato un invito per questo orario ($oraInvitoStr)");
          }
        } catch (e) {
          if (e.toString().contains('Hai già accettato')) rethrow;
        }
      }

      //CONTROLLO CONFLITTI CON DISPONIBILITÀ MATCHMAKING
      final startOfDay = DateTime(start.year, start.month, start.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final disponibilitaQuery = await _firestore
          .collection('users')
          .doc(userId)
          .collection('disponibilita')
          .where('data', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('data', isLessThan: Timestamp.fromDate(endOfDay))
          .get();

      for (var doc in disponibilitaQuery.docs) {
        final dispData = doc.data();
        try {
          final oraInizioStr = dispData['oraInizio'] as String;
          final oraFineStr = dispData['oraFine'] as String;
          
          final inizioParts = oraInizioStr.split(':');
          final fineParts = oraFineStr.split(':');
          
          final dispStart = DateTime(start.year, start.month, start.day, 
              int.parse(inizioParts[0]), int.parse(inizioParts[1]));
          final dispEnd = DateTime(start.year, start.month, start.day, 
              int.parse(fineParts[0]), int.parse(fineParts[1]));

          if (start.isBefore(dispEnd) && end.isAfter(dispStart)) {
            throw Exception("Hai una disponibilità matchmaking in questo orario ($oraInizioStr - $oraFineStr). Rimuovila prima di prenotare.");
          }
        } catch (e) {
          if (e.toString().contains('disponibilità matchmaking')) rethrow;
        }
      }

      //CREA BOOKING ID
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

      //SCRITTURA DOPPIA
      transaction.set(
        campoRef.collection('prenotazioni').doc(bookingRef.id),
        prenotazione.toFirestore(),
      );

      transaction.set(
        userRef.collection('prenotazioni').doc(bookingRef.id),
        prenotazione.toFirestore(),
      );
    });

    //INVIA NOTIFICA ALL'AMMINISTRATORE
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

  //  --servirebbe versione plus a firebase--
  // void pianificaPromemoria(Prenotazione p) {
  //   if (!p.isFuture) return;
  //   final reminderTime = p.start.subtract(const Duration(hours: 1));
  //   
  // }

  // modifica una prenotazione esistente con un nuovo slot/data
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

      //CONTROLLO CONFLITTI SULLO STESSO CAMPO
      final conflictQuery = await prenotazioniCampoRef
          .where('start', isLessThan: Timestamp.fromDate(newEnd))
          .where('end', isGreaterThan: Timestamp.fromDate(newStart))
          .get();

      for (var doc in conflictQuery.docs) {
        if (doc.id != oldPrenotazione.id) {
          throw Exception("Slot già prenotato da un'altra partita");
        }
      }

      //CONTROLLO CONFLITTI CON ALTRE PRENOTAZIONI DELL'UTENTE (su altri campi)
      final userConflictQuery = await _firestore
          .collectionGroup('prenotazioni')
          .where('userId', isEqualTo: oldPrenotazione.userId)
          .get();

      for (var doc in userConflictQuery.docs) {
        // Salta la prenotazione corrente e quelle non valide
        if (doc.id == oldPrenotazione.id) continue;
        if (!doc.reference.path.contains('campi')) continue;
        
        final data = doc.data();
        final existingStart = (data['start'] as Timestamp).toDate();
        final existingEnd = (data['end'] as Timestamp).toDate();
        
        final hasOverlap = newStart.isBefore(existingEnd) && newEnd.isAfter(existingStart);
        
        if (hasOverlap) {
          throw Exception("Hai già una prenotazione in questo orario");
        }
      }

      //CONTROLLO CONFLITTI CON INVITI ACCETTATI
      final dataStr = DateFormat('dd/MM/yyyy').format(newStart);
      final conflittiInviti = await _firestore
          .collection('inviti')
          .where('toUserId', isEqualTo: oldPrenotazione.userId)
          .where('stato', isEqualTo: 'accepted')
          .where('dataPartita', isEqualTo: dataStr)
          .get();

      for (var doc in conflittiInviti.docs) {
        final invData = doc.data();
        try {
          final oraInvitoStr = invData['oraInizio'] as String;
          final parts = oraInvitoStr.split(':');
          final invHour = int.parse(parts[0]);
          final invMinute = int.parse(parts[1]);

          final invStart = DateTime(newStart.year, newStart.month, newStart.day, invHour, invMinute);
          final invEnd = invStart.add(const Duration(minutes: 60));

          if (newStart.isBefore(invEnd) && newEnd.isAfter(invStart)) {
            throw Exception("Hai già accettato un invito per questo orario ($oraInvitoStr)");
          }
        } catch (e) {
          if (e.toString().contains('Hai già accettato')) rethrow;
        }
      }

      //CONTROLLO CONFLITTI CON DISPONIBILITÀ MATCHMAKING
      final startOfDay = DateTime(newStart.year, newStart.month, newStart.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final disponibilitaQuery = await _firestore
          .collection('users')
          .doc(oldPrenotazione.userId)
          .collection('disponibilita')
          .where('data', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('data', isLessThan: Timestamp.fromDate(endOfDay))
          .get();

      for (var doc in disponibilitaQuery.docs) {
        final dispData = doc.data();
        try {
          final oraInizioStr = dispData['oraInizio'] as String;
          final oraFineStr = dispData['oraFine'] as String;
          
          final inizioParts = oraInizioStr.split(':');
          final fineParts = oraFineStr.split(':');
          
          final dispStart = DateTime(newStart.year, newStart.month, newStart.day, 
              int.parse(inizioParts[0]), int.parse(inizioParts[1]));
          final dispEnd = DateTime(newStart.year, newStart.month, newStart.day, 
              int.parse(fineParts[0]), int.parse(fineParts[1]));

          if (newStart.isBefore(dispEnd) && newEnd.isAfter(dispStart)) {
            throw Exception("Hai una disponibilità matchmaking in questo orario ($oraInizioStr - $oraFineStr). Rimuovila prima di modificare.");
          }
        } catch (e) {
          if (e.toString().contains('disponibilità matchmaking')) rethrow;
        }
      }

      //AGGIORNA IN CAMPI/PRENOTAZIONI
      transaction.update(
        prenotazioniCampoRef.doc(oldPrenotazione.id),
        {
          'start': Timestamp.fromDate(newStart),
          'end': Timestamp.fromDate(newEnd),
        },
      );

      //AGGIORNA IN USERS/PRENOTAZIONI
      transaction.update(
        userRef.collection('prenotazioni').doc(oldPrenotazione.id),
        {
          'start': Timestamp.fromDate(newStart),
          'end': Timestamp.fromDate(newEnd),
        },
      );
    });

    //ELIMINA INVITI COLLEGATI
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
