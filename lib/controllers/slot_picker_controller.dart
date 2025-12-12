import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:prova_dart/model/campo.dart';
import 'package:prova_dart/model/slot.dart';

class SlotPickerController {
  final Campo campo;

  SlotPickerController({required this.campo});

  List<Slot> generaSlot(DateTime selectedDate) {
    List<Slot> slots = [];

    DateTime start = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      campo.orarioApertura.hour,
      campo.orarioApertura.minute,
    );

    DateTime end = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      campo.orarioChiusura.hour,
      campo.orarioChiusura.minute,
    );

    while (start.isBefore(end)) {
      slots.add(Slot(start: start));
      start = start.add(const Duration(minutes: 30));
    }

    return slots;
  }
  
}