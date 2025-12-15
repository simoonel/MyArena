import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:prova_dart/model/campo.dart';
import 'package:prova_dart/widget/slot_picker.dart';
import '../controllers/campo_dettaglio_controller.dart';

class CampoDettaglioScreen extends StatelessWidget {
  final Campo campo;

  const CampoDettaglioScreen({super.key, required this.campo});

  @override
  Widget build(BuildContext context) {
    final CampoDettaglioController controller = CampoDettaglioController(
      campo: campo,
    );
    return AdaptiveScaffold(
      appBar: AdaptiveAppBar(useNativeToolbar: true),

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Text(
                    "Prenota il tuo campo",
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      controller.buildImage(),
                      Text(
                        campo.nome,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(campo.indirizzo),
                      const SizedBox(height: 6),
                      Text("€${campo.prezzo} / 90 min"),
                      const SizedBox(height: 12),
                      Text(campo.descrizione),
                    ],
                  ),
                ),

                const Divider(),
                //slot picker
                Expanded(child: SlotPicker(campo: campo)),
              ],
            );
          },
        ),
      ),
    );
  }
}
