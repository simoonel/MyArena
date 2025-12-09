import 'package:flutter/material.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
// import 'package:prova_dart/screens/welcome_screen.dart';

// import '../services/auth_service.dart';
// import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLogin();
  }
  

  Future<void> _checkLogin() async {
    // final logged = await AuthService.instance.isLoggedIn();

    // (solo per dare tempo alla splash di apparire un attimo)
    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    // Navigator.pushReplacement(
    //   context,
    //   MaterialPageRoute(
    //     builder: (_) => logged ? const HomeScreen() : const WelcomeScreen(),
    //   ),
    // );
  }

  @override
  Widget build(BuildContext context) {
    return const AdaptiveScaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
    
  }
}
