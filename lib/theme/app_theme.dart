import 'package:flutter/material.dart';

class AppTheme {
  // Light Theme Colors
  static const Color primary = Colors.black;
  static const Color splashBackground = Color(0xFFFFF4E6);
  static const Color mint100 = Color.fromARGB(255, 250, 254, 254);
  static const Color mint200 = Color.fromARGB(255, 246, 248, 248);
  static const Color mint300 = Color(0xFFF0C989);
  static const Color mint400 = Color(0xFFFFA729);
  static const Color softOrange800 = Color(0xFFFFA729);
  static const Color softOrange900 = Color(0xFFE58D1F);
  static const Color softBlue800 = Color.fromARGB(255, 76, 135, 238);
  static const Color softBlue900 = Color.fromARGB(255, 102, 153, 255);
  static const Color softGray150 = Color.fromARGB(255, 251, 252, 252);

  // Dark Theme Colors
  static const Color primaryDark = Colors.black;
  static const Color backgroundDark = Colors.black;
  static const Color surfaceDark = Color(0xFF1F1F1F);
  static const Color mint100Dark = Color(0xFF1F1F1F);
  static const Color mint200Dark = Color(0xFF2A2A2A);
  static const Color mint300Dark = Color(0xFF353535);
  static const Color mint400Dark = Colors.black;

  static const TextTheme textTheme = TextTheme(
    displaySmall: TextStyle(
      color: primary,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.2,
    ),
    bodyMedium: TextStyle(color: primary),
  );

  static const TextTheme darkTextTheme = TextTheme(
    displaySmall: TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.2,
    ),
    bodyMedium: TextStyle(color: Colors.white),
  );

  static final ColorScheme colorScheme = ColorScheme.fromSeed(
    seedColor: primary,
    primary: primary,
    secondary: mint400,
    onPrimary: Colors.white,
    onSecondary: Colors.white,
    brightness: Brightness.light,
  );

  static final ColorScheme darkColorScheme = ColorScheme.fromSeed(
    seedColor: primaryDark,
    primary: primaryDark,
    secondary: mint400,
    onPrimary: Colors.white,
    onSecondary: Colors.white,
    brightness: Brightness.dark,
    surface: surfaceDark,
  );

  static ThemeData get theme {
    return ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
      fontFamily: 'Montserrat',
      textTheme: textTheme,
      scaffoldBackgroundColor: splashBackground,
      cardColor: Colors.white,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 1),
        ),
        labelStyle: TextStyle(color: Colors.grey[600]),
        hintStyle: TextStyle(color: Colors.grey[400]),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      colorScheme: darkColorScheme,
      useMaterial3: true,
      fontFamily: 'Montserrat',
      textTheme: darkTextTheme,
      scaffoldBackgroundColor: backgroundDark,
      cardColor: surfaceDark,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceDark,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade800, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade800, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: mint400Dark, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1),
        ),
        labelStyle: TextStyle(color: Colors.grey[400]),
        hintStyle: TextStyle(color: Colors.grey[600]),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: mint400Dark,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  // Helper methods to get theme-aware colors
  static Color getBackgroundColor(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return brightness == Brightness.dark ? backgroundDark : splashBackground;
  }

  static Color getCardColor(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return brightness == Brightness.dark ? surfaceDark : Colors.white;
  }

  static Color getMint100(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return brightness == Brightness.dark ? mint100Dark : mint100;
  }

  static Color getMint200(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return brightness == Brightness.dark ? mint200Dark : mint200;
  }

  static Color getSoftGray150(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return brightness == Brightness.dark ? surfaceDark : softGray150;
  }

  static Color getPrimaryColor(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return brightness == Brightness.dark ? primaryDark : primary;
  }

  static Color getTextColor(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return brightness == Brightness.dark ? Colors.white : primary;
  }
}
