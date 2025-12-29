import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Aggiungi intl nel pubspec.yaml se manca
import '../model/prenotazione.dart';
import '../screens/prenotazione_dettaglio_screen.dart'; // Importa la nuova schermata

class PrenotazioneWidget extends StatelessWidget {
  final Prenotazione prenotazione;

  const PrenotazioneWidget({
    super.key,
    required this.prenotazione,
  });

  @override
  Widget build(BuildContext context) {
    // Usiamo il package intl per formattare i DateTime del tuo modello
    final dateStr = DateFormat('dd/MM/yyyy').format(prenotazione.start);
    final timeStart = DateFormat('HH:mm').format(prenotazione.start);
    final timeEnd = DateFormat('HH:mm').format(prenotazione.end);

    return AdaptiveListTile(
      leading: const Icon(Icons.sports_soccer),
      title: Text(prenotazione.campoNome),
      // Mostriamo data e intervallo orario
      subtitle: Text("$dateStr • $timeStart - $timeEnd"),
      trailing: const Icon(Icons.chevron_right), // Indicatore che è cliccabile
      onTap: () {
        // Navigazione alla pagina di dettaglio
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PrenotazioneDettaglioScreen(
              prenotazione: prenotazione,
            ),
          ),
        );
      },
    );
  }
}