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
      appBar: AdaptiveAppBar(
        title: "Profilo",
        actions: [
          AdaptiveAppBarAction(
            onPressed: () => AuthService.instance.logout(),
            iosSymbol: 'rectangle.portrait.and.arrow.right',    //per ios
            icon: Icons.logout,                                 //per android
          ),
        ],
      ),
      body: Center(
        child: Text("Qui metterai la lista dei campetti, filtri, orari..."),
      ),
    );
  }
}
