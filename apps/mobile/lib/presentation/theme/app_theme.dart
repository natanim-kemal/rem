import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:clerk_flutter/clerk_flutter.dart';

class AppTheme {
  AppTheme._();

  static const _lightBackground = Color(0xFFFFFFFF);
  static const _lightSurface = Color(0xFFFAFAF9);
  static const _lightSurfaceElevated = Color(0xFFF4F4F2);
  static const _lightTextPrimary = Color(0xFF111111);
  static const _lightTextSecondary = Color(0xFF666666);
  static const _lightTextTertiary = Color(0xFF9A9A9A);
  static const _lightDivider = Color(0x00000000);

  static const _darkBackground = Color(0xFF0B0B0B);
  static const _darkSurface = Color(0xFF151515);
  static const _darkSurfaceElevated = Color(0xFF1E1E1E);
  static const _darkTextPrimary = Color(0xFFF5F5F5);
  static const _darkTextSecondary = Color(0xFF9B9B9B);
  static const _darkTextTertiary = Color(0xFF6B6B6B);
  static const _darkDivider = Color(0x00000000);
  static const _darkError = Color(0xFFF2B8B5);
  static const _lightError = Color(0xFFB3261E);

  static const accent = Color(0xFF2FBF9A);
  static const accentOnLight = Color(0xFF12836B);
  static const destructive = Color(0xFF1A8A6E);

