import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

class AppColors {
  static const Color darkBlue = Color(0xFF05668D);
  static const Color teal = Color(0xFF028090);
  static const Color aqua = Color(0xFF00A896);
  static const Color green = Color(0xFF02C39A);
  static const Color cream = Color.fromRGBO(237, 238, 220, 1);

  static const Color darkBackground = Color(0xFF0E172A);
  static const Color darkSurface = Color(0xFF1B263B);

  static const Color glassWhite = Color(0x80FFFFFF);
  static const Color glassDark = Color(0x80272727);
}

class AppTheme {

  // Material Light Theme 
  static final ThemeData light = ThemeData(
    brightness: Brightness.light,
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.cream,
    cardColor: Colors.white,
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
  // Material Dark Theme
  static final ThemeData dark = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.darkBackground,
    cardColor: AppColors.darkSurface,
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


  // Cupertino Light Theme
  static const CupertinoThemeData cupertinoLight = CupertinoThemeData(
    brightness: Brightness.light,
    primaryColor: AppColors.teal,
    barBackgroundColor: AppColors.glassWhite,
    scaffoldBackgroundColor: AppColors.cream,
  );
  // Cupertino Dark Theme
  static const CupertinoThemeData cupertinoDark = CupertinoThemeData(
    brightness: Brightness.dark,
    primaryColor: AppColors.aqua,
    barBackgroundColor: AppColors.glassDark,
    scaffoldBackgroundColor: AppColors.darkBackground,
  );


  //per sheet -> cream su light, darkBackground su dark
  static Color sheetColor(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    return isLight ? const Color.fromRGBO(237, 238, 220, 1) : const Color(0xFF0E172A);
  }
  //per testo -> nero su light, bianco su dark
  static Color sheetTextColor(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    return isLight ? Colors.black : Colors.white;
  }
  //per card -> grigio chiaro su light, blu scuro su dark
  static Color CardColor(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    return isLight ? const Color.fromARGB(255, 198, 199, 184) : const Color.fromARGB(255, 32, 52, 95);
  }
}

