import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Assicurati di avere questo import
import '../model/campo.dart';
import '../model/slot.dart';
import '../controllers/slot_picker_controller.dart'; // Importa il controller che abbiamo appena sistemato

class SlotPicker extends StatefulWidget {
  final Campo campo;
  final DateTime selectedDate;
  final Function(Slot?) onSlotSelected;
  
  /// Se fornito, evidenzia questo slot in blu (prenotazione attuale da modificare)
  final DateTime? currentBookingStart;
  
  /// Se fornito, esclude questa prenotazione dal controllo conflitti
  final String? excludeBookingId;

  const SlotPicker({
    super.key,
    required this.campo,
    required this.selectedDate,
    required this.onSlotSelected,
    this.currentBookingStart,
    this.excludeBookingId,
  });

  @override
  State<SlotPicker> createState() => _SlotPickerState();
}

class _SlotPickerState extends State<SlotPicker> {
  late SlotPickerController controller;
  List<Slot> slots = [];
  Slot? _selectedSlot;

  @override
  void initState() {
    super.initState();
    //inizializza il controller con il campo corrente
    controller = SlotPickerController(campo: widget.campo);
    //genera gli slot per la data iniziale
    _loadSlots();
  }

  //rigenera gli orari.
  @override
  void didUpdateWidget(covariant SlotPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDate != widget.selectedDate) {
      _selectedSlot = null; // Resetta la selezione se cambi giorno
      _loadSlots();
    }
  }

  void _loadSlots() async {
    final disponibili = await controller.generaSlotDisponibili(
      widget.selectedDate,
      excludeBookingId: widget.excludeBookingId,
    );

    setState(() {
      slots = disponibili;
    });
  }
  
  // Controlla se questo slot è quello della prenotazione attuale
  bool _isCurrentBookingSlot(Slot slot) {
    if (widget.currentBookingStart == null) return false;
    return slot.start.hour == widget.currentBookingStart!.hour &&
           slot.start.minute == widget.currentBookingStart!.minute &&
           slot.start.day == widget.currentBookingStart!.day &&
           slot.start.month == widget.currentBookingStart!.month &&
           slot.start.year == widget.currentBookingStart!.year;
  }

  @override
  Widget build(BuildContext context) {
    if (slots.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Text("Nessun orario disponibile per questa data."),
      );
    }

    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: slots.length,
        itemBuilder: (context, index) {
          final slot = slots[index];
          final isSelected = slot == _selectedSlot;
          final isCurrentBooking = _isCurrentBookingSlot(slot);

          //formatta l'ora
          final orarioString = DateFormat('HH:mm').format(slot.start);
          
          // Determina colore: blu = prenotazione attuale, verde = selezionato, grigio = disponibile
          Color backgroundColor;
          Color borderColor;
          Color textColor;
          
          if (isSelected) {
            backgroundColor = Colors.green;
            borderColor = Colors.green;
            textColor = Colors.white;
          } else if (isCurrentBooking) {
            backgroundColor = Colors.blue;
            borderColor = Colors.blue;
            textColor = Colors.white;
          } else {
            backgroundColor = Colors.grey[200]!;
            borderColor = Colors.grey[400]!;
            textColor = Colors.black87;
          }

          return GestureDetector(
            onTap: isCurrentBooking
                ? null //Non permettere selezione dello slot attuale
                : () {
                    setState(() {
                      if (_selectedSlot == slot) {
                        //DESELEZIONE
                        _selectedSlot = null;
                        widget.onSlotSelected(null);
                      } else {
                        //SELEZIONE
                        _selectedSlot = slot;
                        widget.onSlotSelected(slot);
                      }
                    });
                  },

            child: Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor),
              ),
              alignment: Alignment.center,
              child: Text(
                orarioString,
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}