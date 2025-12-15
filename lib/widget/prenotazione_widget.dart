import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../model/prenotazione.dart';
import '../screens/campo_dettaglio_screen.dart';


class PrenotazioneWidget extends StatelessWidget {
  final Prenotazione prenotazione;

  const PrenotazioneWidget({
    super.key,
    required this.prenotazione,
  });

  @override
  Widget build(BuildContext context) {
    final date = DateFormat('dd/MM/yyyy').format(prenotazione.start);
    final time = DateFormat('HH:mm').format(prenotazione.start);

    return AdaptiveListTile(
      leading: const Icon(Icons.sports_soccer),
      title: Text(prenotazione.campoNome),
      subtitle: Text("$date • $time"),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CampoDettaglioScreen(
              campoId: prenotazione.campoId,
            ),
          ),
        );
      },
    );
  }
}

