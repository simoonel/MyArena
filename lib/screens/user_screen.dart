import 'package:flutter/material.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:prova_dart/screens/welcome_screen.dart';

import '../services/auth_service.dart';

class UserScreen extends StatelessWidget {
  const UserScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    await AuthService.instance.logout();
    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const WelcomeScreen()), //!DA CAPIRE COSA FA STA COSA
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      appBar: const AdaptiveAppBar(title: "Il mio profilo"),
      body: Center(
        child: AdaptiveButton.child(
          //!ERRORE
          onPressed: () => _logout(context),
          child: const Text("Logout"),
        ),
      ),
    );
  }
}
