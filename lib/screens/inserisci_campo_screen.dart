import 'package:flutter/material.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import '../controllers/inserisci_campo_controller.dart'; 

class InserisciCampo extends StatefulWidget {
  const InserisciCampo({super.key});

  @override
  State<InserisciCampo> createState() => _InserisciCampoState();
}

class _InserisciCampoState extends State<InserisciCampo> {
  // Creiamo l'istanza del controller
  final controller = InserisciCampoController();

  @override
  void initState() {
    super.initState();
    controller.init();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      // Nota: Ho messo const Text(...) nel titolo per sicurezza
      appBar: const AdaptiveAppBar(title: "Nuovo Campo"),
      
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, child) {
          
          if (controller.isLoading) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }

          return GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(), // Chiude tastiera se clicchi fuori
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    "Dettagli Struttura",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),

                  AdaptiveTextField(
                    placeholder: "Nome del Campo (es. San Siro)",
                    controller: controller.nomeController,
                  ),
                  const SizedBox(height: 16),

                  AdaptiveTextField(
                    placeholder: "Città (es. Milano)",
                    controller: controller.cittaController,
                  ),
                  const SizedBox(height: 16),

                  AdaptiveTextField(
                    placeholder: "Indirizzo completo",
                    controller: controller.indirizzoController,
                  ),
                  const SizedBox(height: 16),

                  AdaptiveTextField(
                    placeholder: "Prezzo all'ora (Euro)",
                    controller: controller.prezzoController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                  const SizedBox(height: 16),

                  // Qui usiamo il controller "tipologia" per salvare lo sport
                  AdaptiveTextField(
                    placeholder: "Sport (es. Calcio a 5, Padel)",
                    controller: controller.tipologiaController,
                  ),
                  const SizedBox(height: 16),

                  AdaptiveTextField(
                    placeholder: "Link immagine (opzionale)",
                    controller: controller.immagineController,
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: AdaptiveTextField(
                          placeholder: "Apertura (09:00)",
                          controller: controller.aperturaController,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AdaptiveTextField(
                          placeholder: "Chiusura (23:00)",
                          controller: controller.chiusuraController,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  AdaptiveTextField(
                    placeholder: "Descrizione (opzionale)",
                    controller: controller.descrizioneController,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 30),

                  // Pulsante
                  AdaptiveButton.child(
                    onPressed: () => controller.salvaCampo(context),
                    child: Text(
                      controller.isAlreadyAdmin 
                          ? "Inserisci campo" 
                          : "Salva e diventa admin"
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}