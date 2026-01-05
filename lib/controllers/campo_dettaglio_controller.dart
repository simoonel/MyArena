import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../model/campo.dart';
import '../model/slot.dart';

class CampoDettaglioController {
  final Campo campo;

  CampoDettaglioController({required this.campo});

  Widget buildImage() {
    if (campo.fotoUrl.isEmpty) {
      return Container(
        height: 220,
        color: Colors.grey.shade300,
        // child: const Icon(Icons.image, size: 80),
      );
    }
    return Image.network(
      campo.fotoUrl,
      height: 220,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {  //se la foto non è presente
        return Padding(padding: const EdgeInsets.only(top:40));
      },
    );
  }

  // 🔹 DATA PICKER
  Future<DateTime?> pickDate({
    required BuildContext context,
    required DateTime currentDate,
  }) async {
    final now = DateTime.now();

    return await showDatePicker(
      context: context,
      initialDate: currentDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
      locale: const Locale('it', 'IT'),
    );
  }

  // 🔹 FORMATTA DATA PER UI
  String formatDate(DateTime date) {
    return DateFormat('EEE d MMM', 'it_IT').format(date);
  }

  // 🔹 FORMATTA ORA SLOT
  String formatSlotTime(Slot slot) {
    return DateFormat('HH:mm').format(slot.start);
  }

  // 🔹 PRENOTAZIONE (per ora fake, poi Firebase)
  void prenota({
    required BuildContext context,
    required DateTime selectedDate,
    required Slot selectedSlot,
  }) {
    final giorno = DateFormat('dd/MM').format(selectedDate);
    final ora = formatSlotTime(selectedSlot);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Conferma"),
        content: Text("Vuoi prenotare per il $giorno alle ore $ora?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Annulla"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Prenotazione inviata!")),
              );
            },
            child: const Text("Conferma"),
          ),
        ],
      ),
    );
  }
}

// import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:prova_dart/model/campo.dart';
// import 'package:prova_dart/widget/slot_picker.dart';

// class CampoDettaglioController {
//   final Campo campo;

//   CampoDettaglioController({required this.campo});
//   Widget buildImage() {
//     if (campo.fotoUrl.isEmpty) {
//       return Container(
//         height: 220,
//         color: Colors.grey.shade300,
//         child: const Icon(Icons.image, size: 80),
//       );
//     }

//     return Image.network(
//       campo.fotoUrl,
//       height: 220,
//       width: double.infinity,
//       fit: BoxFit.cover,
//       errorBuilder: (_, __, ___) {
//         return Container(
//           // height: 220,
//           // color: Colors.grey.shade300,
//           // child: const Icon(Icons.broken_image, size: 80),
//         );
//       },
//     );
//   }
// }
