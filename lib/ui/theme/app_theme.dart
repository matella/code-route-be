import 'package:flutter/material.dart';

/// Belgian road-sign & arcade-inspired design system for CodeRoute BE.
class AppTheme {
  const AppTheme._();

  static const Color belgianBlue = Color(0xFF0055A4);
  static const Color dangerRed = Color(0xFFD92B2B);
  static const Color signalAmber = Color(0xFFF59E0B);
  static const Color safeGreen = Color(0xFF16A34A);
  static const Color surfaceBg = Color(0xFFF8FAFC);
  static const Color inkDark = Color(0xFF0F172A);

  static const Color belgianBlueDeep = Color(0xFF003870);
  static const Color belgianBlueSoft = Color(0xFFEFF6FF);
  static const Color dangerRedSoft = Color(0xFFFEF2F2);
  static const Color signalAmberSoft = Color(0xFFFFFBEB);
  static const Color safeGreenSoft = Color(0xFFF0FDF4);
  static const Color cardBorder = Color(0xFFE2E8F0);
  static const Color inkMuted = Color(0xFF475569);

  static const double maxContentWidth = 560.0;

  static ThemeData light() {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: belgianBlue,
      brightness: Brightness.light,
    );
    final colorScheme = baseScheme.copyWith(
      primary: belgianBlue,
      onPrimary: Colors.white,
      secondary: signalAmber,
      onSecondary: inkDark,
      error: dangerRed,
      onError: Colors.white,
      surface: Colors.white,
      onSurface: inkDark,
      onSurfaceVariant: inkMuted,
      outline: const Color(0xFFCBD5E1),
      outlineVariant: cardBorder,
    );

    final baseText = Typography.material2021().black.apply(
      bodyColor: inkDark,
      displayColor: inkDark,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: surfaceBg,
      textTheme: baseText.copyWith(
        headlineMedium: baseText.headlineMedium?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
          color: inkDark,
        ),
        titleLarge: baseText.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
          color: inkDark,
        ),
        titleMedium: baseText.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: inkDark,
        ),
        titleSmall: baseText.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: inkDark,
        ),
        bodyLarge: baseText.bodyLarge?.copyWith(height: 1.4, color: inkDark),
        bodyMedium: baseText.bodyMedium?.copyWith(height: 1.4, color: inkDark),
        bodySmall: baseText.bodySmall?.copyWith(height: 1.35, color: inkMuted),
        labelLarge: baseText.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: inkDark,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleSpacing: 16,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: cardBorder, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: belgianBlue,
          foregroundColor: Colors.white,
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: belgianBlue,
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          side: const BorderSide(color: belgianBlue, width: 1.5),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: belgianBlueSoft,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: isSelected ? belgianBlue : inkMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: isSelected ? belgianBlue : inkMuted,
          );
        }),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      dividerTheme: const DividerThemeData(
        color: cardBorder,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
