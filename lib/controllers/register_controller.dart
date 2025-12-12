import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:prova_dart/sheets/alert_dialog.dart';
import '../services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';


class RegisterController {
  final nomeController = TextEditingController();
  final prefissoController = TextEditingController(text: "+39");
  final cognomeController = TextEditingController();
  final emailController = TextEditingController();
  final passController = TextEditingController();
  final confirmPassController = TextEditingController();
  final dataNascitaController = TextEditingController();
  final telefonoController = TextEditingController();

  final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  final passRegex = RegExp(
    r"""^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).{8,}$""",
  );

  void dispose() {
    emailController.dispose();
    passController.dispose();
    nomeController.dispose();
    cognomeController.dispose();
    confirmPassController.dispose();
    dataNascitaController.dispose();
  }

  bool get passValid {
    final pass = passController.text.trim();
    final confPass = confirmPassController.text.trim();

    if (pass.isEmpty) return false;
    if (!passRegex.hasMatch(pass)) return false;

    if (confPass.isEmpty) return false;

    if (confPass!=pass) return false;

    return true;
  }

  bool get emailValid {
    final email = emailController.text.trim();
    if (email.isEmpty) return false;
    if (!emailRegex.hasMatch(email)) return false;

    return true;
  }


  Future<bool> createUser(BuildContext context) async {

    if (!passValid || !emailValid) {
      return false;
    }

    try {
      // Chiamata al servizio
      await AuthService.instance.signUp(
        email: emailController.text.trim(),
        password: passController.text.trim(),
        nome: nomeController.text.trim(),
        cognome: cognomeController.text.trim(),
        telefono: "${prefissoController.text} ${telefonoController.text}",
        dataNascita: dataNascitaController.text,
      );
      
      //print("SUCCESSO: Utente creato e dati salvati!");
      return true; 

    } on FirebaseAuthException catch (error) {
      //print("ERRORE FIREBASE: ${error.code} - ${error.message}"); // 2. Leggi qui l'errore specifico
      
      AdaptiveAlertDialog.show(
        context: context,
        title: "Errore Registrazione",
        message: error.message ?? "Si è verificato un errore.",
        actions: [
          AlertAction(title: "OK", onPressed: () => Navigator.pop(context)),
        ],
      );
      return false;
    } catch (e) {
      //print("ERRORE GENERICO: $e"); // 3. Se è un errore di codice Dart
      return false;
    }
  }
  
}