  static TextTheme _buildTextTheme(TextTheme base, Color textColor) {
    final dmSans = TextTheme(
      displayLarge: GoogleFonts.dmSans(textStyle: base.displayLarge),
      displayMedium: GoogleFonts.dmSans(textStyle: base.displayMedium),
      displaySmall: GoogleFonts.dmSans(textStyle: base.displaySmall),
      headlineLarge: GoogleFonts.dmSans(textStyle: base.headlineLarge),
      headlineMedium: GoogleFonts.dmSans(textStyle: base.headlineMedium),
      headlineSmall: GoogleFonts.dmSans(textStyle: base.headlineSmall),
      titleLarge: GoogleFonts.dmSans(textStyle: base.titleLarge),
      titleMedium: GoogleFonts.dmSans(textStyle: base.titleMedium),
      titleSmall: GoogleFonts.dmSans(textStyle: base.titleSmall),
      bodyLarge: GoogleFonts.dmSans(textStyle: base.bodyLarge),
      bodyMedium: GoogleFonts.dmSans(textStyle: base.bodyMedium),
      bodySmall: GoogleFonts.dmSans(textStyle: base.bodySmall),
      labelLarge: GoogleFonts.dmSans(textStyle: base.labelLarge),
      labelMedium: GoogleFonts.dmSans(textStyle: base.labelMedium),
      labelSmall: GoogleFonts.dmSans(textStyle: base.labelSmall),
    );

    return dmSans.copyWith(
      displayLarge: dmSans.displayLarge?.copyWith(
        fontSize: 34,
        fontWeight: FontWeight.bold,
        letterSpacing: -0.5,
        color: textColor,
      ),
      displayMedium: dmSans.displayMedium?.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        letterSpacing: -0.5,
        color: textColor,
      ),
      displaySmall: dmSans.displaySmall?.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: textColor,
      ),
      headlineMedium: dmSans.headlineMedium?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      headlineSmall: dmSans.headlineSmall?.copyWith(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      titleLarge: dmSans.titleLarge?.copyWith(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      titleMedium: dmSans.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: textColor,
      ),
      titleSmall: dmSans.titleSmall?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: textColor,
      ),
      bodyLarge: dmSans.bodyLarge?.copyWith(
        fontSize: 17,
        fontWeight: FontWeight.normal,
        color: textColor,
      ),
      bodyMedium: dmSans.bodyMedium?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.normal,
        color: textColor,
      ),
      bodySmall: dmSans.bodySmall?.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.normal,
        color: textColor,
      ),
      labelLarge: dmSans.labelLarge?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      labelMedium: dmSans.labelMedium?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      labelSmall: dmSans.labelSmall?.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: textColor,
      ),
    );
  }

  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: _darkBackground,
    fontFamily: 'DM Sans',
    colorScheme: const ColorScheme.dark(
      primary: _darkTextPrimary,
      onPrimary: _darkBackground,
      secondary: accent,
      surface: _darkSurface,
      surfaceContainerHighest: _darkSurfaceElevated,
      onSurface: _darkTextPrimary,
      onSurfaceVariant: _darkTextSecondary,
      outline: _darkDivider,
      outlineVariant: _darkDivider,
      error: _darkError,
      onError: _darkBackground,
    ),
    textTheme: _buildTextTheme(ThemeData.dark().textTheme, _darkTextPrimary),
    appBarTheme: const AppBarTheme(
      backgroundColor: _darkBackground,
      foregroundColor: _darkTextPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
    ),
    cardTheme: CardThemeData(
      color: _darkSurface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: _darkDivider, width: 0.5),
      ),
      margin: EdgeInsets.zero,
    ),
    dividerTheme: const DividerThemeData(
      color: _darkDivider,
      thickness: 0.5,
      space: 0,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: _darkSurface,
      modalBackgroundColor: _darkSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: _darkSurfaceElevated,
      side: const BorderSide(color: _darkDivider, width: 0.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      selectedColor: _darkTextPrimary,
      checkmarkColor: _darkBackground,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _darkSurfaceElevated,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _darkTextTertiary),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: const TextStyle(fontSize: 15, color: _darkTextTertiary),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: _darkTextPrimary,
        foregroundColor: _darkBackground,
        minimumSize: const Size(88, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: _darkTextPrimary,
        side: const BorderSide(color: _darkDivider),
        minimumSize: const Size(88, 46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    iconTheme: const IconThemeData(color: _darkTextPrimary, size: 20),
    cupertinoOverrideTheme: const CupertinoThemeData(
      brightness: Brightness.dark,
      primaryColor: accent,
    ),
    extensions: <ThemeExtension<dynamic>>[
      ClerkThemeExtension(
        colors: const ClerkThemeColors(
          background: _darkBackground,
          altBackground: _darkSurfaceElevated,
          borderSide: _darkDivider,
          text: _darkTextPrimary,
          icon: _darkTextPrimary,
          lightweightText: _darkTextSecondary,
          error: _darkError,
          accent: _darkTextPrimary,
        ),
      ),
    ],
  );

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: _lightBackground,
    fontFamily: 'DM Sans',
    colorScheme: const ColorScheme.light(
      primary: _lightTextPrimary,
      onPrimary: _lightBackground,
      secondary: accentOnLight,
      surface: _lightSurface,
      surfaceContainerHighest: _lightSurfaceElevated,
      onSurface: _lightTextPrimary,
      onSurfaceVariant: _lightTextSecondary,
      outline: _lightDivider,
      outlineVariant: _lightDivider,
      error: _lightError,
      onError: _lightBackground,
    ),
    textTheme: _buildTextTheme(ThemeData.light().textTheme, _lightTextPrimary),
    appBarTheme: const AppBarTheme(
      backgroundColor: _lightBackground,
      foregroundColor: _lightTextPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
    ),
    cardTheme: CardThemeData(
      color: _lightSurface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: _lightDivider, width: 0.5),
      ),
      margin: EdgeInsets.zero,
    ),
    dividerTheme: const DividerThemeData(
      color: _lightDivider,
      thickness: 0.5,
      space: 0,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: _lightSurface,
      modalBackgroundColor: _lightSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: _lightSurfaceElevated,
      side: const BorderSide(color: _lightDivider, width: 0.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      selectedColor: _lightTextPrimary,
      checkmarkColor: _lightBackground,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _lightSurfaceElevated,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _lightTextTertiary),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: const TextStyle(fontSize: 15, color: _lightTextTertiary),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: _lightTextPrimary,
        foregroundColor: _lightBackground,
        minimumSize: const Size(88, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: _lightTextPrimary,
        side: const BorderSide(color: _lightDivider),
        minimumSize: const Size(88, 46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    iconTheme: const IconThemeData(color: _lightTextPrimary, size: 20),
    cupertinoOverrideTheme: const CupertinoThemeData(
      brightness: Brightness.light,
      primaryColor: accentOnLight,
    ),
    extensions: <ThemeExtension<dynamic>>[
      ClerkThemeExtension(
        colors: const ClerkThemeColors(
          background: _lightBackground,
          altBackground: _lightSurfaceElevated,
          borderSide: _lightDivider,
          text: _lightTextPrimary,
          icon: _lightTextPrimary,
          lightweightText: _lightTextSecondary,
          error: _lightError,
          accent: _lightTextPrimary,
        ),
      ),
    ],
  );
}

extension AppColors on BuildContext {
  Color get textSecondary => Theme.of(this).colorScheme.onSurfaceVariant;
  Color get textTertiary => Theme.of(this).brightness == Brightness.dark
      ? const Color(0xFF6B6B6B)
      : const Color(0xFF9A9A9A);
  Color get divider => Theme.of(this).colorScheme.outline;
  Color get surfaceElevated =>
      Theme.of(this).colorScheme.surfaceContainerHighest;
  Color get accentText => Theme.of(this).brightness == Brightness.dark
      ? AppTheme.accent
      : AppTheme.accentOnLight;
  Color get primaryFill => Theme.of(this).colorScheme.primary;
  Color get onPrimaryFill => Theme.of(this).colorScheme.onPrimary;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
