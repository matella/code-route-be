import 'package:flutter/material.dart';

/// Semantic theme tokens that adapt seamlessly between Light and Dark modes
/// while preserving authentic Belgian road-sign clarity and WCAG contrast.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.canvas,
    required this.card,
    required this.cardElevated,
    required this.border,
    required this.ink,
    required this.inkMuted,
    required this.primaryAccent,
    required this.primarySoft,
    required this.primaryBorder,
    required this.primaryText,
    required this.green,
    required this.greenSoft,
    required this.greenBorder,
    required this.greenText,
    required this.amber,
    required this.amberSoft,
    required this.amberBorder,
    required this.amberText,
    required this.red,
    required this.redSoft,
    required this.redBorder,
    required this.redText,
    required this.signPlateBg,
    required this.signPlateBorder,
    required this.examCtaBg,
    required this.examCtaFg,
    required this.progressTrack,
  });

  final Color canvas;
  final Color card;
  final Color cardElevated;
  final Color border;
  final Color ink;
  final Color inkMuted;
  final Color primaryAccent;
  final Color primarySoft;
  final Color primaryBorder;
  final Color primaryText;
  final Color green;
  final Color greenSoft;
  final Color greenBorder;
  final Color greenText;
  final Color amber;
  final Color amberSoft;
  final Color amberBorder;
  final Color amberText;
  final Color red;
  final Color redSoft;
  final Color redBorder;
  final Color redText;
  final Color signPlateBg;
  final Color signPlateBorder;
  final Color examCtaBg;
  final Color examCtaFg;
  final Color progressTrack;

  static const AppColors light = AppColors(
    canvas: Color(0xFFF8FAFC),
    card: Color(0xFFFFFFFF),
    cardElevated: Color(0xFFF1F5F9),
    border: Color(0xFFE2E8F0),
    ink: Color(0xFF0F172A),
    inkMuted: Color(0xFF475569),
    primaryAccent: AppTheme.belgianBlue,
    primarySoft: Color(0xFFEFF6FF),
    primaryBorder: Color(0xFFBFDBFE),
    primaryText: AppTheme.belgianBlue,
    green: AppTheme.safeGreen,
    greenSoft: Color(0xFFF0FDF4),
    greenBorder: Color(0xFFBBF7D0),
    greenText: Color(0xFF15803D),
    amber: AppTheme.signalAmber,
    amberSoft: Color(0xFFFFFBEB),
    amberBorder: Color(0xFFFCD34D),
    amberText: Color(0xFF92400E),
    red: AppTheme.dangerRed,
    redSoft: Color(0xFFFEF2F2),
    redBorder: Color(0xFFFECACA),
    redText: AppTheme.dangerRed,
    signPlateBg: Colors.transparent,
    signPlateBorder: Colors.transparent,
    examCtaBg: Color(0xFF0F172A),
    examCtaFg: Color(0xFFFFFFFF),
    progressTrack: Color(0xFFE2E8F0),
  );

  static const AppColors dark = AppColors(
    canvas: Color(0xFF0B1120),
    card: Color(0xFF111827),
    cardElevated: Color(0xFF1E293B),
    border: Color(0xFF283548),
    ink: Color(0xFFF1F5F9),
    inkMuted: Color(0xFF94A3B8),
    primaryAccent: Color(0xFF3B82F6),
    primarySoft: Color(0xFF172554),
    primaryBorder: Color(0xFF1E40AF),
    primaryText: Color(0xFF93C5FD),
    green: Color(0xFF22C55E),
    greenSoft: Color(0xFF052E16),
    greenBorder: Color(0xFF166534),
    greenText: Color(0xFF86EFAC),
    amber: Color(0xFFFBBF24),
    amberSoft: Color(0xFF451A03),
    amberBorder: Color(0xFF92400E),
    amberText: Color(0xFFFDE68A),
    red: Color(0xFFEF4444),
    redSoft: Color(0xFF450A0A),
    redBorder: Color(0xFF991B1B),
    redText: Color(0xFFFCA5A5),
    // Light matte plate keeps white-ground/dark-stroke Belgian road signs crisp.
    signPlateBg: Color(0xFFF1F5F9),
    signPlateBorder: Color(0xFF334155),
    examCtaBg: Color(0xFFF1F5F9),
    examCtaFg: Color(0xFF0F172A),
    progressTrack: Color(0xFF1E293B),
  );

  static AppColors of(BuildContext context) {
    final ext = Theme.of(context).extension<AppColors>();
    if (ext != null) {
      return ext;
    }
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  @override
  AppColors copyWith({
    Color? canvas,
    Color? card,
    Color? cardElevated,
    Color? border,
    Color? ink,
    Color? inkMuted,
    Color? primaryAccent,
    Color? primarySoft,
    Color? primaryBorder,
    Color? primaryText,
    Color? green,
    Color? greenSoft,
    Color? greenBorder,
    Color? greenText,
    Color? amber,
    Color? amberSoft,
    Color? amberBorder,
    Color? amberText,
    Color? red,
    Color? redSoft,
    Color? redBorder,
    Color? redText,
    Color? signPlateBg,
    Color? signPlateBorder,
    Color? examCtaBg,
    Color? examCtaFg,
    Color? progressTrack,
  }) {
    return AppColors(
      canvas: canvas ?? this.canvas,
      card: card ?? this.card,
      cardElevated: cardElevated ?? this.cardElevated,
      border: border ?? this.border,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      primaryAccent: primaryAccent ?? this.primaryAccent,
      primarySoft: primarySoft ?? this.primarySoft,
      primaryBorder: primaryBorder ?? this.primaryBorder,
      primaryText: primaryText ?? this.primaryText,
      green: green ?? this.green,
      greenSoft: greenSoft ?? this.greenSoft,
      greenBorder: greenBorder ?? this.greenBorder,
      greenText: greenText ?? this.greenText,
      amber: amber ?? this.amber,
      amberSoft: amberSoft ?? this.amberSoft,
      amberBorder: amberBorder ?? this.amberBorder,
      amberText: amberText ?? this.amberText,
      red: red ?? this.red,
      redSoft: redSoft ?? this.redSoft,
      redBorder: redBorder ?? this.redBorder,
      redText: redText ?? this.redText,
      signPlateBg: signPlateBg ?? this.signPlateBg,
      signPlateBorder: signPlateBorder ?? this.signPlateBorder,
      examCtaBg: examCtaBg ?? this.examCtaBg,
      examCtaFg: examCtaFg ?? this.examCtaFg,
      progressTrack: progressTrack ?? this.progressTrack,
    );
  }

  @override
  AppColors lerp(covariant ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) {
      return this;
    }
    return AppColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardElevated: Color.lerp(cardElevated, other.cardElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      primaryAccent: Color.lerp(primaryAccent, other.primaryAccent, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      primaryBorder: Color.lerp(primaryBorder, other.primaryBorder, t)!,
      primaryText: Color.lerp(primaryText, other.primaryText, t)!,
      green: Color.lerp(green, other.green, t)!,
      greenSoft: Color.lerp(greenSoft, other.greenSoft, t)!,
      greenBorder: Color.lerp(greenBorder, other.greenBorder, t)!,
      greenText: Color.lerp(greenText, other.greenText, t)!,
      amber: Color.lerp(amber, other.amber, t)!,
      amberSoft: Color.lerp(amberSoft, other.amberSoft, t)!,
      amberBorder: Color.lerp(amberBorder, other.amberBorder, t)!,
      amberText: Color.lerp(amberText, other.amberText, t)!,
      red: Color.lerp(red, other.red, t)!,
      redSoft: Color.lerp(redSoft, other.redSoft, t)!,
      redBorder: Color.lerp(redBorder, other.redBorder, t)!,
      redText: Color.lerp(redText, other.redText, t)!,
      signPlateBg: Color.lerp(signPlateBg, other.signPlateBg, t)!,
      signPlateBorder: Color.lerp(signPlateBorder, other.signPlateBorder, t)!,
      examCtaBg: Color.lerp(examCtaBg, other.examCtaBg, t)!,
      examCtaFg: Color.lerp(examCtaFg, other.examCtaFg, t)!,
      progressTrack: Color.lerp(progressTrack, other.progressTrack, t)!,
    );
  }
}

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

  static ThemeData light() => _build(
    brightness: Brightness.light,
    palette: AppColors.light,
    baseText: Typography.material2021().black,
  );

  static ThemeData dark() => _build(
    brightness: Brightness.dark,
    palette: AppColors.dark,
    baseText: Typography.material2021().white,
  );

  static ThemeData _build({
    required Brightness brightness,
    required AppColors palette,
    required TextTheme baseText,
  }) {
    final isDark = brightness == Brightness.dark;
    final baseScheme = ColorScheme.fromSeed(
      seedColor: belgianBlue,
      brightness: brightness,
    );
    final colorScheme = baseScheme.copyWith(
      primary: palette.primaryAccent,
      onPrimary: Colors.white,
      secondary: palette.amber,
      onSecondary: inkDark,
      error: palette.red,
      onError: Colors.white,
      surface: palette.card,
      onSurface: palette.ink,
      onSurfaceVariant: palette.inkMuted,
      surfaceContainerHighest: palette.cardElevated,
      outline: isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1),
      outlineVariant: palette.border,
    );

    final appliedText = baseText.apply(
      bodyColor: palette.ink,
      displayColor: palette.ink,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.canvas,
      extensions: <ThemeExtension<dynamic>>[palette],
      textTheme: appliedText.copyWith(
        headlineMedium: appliedText.headlineMedium?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
          color: palette.ink,
        ),
        titleLarge: appliedText.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
          color: palette.ink,
        ),
        titleMedium: appliedText.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: palette.ink,
        ),
        titleSmall: appliedText.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: palette.ink,
        ),
        bodyLarge: appliedText.bodyLarge?.copyWith(
          height: 1.4,
          color: palette.ink,
        ),
        bodyMedium: appliedText.bodyMedium?.copyWith(
          height: 1.4,
          color: palette.ink,
        ),
        bodySmall: appliedText.bodySmall?.copyWith(
          height: 1.35,
          color: palette.inkMuted,
        ),
        labelLarge: appliedText.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: palette.card,
        foregroundColor: palette.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleSpacing: 16,
      ),
      cardTheme: CardThemeData(
        color: palette.card,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: palette.border, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: isDark ? palette.primaryAccent : belgianBlue,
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
          foregroundColor: palette.primaryText,
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          side: BorderSide(color: palette.primaryAccent, width: 1.5),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.card,
        surfaceTintColor: Colors.transparent,
        indicatorColor: palette.primarySoft,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: isSelected ? palette.primaryText : palette.inkMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: isSelected ? palette.primaryText : palette.inkMuted,
          );
        }),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? const Color(0xFF1E293B) : inkDark,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 13.5,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerTheme: DividerThemeData(
        color: palette.border,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
