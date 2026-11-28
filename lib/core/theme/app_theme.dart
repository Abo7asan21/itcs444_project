import 'package:flutter/material.dart';

/// Warm Specialty Coffee theme definitions and color constants for RoastRadar.
class AppTheme {
  // Private constructor to prevent instantiation.
  AppTheme._();

  // Primary Coffee Palette Constants
  static const Color primaryCaramel = Color(0xFFC67C4E); // Warm Caramel / Amber Brown
  static const Color deepEspresso = Color(0xFF2B1704);   // Deep Espresso / Accent
  static const Color creamOatMilk = Color(0xFFF9F6F0);   // Cream / Oat Milk background
  static const Color surfaceWhite = Color(0xFFFFFFFF);   // Clean White
  static const Color darkRoast = Color(0xFF1E1E1E);      // Dark Roast text
  static const Color textMuted = Color(0xFF756F6B);       // Muted warm brown-gray
  static const Color warmBorder = Color(0xFFEADFD3);      // Subtle latte border
  static const Color accentFroth = Color(0xFFF4ECE1);     // Froth / pill tint
  static const Color starGold = Color(0xFFF5A623);        // Rating gold
  static const Color alertRed = Color(0xFFD9534F);        // Error / warning badge
  static const Color successGreen = Color(0xFF388E3C);    // Positive badge

  // Midnight Espresso (Dark Theme) Constants
  static const Color midnightRoast = Color(0xFF140E0A);   // Deep Midnight Roast background
  static const Color darkMocha = Color(0xFF1E1510);       // Dark Mocha surface / cards
  static const Color amberCaramel = Color(0xFFE59866);    // Warm Amber Caramel accent
  static const Color mochaBorder = Color(0xFF35261D);     // Subtle dark mocha border

  /// Main light theme configuration
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: primaryCaramel,
      scaffoldBackgroundColor: creamOatMilk,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: primaryCaramel,
        onPrimary: Colors.white,
        secondary: deepEspresso,
        onSecondary: Colors.white,
        error: alertRed,
        onError: Colors.white,
        surface: surfaceWhite,
        onSurface: darkRoast,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: creamOatMilk,
        foregroundColor: deepEspresso,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: deepEspresso,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        iconTheme: IconThemeData(
          color: deepEspresso,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceWhite,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(
            color: warmBorder,
            width: 1,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryCaramel,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: deepEspresso,
          side: const BorderSide(color: warmBorder, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryCaramel,
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceWhite,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        hintStyle: const TextStyle(
          color: Color(0xFFA59B91),
          fontSize: 14,
        ),
        labelStyle: const TextStyle(
          color: textMuted,
          fontSize: 14,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: warmBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryCaramel, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: alertRed, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: alertRed, width: 1.8),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: accentFroth,
        disabledColor: const Color(0xFFE0E0E0),
        selectedColor: primaryCaramel,
        secondarySelectedColor: primaryCaramel,
        labelStyle: const TextStyle(
          color: deepEspresso,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: warmBorder, width: 0.8),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: warmBorder,
        thickness: 1,
        space: 24,
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: deepEspresso,
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        headlineMedium: TextStyle(
          color: deepEspresso,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        headlineSmall: TextStyle(
          color: deepEspresso,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: TextStyle(
          color: darkRoast,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: TextStyle(
          color: darkRoast,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(
          color: darkRoast,
          fontSize: 15,
          fontWeight: FontWeight.normal,
          height: 1.4,
        ),
        bodyMedium: TextStyle(
          color: darkRoast,
          fontSize: 13,
          fontWeight: FontWeight.normal,
          height: 1.4,
        ),
        bodySmall: TextStyle(
          color: textMuted,
          fontSize: 12,
          fontWeight: FontWeight.normal,
        ),
        labelLarge: TextStyle(
          color: primaryCaramel,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// Dark theme configuration ("Midnight Espresso" Palette)
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: amberCaramel,
      scaffoldBackgroundColor: midnightRoast,
      colorScheme: const ColorScheme(
        brightness: Brightness.dark,
        primary: amberCaramel,
        onPrimary: midnightRoast,
        secondary: creamOatMilk,
        onSecondary: midnightRoast,
        error: alertRed,
        onError: Colors.white,
        surface: darkMocha,
        onSurface: creamOatMilk,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: midnightRoast,
        foregroundColor: creamOatMilk,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: creamOatMilk,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        iconTheme: IconThemeData(
          color: creamOatMilk,
        ),
      ),
      cardTheme: CardThemeData(
        color: darkMocha,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(
            color: mochaBorder,
            width: 1,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: amberCaramel,
          foregroundColor: midnightRoast,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: creamOatMilk,
          side: const BorderSide(color: mochaBorder, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: amberCaramel,
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkMocha,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        hintStyle: const TextStyle(
          color: Color(0xFF9E8F85),
          fontSize: 14,
        ),
        labelStyle: const TextStyle(
          color: Color(0xFFCBBDB2),
          fontSize: 14,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: mochaBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: amberCaramel, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: alertRed, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: alertRed, width: 1.8),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFF261B14),
        selectedColor: const Color(0xFFC67C4E),
        disabledColor: Colors.black26,
        labelStyle: const TextStyle(color: Color(0xFFF9F6F0), fontSize: 13),
        secondaryLabelStyle: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: Colors.white24, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: mochaBorder,
        thickness: 1,
        space: 24,
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: creamOatMilk,
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        headlineMedium: TextStyle(
          color: creamOatMilk,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        headlineSmall: TextStyle(
          color: creamOatMilk,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: TextStyle(
          color: creamOatMilk,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: TextStyle(
          color: creamOatMilk,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(
          color: creamOatMilk,
          fontSize: 15,
          fontWeight: FontWeight.normal,
          height: 1.4,
        ),
        bodyMedium: TextStyle(
          color: Color(0xFFE6DDD3),
          fontSize: 13,
          fontWeight: FontWeight.normal,
          height: 1.4,
        ),
        bodySmall: TextStyle(
          color: Color(0xFFB3A599),
          fontSize: 12,
          fontWeight: FontWeight.normal,
        ),
        labelLarge: TextStyle(
          color: amberCaramel,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
