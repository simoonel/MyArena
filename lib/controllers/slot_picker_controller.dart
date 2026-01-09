import 'package:flutter/material.dart';
import 'package:prova_dart/model/campo.dart';
import 'package:prova_dart/model/slot.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/prenotazione.dart';

class SlotPickerController {
  final Campo campo;

  SlotPickerController({required this.campo});

  List<Slot> generaSlot(DateTime selectedDate) {
    List<Slot> slots = [];

    //stringa "09:00" in numeri interi (9 e 0)
    // Campo Apertura
    final openParts = campo.orarioApertura.split(':');
    final int openHour = int.parse(openParts[0]);
    final int openMinute = int.parse(openParts[1]);

    // Campo Chiusura
    final closeParts = campo.orarioChiusura.split(':');
    final int closeHour = int.parse(closeParts[0]);
    final int closeMinute = int.parse(closeParts[1]);

    //creazione oggetti DateTime per apertura e chiusura
    DateTime start = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      openHour,
      openMinute,
    );

    DateTime end = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      closeHour,
      closeMinute,
    );

    //modalita notte
    // se chiude alle 01:00 (numero minore di 09:00), significa che chiude il giorno dopo
    if (end.isBefore(start)) {
      end = end.add(const Duration(days: 1));
    }

    //generazione slot
    while (start.isBefore(end)) {
      slots.add(Slot(start: start));
      start = start.add(const Duration(minutes: 60)); // slot di 60 minuti
    }
    return slots;
  }

  Future<List<Prenotazione>> caricaPrenotazioniGiorno(DateTime day) async {
    final startDay = DateTime(day.year, day.month, day.day);
    final endDay = startDay.add(const Duration(days: 1));

    final snapshot = await FirebaseFirestore.instance
        .collection('campi')
        .doc(campo.id)
        .collection('prenotazioni')
        .where('start', isGreaterThanOrEqualTo: Timestamp.fromDate(startDay))
        .where('start', isLessThan: Timestamp.fromDate(endDay))
        .get();

    return snapshot.docs
        .map(
          (d) => Prenotazione.fromFirestore(
            d.data() as Map<String, dynamic>,
            d.id,
          ),
        )
        .toList();
  }

  Future<List<Slot>> generaSlotDisponibili(
    DateTime selectedDate, {
    String? excludeBookingId,
  }) async {
    final slots = generaSlot(selectedDate);
    final prenotazioni = await caricaPrenotazioniGiorno(selectedDate);

    return slots.where((slot) {
      // nasconde slot passati o entro l'ora attuale
      final now = DateTime.now();
      final cutoff = DateTime(now.year, now.month, now.day, now.hour + 1);

      if (slot.start.isBefore(cutoff)) {
        return false;
      }

      for (final p in prenotazioni) {
        //salta la prenotazione da escludere (se in modifica)
        if (excludeBookingId != null && p.id == excludeBookingId) {
          continue;
        }

        final slotEnd = slot.start.add(const Duration(minutes: 60));
        final overlap = slot.start.isBefore(p.end) && slotEnd.isAfter(p.start);

        if (overlap) return false; // slot OCCUPATO
      }
      return true; // slot LIBERO
    }).toList();
  }
}
