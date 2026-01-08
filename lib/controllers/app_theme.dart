import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

class AppColors {
  static const Color darkBlue = Color(0xFF05668D);
  static const Color teal = Color(0xFF028090);
  static const Color aqua = Color(0xFF00A896);
  static const Color green = Color(0xFF02C39A);
  // static const Color cream = Color(0xFFF0F3BD);
  static const Color cream = Color.fromRGBO(237, 238, 220, 1);

  static const Color darkBackground = Color(0xFF0E172A);
  static const Color darkSurface = Color(0xFF1B263B);

  /// Per vetro/liquid look
  static const Color glassWhite = Color(0x80FFFFFF);
  static const Color glassDark = Color(0x80272727);
}

class AppTheme {
  // /// 🔥 Material button style
  // static ButtonStyle materialButtonStyle(ColorScheme scheme) {
  //   return ElevatedButton.styleFrom(
  //     backgroundColor: scheme.primary,
  //     foregroundColor: scheme.onPrimary,
  //     minimumSize: const Size(100, 48),
  //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  //   );
  // }

  // /// 🔥 Cupertino button style (iOS glass look adaptive)
  // static CupertinoThemeData cupertinoButtonTheme(bool isDark) {
  //   return CupertinoThemeData(
  //     brightness: isDark ? Brightness.dark : Brightness.light,
  //     primaryColor: isDark ? AppColors.aqua : AppColors.teal,
  //     barBackgroundColor: isDark ? AppColors.glassDark : AppColors.glassWhite,
  //   );
  // }

  static final ThemeData light = ThemeData(
    brightness: Brightness.light,
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.cream,
    cardColor: Colors.white, // Colore fogli Login/Register (Light)
    colorScheme: ColorScheme.light(
      primary: AppColors.teal,
      secondary: AppColors.green,
      background: AppColors.cream,
      surface: Colors.white,
      onPrimary: Colors.white,
      onBackground: Colors.black,
      onSurface: Colors.black,
    ),
  );

  /// 🌙 Material Dark Theme
  static final ThemeData dark = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.darkBackground,
    cardColor: AppColors.darkSurface, // Colore fogli Login/Register (Dark)
    colorScheme: ColorScheme.dark(
      primary: AppColors.aqua,
      secondary: AppColors.green,
      background: AppColors.darkBackground,
      surface: AppColors.darkSurface,
      onPrimary: Colors.black,
      onBackground: Colors.white,
      onSurface: Colors.white,
    ),
  );

  static const CupertinoThemeData cupertinoLight = CupertinoThemeData(
    brightness: Brightness.light,
    primaryColor: AppColors.teal,
    barBackgroundColor: AppColors.glassWhite, // translucence
    scaffoldBackgroundColor: AppColors.cream,
  );

  static const CupertinoThemeData cupertinoDark = CupertinoThemeData(
    brightness: Brightness.dark,
    primaryColor: AppColors.aqua,
    barBackgroundColor: AppColors.glassDark,
    scaffoldBackgroundColor: AppColors.darkBackground,
  );

  /// Restituisce il colore di sfondo per i modali/sheet basandosi sul tema corrente
  static Color sheetColor(BuildContext context) {
    // return Theme.of(context).cardColor;
    final isLight = Theme.of(context).brightness == Brightness.light;
    return isLight ? const Color.fromRGBO(237, 238, 220, 1) : const Color(0xFF0E172A);
  }

  /// Restituisce il colore del testo per i modali/sheet (Nero su Light, Bianco su Dark)
  static Color sheetTextColor(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    return isLight ? Colors.black : Colors.white;
  }
  static Color CardColor(BuildContext context) {
    // return Theme.of(context).cardColor;
    final isLight = Theme.of(context).brightness == Brightness.light;
    return isLight ? const Color.fromARGB(255, 198, 199, 184) : const Color.fromARGB(255, 32, 52, 95);
  }
}

//  /// 🌞 Material Light Theme
// static final ThemeData light = ThemeData(
//     brightness: Brightness.light,
//     useMaterial3: true,
//     scaffoldBackgroundColor: AppColors.cream,
//     colorScheme: ColorScheme.light(
//       primary: AppColors.teal,
//       secondary: AppColors.green,
//       background: AppColors.cream,
//       surface: Colors.white,
//       onPrimary: Colors.white,
//       onBackground: Colors.black,
//       onSurface: Colors.black,
//     ),
//   );

//   /// 🌙 Material Dark Theme
//   static final ThemeData dark = ThemeData(
//     brightness: Brightness.dark,
//     useMaterial3: true,
//     scaffoldBackgroundColor: AppColors.darkBackground,
//     colorScheme: ColorScheme.dark(
//       primary: AppColors.aqua,
//       secondary: AppColors.green,
//       background: AppColors.darkBackground,
//       surface: AppColors.darkSurface,
//       onPrimary: Colors.black,
//       onBackground: Colors.white,
//       onSurface: Colors.white,
//     ),
//   );

//   /// 🍏 Cupertino per effetto vetro (Adaptive UI)
//   static const CupertinoThemeData cupertinoLight = CupertinoThemeData(
//     brightness: Brightness.light,
//     primaryColor: AppColors.teal,
//     barBackgroundColor: AppColors.glassWhite, // translucence
//     scaffoldBackgroundColor: AppColors.cream,
//   );

//   static const CupertinoThemeData cupertinoDark = CupertinoThemeData(
//     brightness: Brightness.dark,
//     primaryColor: AppColors.aqua,
//     barBackgroundColor: AppColors.glassDark,
//     scaffoldBackgroundColor: AppColors.darkBackground,
//   );
