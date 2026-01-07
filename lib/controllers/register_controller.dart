import 'dart:io';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
// import 'package:prova_dart/sheets/alert_dialog.dart';
import '../services/auth_service.dart';
import '../sheets/alert_dialog.dart';

class RegisterController {
  final nomeController = TextEditingController();
  final prefissoController = TextEditingController(text: "+39");
  final cognomeController = TextEditingController();
  final emailController = TextEditingController();
  final passController = TextEditingController();
  final confirmPassController = TextEditingController();
  final dataNascitaController = TextEditingController();
  final telefonoController = TextEditingController();
  final cittaController= TextEditingController();
  
  File? imageFile;
  final ImagePicker _picker = ImagePicker();

  Future<void> pickImage() async {
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 25,
        maxWidth: 600,
      );

      if (pickedFile != null) {
        imageFile = File(pickedFile.path);
        // Notifichiamo la UI (non essendo ChangeNotifier usiamo setState nel widget, 
        // ma qui aggiorniamo solo la variabile. Il widget dovrà fare setState dopo chiamata)
      }
    } catch (e) {
      print("Errore selezione immagine: $e");
    }
  }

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
    cittaController.dispose();
  }

  bool get passValid {
    final pass = passController.text.trim();
    final confPass = confirmPassController.text.trim();
    if (pass.isEmpty) return false;
    if (!passRegex.hasMatch(pass)) return false;

    if (confPass.isEmpty) return false;
    if (!passRegex.hasMatch(confPass)) return false;

    if (confPass != pass) return false;
    return true;
  }

  bool get emailValid {
    final email = emailController.text.trim();
    if (email.isEmpty) return false;
    if (!emailRegex.hasMatch(email)) return false;

    return true;
  }

  Future<bool> registerUser(context) async {
    try {
      String? base64Image;
      if (imageFile != null) {
        final bytes = await imageFile!.readAsBytes();
        base64Image = base64Encode(bytes);
      }

      await AuthService.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passController.text.trim(),
        nome: nomeController.text.trim(),
        cognome: cognomeController.text.trim(),
        telefono: "${prefissoController.text}${telefonoController.text}",
        dataNascita: dataNascitaController.text.trim(),
        citta: cittaController.text.trim(),
        base64Image: base64Image,
      );

      //recupero l'utente appena creato
      User? user=FirebaseAuth.instance.currentUser;

      if(user!=null){
        await user.reload();
        if(!user.emailVerified){
          try{
            await user.sendEmailVerification();
            print("Email di verifica inviata a ${user.email}");
          }catch(e){
            print("Errore invio email: $e");
          }
        }
      }

      //feedback
      if(context.mounted){
        await AdaptiveCustomAlertDialog.show(
          context: Navigator.of(context).overlay!.context,
          type: AlertType.success,
          message: "Account creato! Ti abbiamo inviato una email di conferma.",
        );
      }
      return true;
    } on FirebaseException catch (error) {
      print(error);
      switch (error.code) {
        case "email-already-in-use":
          AdaptiveCustomAlertDialog.show(
            context: Navigator.of(context).overlay!.context,
            type: AlertType.warning,
            message: "Account già esistente.",
          );
        default:
          AdaptiveCustomAlertDialog.show(
            context: Navigator.of(context).overlay!.context,
            type: AlertType.warning,
            message: "Errore durante la registrazione. Riprovare",
          );
      }
      return false;
    } catch(e){
      print(e);
      return false;
    }
  }
}
