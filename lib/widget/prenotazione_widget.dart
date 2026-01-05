import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart'; // Import per SVG
import 'package:intl/intl.dart'; 
import 'package:provider/provider.dart'; // Per accedere ai campi
import '../model/prenotazione.dart';
import '../providers/campi_provider.dart'; // Per cercare il campo
import '../model/campo.dart';
import '../screens/prenotazione_dettaglio_screen.dart';

class PrenotazioneWidget extends StatelessWidget {
  final Prenotazione prenotazione;

  const PrenotazioneWidget({
    super.key,
    required this.prenotazione,
  });

  @override
  Widget build(BuildContext context) {
    // 1. Cerchiamo il campo corrispondente per sapere la sua tipologia
    final campiProvider = Provider.of<CampiProvider>(context, listen: false);
    final campo = campiProvider.campi.firstWhere(
      (c) => c.id == prenotazione.campoId,
      orElse: () => Campo(
        id: "",
        nome: "",
        indirizzo: "",
        citta: "", 
        prezzo: 0,
        descrizione: "",
        orarioApertura: "",
        orarioChiusura: "",
        fotoUrl: "",
        latitudine: 0,
        longitudine: 0,
        tipologia: "calcio_5", // Default se non trovato
      ),
    );

    // 2. Determiniamo icona e colore in base alla tipologia
    String assetPath;
    Color sportColor;

    switch (campo.tipologia.toLowerCase()) {
      case 'calcio_5':
        assetPath = 'assets/images/calcio.svg';
        sportColor = Colors.green;
        break;
      case 'basket':
        assetPath = 'assets/images/basket.svg';
        sportColor = Colors.orange;
        break;
      case 'tennis':
        assetPath = 'assets/images/tennis.svg';
        sportColor = Colors.lime;
        break;
      case 'padel':
        assetPath = 'assets/images/padel.svg';
        sportColor = Colors.blue;
        break;
      default:
        assetPath = 'assets/images/tutti.svg';
        sportColor = Colors.grey;
    }

    final dateStr = DateFormat('dd/MM/yyyy').format(prenotazione.start);
    final timeStart = DateFormat('HH:mm').format(prenotazione.start);
    final timeEnd = DateFormat('HH:mm').format(prenotazione.end);

    return Card(
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: sportColor.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
          child: SvgPicture.asset(
            assetPath,
            width: 24,
            height: 24,
            colorFilter: ColorFilter.mode(sportColor, BlendMode.srcIn),
          ),
        ),
        title: Text(prenotazione.campoNome),
        subtitle: Text("$dateStr • $timeStart - $timeEnd"),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PrenotazioneDettaglioScreen(
                prenotazione: prenotazione,
              ),
            ),
          );
        },
      ),
    );
  }
}