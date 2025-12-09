// import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
// import 'package:prova_dart/sheets/alert_dialog.dart';
// import '../services/auth_service.dart';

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
    if (!emailRegex.hasMatch(confPass)) return false;

    if (confPass!=pass) return false;
    return true;
  }

  bool get emailValid {
    final email = emailController.text.trim();
    if (email.isEmpty) return false;
    if (!emailRegex.hasMatch(email)) return false;

    return true;
  }

  //  Future<void> createUser(context) async {
  //   try {
  //     await AuthService.instance.createUserWithEmailAndPassword(
  //       email: emailController.text.trim(),
  //       password: passController.text.trim(),
  //     );
  //   } on FirebaseAuthException catch (error) {
  //     AdaptiveCustomAlertDialog.show(
  //       context: Navigator.of(context).overlay!.context,
  //       type: AlertType.warning,
  //       message:
  //           "Si è verificato un errore durante la creazione dell'account, riprovare",
  //     );
  //     print(error);
  //   }
  // }
}
