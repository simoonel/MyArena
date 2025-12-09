import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import '../sheets/login_sheet.dart';
import '../sheets/register_sheet.dart';
import 'package:flutter_svg/flutter_svg.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _openLogin(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => const LoginSheet(),
    );
  }

  void _openRegister(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => const RegisterSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
  final size = MediaQuery.of(context).size; //per farlo responsive

    return AdaptiveScaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              //LOGO
              SvgPicture.asset(
                'assets/images/logo_def.svg',
                height: size.height * 0.25,
                fit: BoxFit.contain,
              ),

              const SizedBox(height: 32),
              Text(
                "MyArena",
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),

              const SizedBox(height: 48),

              /// BOTTONI
              Row(
                children: [
                  Expanded(
                    child: AdaptiveButton.child(
                      style: AdaptiveButtonStyle.bordered,
                      onPressed: () => _openRegister(context),
                      child: const Text("Registrati"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AdaptiveButton.child(
                      style: AdaptiveButtonStyle.bordered,
                      onPressed: () => _openLogin(context),
                      child: const Text("Login"),
                    ),
                    
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
