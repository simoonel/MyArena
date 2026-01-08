import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart'; 
import 'package:geocoding/geocoding.dart';
import 'package:prova_dart/services/auth_service.dart'; 
import 'package:prova_dart/sheets/alert_dialog.dart'; 

class InserisciCampoController extends ChangeNotifier {
  final nomeController = TextEditingController();
  final indirizzoController = TextEditingController();
  final cittaController = TextEditingController();
  final prezzoController = TextEditingController();
  final descrizioneController = TextEditingController();
  final aperturaController = TextEditingController(text: "09:00");
  final chiusuraController = TextEditingController(text: "23:00");
  final tipologiaController = TextEditingController(text: "Calcio a 5");
  final immagineController=TextEditingController();

  bool isLoading = false;
  bool isAlreadyAdmin = false;
  

  void init() {
    _checkAdminStatus();
  }

  // --- PULIZIA ---
  @override
  void dispose() {
    nomeController.dispose();
    indirizzoController.dispose();
    cittaController.dispose();
    prezzoController.dispose();
    descrizioneController.dispose();
    aperturaController.dispose();
    chiusuraController.dispose();
    tipologiaController.dispose();
    immagineController.dispose();
    super.dispose();
  }


  Future<void> _checkAdminStatus() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        if (doc.exists && doc.data()?['isAmministratore'] == true) {
          isAlreadyAdmin = true;
          notifyListeners(); // AVVISA LA GRAFICA DI AGGIORNARSI
        }
      } catch (e) {
        print("Errore su controllo admin: $e");
      }
    }
  }

  /// Ottiene latitudine e longitudine da città e indirizzo
  Future<Map<String, double>> _geocodeIndirizzo(String citta, String indirizzo) async {
    try {
      // Combina indirizzo e città per una ricerca più precisa
      final indirizzoCompleto = "$indirizzo, $citta, Italia";
      
      final locations = await locationFromAddress(indirizzoCompleto);
      
      if (locations.isNotEmpty) {
        return {
          'latitudine': locations.first.latitude,
          'longitudine': locations.first.longitude,
        };
      }
    } catch (e) {
      print("Errore geocoding: $e");
    }
    
    // Fallback: ritorna 0,0 se non trova nulla
    return {'latitudine': 0.0, 'longitudine': 0.0};
  }

  Future<void> salvaCampo(BuildContext context) async {
    if (nomeController.text.isEmpty || indirizzoController.text.isEmpty || prezzoController.text.isEmpty) {
      AdaptiveCustomAlertDialog.show(
        context: Navigator.of(context).overlay!.context,
        type: AlertType.warning,
        message: "Nome, indirizzo e prezzo sono obbligatori!",
      );
      return;
    }

    isLoading = true;
    notifyListeners(); // AVVISA LA GRAFICA (mostra rotellina)

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      String sportDaSalvare;

      if(tipologiaController.text.trim()=="Calcio a 5"){
        sportDaSalvare="calcio_5";
      }
      else{
        sportDaSalvare=tipologiaController.text.trim();
      }

      // 🌍 GEOCODING: ottieni lat/long dall'indirizzo
      final coords = await _geocodeIndirizzo(
        cittaController.text.trim(),
        indirizzoController.text.trim(),
      );

      // 2. Salvataggio
      await FirebaseFirestore.instance.collection('campi').add({
        'nome': nomeController.text.trim(),
        'indirizzo': indirizzoController.text.trim(),
        'citta': cittaController.text.trim(),
        'prezzo': double.tryParse(prezzoController.text) ?? 0.0,
        'descrizione': descrizioneController.text.trim(),
        'tipologia': sportDaSalvare,
        'orarioApertura': aperturaController.text.trim(),
        'orarioChiusura': chiusuraController.text.trim(),
        'gestoreId': user.uid,
        'fotoUrl': immagineController.text.trim(),
        'latitudine': coords['latitudine'],
        'longitudine': coords['longitudine'],
      });

    
      if (!isAlreadyAdmin) {
        await AuthService.instance.diventaAmministratore();
      }

      isLoading = false;
      notifyListeners(); // AVVISA LA GRAFICA (nascondi rotellina)

      if (!context.mounted) return;

      // 4. Feedback
      final titolo = isAlreadyAdmin ? "Nuovo Campo Aggiunto" : "Congratulazioni!";
      final messaggio = isAlreadyAdmin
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
              Navigator.of(context).pop();
            },
          ),
        ],
      );
    } catch (e) {
      isLoading = false;
      notifyListeners();
      
      if (context.mounted) {
        AdaptiveCustomAlertDialog.show(
          context: Navigator.of(context).overlay!.context,
          type: AlertType.warning,
          message: "Errore: $e",
        );
      }
    }
  }
}