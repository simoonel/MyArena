import 'package:flutter/material.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import '../controllers/inserisci_campo_controller.dart'; // Importa il controller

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
    // Inizializziamo il controller (controlla admin status)
    controller.init();
  }

  @override
  void dispose() {
    // Il controller si pulisce da solo, noi chiamiamo solo dispose
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      appBar: const AdaptiveAppBar(title: "Inserisci un nuovo Campo"),
      
      // ListenableBuilder ascolta il controller.
      // Ogni volta che nel controller fai 'notifyListeners()', 
      // questo builder viene eseguito di nuovo.
      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, child) {
            
            if (controller.isLoading) {
              return const Center(child: CircularProgressIndicator.adaptive());
            }
            
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 50),
                  // const Text(
                  //   "Dettagli Struttura",
                  //   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  // ),
                  // const SizedBox(height: 20),
        
                  AdaptiveTextField(
                    placeholder: "Nome del Campo (es. San Siro)",
                    controller: controller.nomeController,
                  ),
                  const SizedBox(height: 16),
        
                  AdaptiveTextField(
                    placeholder: "Città (es. Catanzaro)",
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
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),
        
                  AdaptiveTextField(
                    placeholder: "Tipologia (es. Calcio a 5)",
                    controller: controller.tipologiaController,
                  ),
                  const SizedBox(height: 16),
        
                  AdaptiveTextField(
                    placeholder: "Link immagine",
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
                    // Passiamo il context alla funzione del controller
                    onPressed: () => controller.salvaCampo(context),
                    child: Text(
                      controller.isAlreadyAdmin 
                          ? "Inserisci campo" 
                          : "Salva e diventa admin"
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}