import 'package:flutter/material.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:prova_dart/services/auth_service.dart';

class PrenotazioneScreen extends StatelessWidget {
  const PrenotazioneScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      appBar: AdaptiveAppBar(
        title: "Prenota un campo",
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
