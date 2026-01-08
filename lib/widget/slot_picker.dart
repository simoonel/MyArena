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
    // 1. Inizializziamo il controller con il campo corrente
    controller = SlotPickerController(campo: widget.campo);
    // 2. Generiamo gli slot per la data iniziale
    _loadSlots();
  }

  // 3. Questo metodo è FONDAMENTALE: se cambi data nel calendario padre,
  // questo widget deve accorgersene e rigenerare gli orari.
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
  
  /// Controlla se questo slot è quello della prenotazione attuale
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
      height: 50, // Altezza della striscia orizzontale
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: slots.length,
        itemBuilder: (context, index) {
          final slot = slots[index];
          final isSelected = slot == _selectedSlot;
          final isCurrentBooking = _isCurrentBookingSlot(slot);

          // Formattiamo l'ora (es. 18:00)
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
                ? null // 🚫 Non permettere selezione dello slot attuale
                : () {
                    setState(() {
                      if (_selectedSlot == slot) {
                        // 🔥 DESELEZIONE
                        _selectedSlot = null;
                        widget.onSlotSelected(null);
                      } else {
                        // 🔥 SELEZIONE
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






// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:prova_dart/model/campo.dart';
// import 'package:prova_dart/model/slot.dart';

// class SlotPicker extends StatefulWidget {
//   final Campo campo;

//   const SlotPicker({super.key, required this.campo});

//   @override
//   State<SlotPicker> createState() => _SlotPickerState();
// }

// class _SlotPickerState extends State<SlotPicker> {
//   DateTime selectedDate = DateTime.now();
//   List<Slot> slots = [];

//   late List<DateTime> days; // oggi → +2 mesi
//   late ScrollController dayScrollController;

//   @override
//   void initState() {
//     super.initState();
//     generaSlot();
//     dayScrollController = ScrollController();

//     days = List.generate(60, (i) => DateTime.now().add(Duration(days: i)));
//   }

//   void generaSlot() {
//     slots.clear();

//     DateTime start = DateTime(
//       selectedDate.year,
//       selectedDate.month,
//       selectedDate.day,
//       widget.campo.orarioApertura.hour,
//       widget.campo.orarioApertura.minute,
//     );

//     DateTime end = DateTime(
//       selectedDate.year,
//       selectedDate.month,
//       selectedDate.day,
//       widget.campo.orarioChiusura.hour,
//       widget.campo.orarioChiusura.minute,
//     );

//     while (start.isBefore(end)) {
//       slots.add(Slot(start: start));
//       start = start.add(const Duration(minutes: 30));
//     }

//     /// 👉 QUI IN FUTURO CARICHERAI DA FIREBASE GLI SLOT OCCUPATI
//     setState(() {});
//     print("Apertura: ${widget.campo.orarioApertura}");
//     print("Chiusura: ${widget.campo.orarioChiusura}");
//   }

//   void prenotaSlot(int index) {
//     if (index + 2 >= slots.length) return;

//     if (slots[index].occupato ||
//         slots[index + 1].occupato ||
//         slots[index + 2].occupato) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text("Slot non disponibile")));
//       return;
//     }

//     setState(() {
//       slots[index].occupato = true;
//       slots[index + 1].occupato = true;
//       slots[index + 2].occupato = true;
//     });

//     /// 👉 QUI:
//     /// salva prenotazione su Firestore
//   }

//   @override
//   Widget build(BuildContext context) {
//     return GridView.builder(
//       physics: const NeverScrollableScrollPhysics(), // 👈 IMPORTANTISSIMO
//       padding: const EdgeInsets.all(16),
//       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: 4,
//         childAspectRatio: 2.3,
//         crossAxisSpacing: 8,
//         mainAxisSpacing: 8,
//       ),
//       itemCount: slots.length,
//       itemBuilder: (_, index) {
//         final slot = slots[index];

//         return GestureDetector(
//           onTap: slot.occupato ? null : () => prenotaSlot(index),
//           child: Container(
//             alignment: Alignment.center,
//             decoration: BoxDecoration(
//               color: slot.occupato ? Colors.grey : Colors.green,
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Text(
//               "${slot.start.hour.toString().padLeft(2, '0')}:${slot.start.minute.toString().padLeft(2, '0')}",
//               style: const TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

/*import 'package:flutter/material.dart';
import 'package:prova_dart/model/campo.dart';
import 'package:prova_dart/model/slot.dart';

class SlotPicker extends StatefulWidget {
  final Campo campo;

  const SlotPicker({super.key, required this.campo});

  @override
  State<SlotPicker> createState() => _SlotPickerState();
}

class _SlotPickerState extends State<SlotPicker> {
  late List<DateTime> days;
  late ScrollController dayScrollController;

  @override
  void initState() {
    super.initState();

    dayScrollController = ScrollController();

    // oggi → +2 mesi
    days = List.generate(60, (i) => DateTime.now().add(Duration(days: i)));
  }

  List<Slot> generaSlotPerGiorno(DateTime day) {
    final List<Slot> slots = [];

    DateTime start = DateTime(
      day.year,
      day.month,
      day.day,
      widget.campo.orarioApertura.hour,
      widget.campo.orarioApertura.minute,
    );

    DateTime end = DateTime(
      day.year,
      day.month,
      day.day,
      widget.campo.orarioChiusura.hour,
      widget.campo.orarioChiusura.minute,
    );

    while (start.isBefore(end)) {
      slots.add(Slot(start: start));
      start = start.add(const Duration(minutes: 30));
    }

    return slots;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        //icona calendario
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              icon: const Icon(Icons.calendar_month),
              onPressed: _openCalendar,
            ),
          ),
        ),

        Expanded(
          child: ListView.builder(
            controller: dayScrollController,
            scrollDirection: Axis.horizontal,
            itemCount: days.length,
            itemBuilder: (context, index) {
              final day = days[index];
              final slots = generaSlotPerGiorno(day);

              return _DayColumn(day: day, slots: slots);
            },
          ),
        ),
      ],
    );
  }

  void _openCalendar() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );

    if (picked == null) return;

    final index = days.indexWhere(
      (d) =>
          d.year == picked.year &&
          d.month == picked.month &&
          d.day == picked.day,
    );

    if (index != -1) {
      dayScrollController.animateTo(
        index * 150,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
      );
    }
  }
}

//colonna per giorno
class _DayColumn extends StatelessWidget {
  final DateTime day;
  final List<Slot> slots;

  const _DayColumn({required this.day, required this.slots});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          Text(
            "${_weekday(day)} ${day.day} ${_month(day)}",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: ListView.builder(
              itemCount: slots.length,
              itemBuilder: (_, i) {
                final slot = slots[i];
                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: slot.occupato ? Colors.grey : Colors.green,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    "${slot.start.hour.toString().padLeft(2, '0')}:${slot.start.minute.toString().padLeft(2, '0')}",
                    style: const TextStyle(color: Colors.white),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _weekday(DateTime d) {
    const days = ["Lun", "Mar", "Mer", "Gio", "Ven", "Sab", "Dom"];
    return days[d.weekday - 1];
  }

  String _month(DateTime d) {
    const months = [
      "gen",
      "feb",
      "mar",
      "apr",
      "mag",
      "giu",
      "lug",
      "ago",
      "set",
      "ott",
      "nov",
      "dic",
    ];
    return months[d.month - 1];
  }
}
*/