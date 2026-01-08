import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:prova_dart/screens/home_screen.dart';
import 'package:prova_dart/screens/welcome_screen.dart';
import 'package:prova_dart/services/auth_service.dart';
import 'package:prova_dart/services/notification_service.dart';
import 'package:provider/provider.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import './controllers/app_theme.dart';
import 'providers/matchmaking_provider.dart';
import './providers/campi_provider.dart';
import './providers/geo_provider.dart';
import 'package:flutter/services.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  
  // 🔔 Inizializza FCM
  await NotificationService().initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MatchmakingProvider()),
        //ChangeNotifierProvider(create: (_) => CampiProvider()..fetchCampi()),
        ChangeNotifierProvider(create: (_) => CampiProvider()),
        ChangeNotifierProvider(create: (_) => GeoProvider()),
      ],
      child: const MyArenaApp(),
    ),
  );
}

class MyArenaApp extends StatelessWidget {
  const MyArenaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveApp(
      title: "MyArena",
      themeMode: ThemeMode.system,
      materialLightTheme: AppTheme.light,
      materialDarkTheme: AppTheme.dark,
      cupertinoLightTheme: AppTheme.cupertinoLight,
      cupertinoDarkTheme: AppTheme.cupertinoDark,
      // title: 'MyArena',
      // themeMode: ThemeMode.system,
      // materialLightTheme: ThemeData.light(),
      // materialDarkTheme: ThemeData.dark(),
      // cupertinoLightTheme: const CupertinoThemeData(
      //   brightness: Brightness.light,
      // ),
      // cupertinoDarkTheme: const CupertinoThemeData(brightness: Brightness.dark),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('it'), Locale('en')],
      
      // Builder per impostare la status bar in base al tema
      builder: (context, child) {
        // Rileva se siamo in dark mode
        final isDark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
        
        // Imposta le icone della status bar:
        // - Light mode → icone NERE (dark)
        // - Dark mode → icone BIANCHE (light)
        final statusBarStyle = isDark 
            ? SystemUiOverlayStyle.light  // Icone bianche su sfondo scuro
            : SystemUiOverlayStyle.dark;  // Icone nere su sfondo chiaro
        
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: statusBarStyle,
          child: child ?? const SizedBox.shrink(),
        );
      },

      
      home: StreamBuilder(
        stream: AuthService.instance.authStateChanges,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return HomeScreen();
          } else {
            return WelcomeScreen();
          }
        },
      ),
      // home: StreamBuilder(
      //   stream: AuthService.instance.authStateChanges,
      //   builder: (context, snapshot) {
      //     if (snapshot.connectionState == ConnectionState.waiting) {
      //       return const Scaffold(
      //         body: Center(child: CircularProgressIndicator.adaptive()),
      //       );
      //     }

      //     if (snapshot.hasData) {
      //       return const HomeScreen(key: ValueKey('home'));
      //     }

      //     return const WelcomeScreen(key: ValueKey('welcome'));
      //   },
      // ),
    );
  }
}
