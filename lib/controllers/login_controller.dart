import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:prova_dart/sheets/alert_dialog.dart';
import 'package:prova_dart/sheets/reset_pass_sheet.dart';
import '../services/auth_service.dart';

class LoginController {
  final emailController = TextEditingController();
  final passController = TextEditingController();

  final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  final passRegex = RegExp(
    r"""^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).{8,}$""",
  );

  bool get passValid {
    final pass = passController.text.trim();

    if (pass.isEmpty) return false;

    // if (!emailRegex.hasMatch(email)) return false;
    if (!passRegex.hasMatch(pass)) return false;

    return true;
  }

  bool get emailValid {
    final email = emailController.text.trim();
    if (email.isEmpty) return false;
    if (!emailRegex.hasMatch(email)) return false;

    return true;
  }

  void openReset(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => const ResetPassSheet(),
    );
  }

  Future<bool> signIn(context) async {
    try {
      await AuthService.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passController.text.trim(),
      );
      return true;
    } on FirebaseAuthException catch (error) {
      switch (error.code) {
        case "user-not-found":
          AdaptiveCustomAlertDialog.show(
            context: Navigator.of(context).overlay!.context,
            type: AlertType.warning,
            message: "Utente non trovato, riprovare.",
          );
          return false;

        case "wrong-password":
          AdaptiveCustomAlertDialog.show(
            context: Navigator.of(context).overlay!.context,
            type: AlertType.warning,
            message: "Password errata, riprovare.",
          );
          return false;

        case "invalid-email":
          AdaptiveCustomAlertDialog.show(
            context: Navigator.of(context).overlay!.context,
            type: AlertType.warning,
            message: "Email non valida, riprovare.",
          );
          return false;

        case "user-disabled":
          AdaptiveCustomAlertDialog.show(
            context: Navigator.of(context).overlay!.context,
            type: AlertType.warning,
            message: "Utente disabilitato.",
          );
          return false;
        case "invalid-credential":
          AdaptiveCustomAlertDialog.show(
            context: Navigator.of(context).overlay!.context,
            type: AlertType.warning,
            message: "Credenziali non valide. Controlla email o password.",
          );
          return false;
        default:
          AdaptiveCustomAlertDialog.show(
            context: Navigator.of(context).overlay!.context,
            type: AlertType.warning,
            message: "Si è verificato un errore inatteso: ${error.message}",
          );
          return false;
      }
    }
  }


  Future<void> logOut() async {
    await AuthService.instance.logout();
  }

  void dispose() {
    emailController.dispose();
    passController.dispose();
  }

  Future<bool> resetPassword(BuildContext context) async {
    try {
      await AuthService.instance.resetPassword(
        email: emailController.text.trim(),
      );
      return true;
    } on FirebaseAuthException catch (error) {
      AdaptiveCustomAlertDialog.show(
        context: context,
        type: AlertType.warning,
        message: "Formato email errato",
      );
      print(error);
      return false;
    }
  }
}
