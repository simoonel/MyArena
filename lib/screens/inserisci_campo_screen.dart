import 'package:flutter/material.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import 'package:flutter/cupertino.dart';


class InserisciCampo extends StatefulWidget{
  const InserisciCampo({super.key});

  @override
  State<InserisciCampo> createState() => InserisciCampoState();
}



class InserisciCampoState extends State<InserisciCampo>{
  //controller per i campi di testo
  final nomeController=TextEditingController();
  final indirizzoController=TextEditingController();
  final cittaController=TextEditingController();
  final prezzoController=TextEditingController();
  final descrizioneController=TextEditingController();
  final aperturaController=TextEditingController(text: "09:00");
  final chiusuraController=TextEditingController(text: "23:00");
  final tipologiaController=TextEditingController(text: "Calcio a 5");

  bool isLoading=false;

  @override
  void dispose(){
    nomeController.dispose();
    indirizzoController.dispose();
    cittaController.dispose();
    prezzoController.dispose();
    descrizioneController.dispose();
    aperturaController.dispose();
    chiusuraController.dispose();
    tipologiaController.dispose();
    super.dispose();
  }

  Future<void> salvaCampo() async {
    //validazione
    if (nomeController.text.isEmpty || indirizzoController.text.isEmpty || prezzoController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Nome, indirizzo e prezzo sono obbligatori")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // Leggiamo il documento utente per vedere se il flag 'isAmministratore' è già true
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final wasAlreadyAdmin = userDoc.exists && (userDoc.data()?['isAmministratore'] == true);

      // 2. CREA IL NUOVO CAMPO SU FIRESTORE
      // .add crea SEMPRE un nuovo documento, quindi puoi aggiungerne infiniti
      await FirebaseFirestore.instance.collection('campi').add({
        'nome': nomeController.text.trim(),
        'indirizzo': indirizzoController.text.trim(),
        'citta': cittaController.text.trim(),
        'prezzo': double.tryParse(prezzoController.text) ?? 0.0,
        'descrizione': descrizioneController.text.trim(),
        'tipologia': tipologiaController.text.trim(),
        'apertura': aperturaController.text.trim(),
        'chiusura': chiusuraController.text.trim(),
        'gestoreId': user.uid, // Questo ID collega tutti i campi allo stesso admin
        'fotoUrl': "", 
        'latitudine': 0.0,
        'longitudine': 0.0,
      });

      // 3. AGGIORNA IL RUOLO (Solo se non era già admin)
      if (!wasAlreadyAdmin) {
        await AuthService.instance.diventaAmministratore();
      }

      // 4. MOSTRA MESSAGGIO PERSONALIZZATO E USCITA
      if (!mounted) return;

      // Decidiamo il messaggio in base alla situazione
      final titolo = wasAlreadyAdmin ? "Nuovo Campo Aggiunto" : "Congratulazioni!";
      final messaggio = wasAlreadyAdmin 
          ? "Il campo è stato aggiunto correttamente alla tua lista."
          : "Campo creato! Ora sei ufficialmente un Amministratore.";

      AdaptiveAlertDialog.show(
        context: context,
        title: titolo, 
        message: messaggio,
        actions: [
          AlertAction(
            title: "Ottimo",
            onPressed: () {
              // Chiudiamo il dialog
              Navigator.of(context).pop(); 
              // Chiudiamo la schermata di inserimento (torniamo al profilo)
              Navigator.of(context).pop(); 
            },
          ),
        ],
      );

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Errore: $e")),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context){
    return AdaptiveScaffold(
      appBar: const AdaptiveAppBar(title: "Nuovo Campo"),
      body: isLoading
      ? const Center(child: CircularProgressIndicator.adaptive())
      : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Dettagli Struttura",
              style: TextStyle(fontSize: 18,fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            //nome
            AdaptiveTextField(
              placeholder: "Nome del Campo (es. San Siro)",
              controller: nomeController,
            ),
            const SizedBox(height: 16),

            //città
            AdaptiveTextField(
              placeholder: "Città (es. Catanzaro)",
              controller: cittaController,
            ),
            const SizedBox(height: 16),

            //indirizzo
            AdaptiveTextField(
              placeholder: "Indirizzo completo",
              controller: indirizzoController,
            ),
            const SizedBox(height: 16),

            //prezzo
            AdaptiveTextField(
              placeholder: "Prezzo all'ora (Euro)",
              controller: prezzoController,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),

            //tipologia
            AdaptiveTextField(
              placeholder: "Tipologia (es. Calcio a 5)",
              controller: tipologiaController,
            ),
            const SizedBox(height: 16),

            //orari (vicini)
            Row(
              children: [
                Expanded(
                  child: AdaptiveTextField(
                    placeholder: "Apertura (09:00)",
                    controller: aperturaController,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AdaptiveTextField(
                    placeholder: "Chiusura (23:00)",
                    controller: chiusuraController,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            //descrizione
            AdaptiveTextField(
              placeholder: "Descrizione (opzionale)",
              controller: descrizioneController,
              maxLines: 3,
            ),
            const SizedBox(height: 30),

            //pulsante salva
            AdaptiveButton.child(
              onPressed: salvaCampo,
              child: const Text("Salva e diventa admin"),
            ),
          ],
        ),
      ),
    );
  }
}