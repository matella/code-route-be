import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Semantic theme tokens delivering two restrained, human-crafted palettes:
/// - **Belgian Slate & Porcelain** (Light): cool architectural `#F4F6F9` canvas,
///   crisp `#FFFFFF` surfaces, `#DCE2EC` 1px slate hairlines, `#0F172A` ink,
///   and surgical Belgian Cobalt `#0052B4`.
/// - **Night Cockpit** (Dark): deep slate `#0B0E14` canvas, `#121722` surfaces,
///   `#232C3D` hairlines, `#F1F5F9` ink, and crisp cobalt `#3B82F6`.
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
    required this.shadowColor,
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
  final Color shadowColor;

  static const AppColors light = AppColors(
    canvas: Color(0xFFF4F6F9),
    card: Color(0xFFFFFFFF),
    cardElevated: Color(0xFFEEF2F6),
    border: Color(0xFFDCE2EC),
    ink: Color(0xFF0F172A),
    inkMuted: Color(0xFF526075),
    primaryAccent: AppTheme.belgianBlue,
    primarySoft: Color(0xFFEAF1FB),
    primaryBorder: Color(0xFFC2D6F2),
    primaryText: Color(0xFF00489E),
    green: AppTheme.safeGreen,
    greenSoft: Color(0xFFEDF9F2),
    greenBorder: Color(0xFFBBF7D0),
    greenText: Color(0xFF156D3B),
    amber: AppTheme.signalAmber,
    amberSoft: Color(0xFFFEF7E6),
    amberBorder: Color(0xFFFDE68A),
    amberText: Color(0xFF92400E),
    red: AppTheme.dangerRed,
    redSoft: Color(0xFFFEF1F2),
    redBorder: Color(0xFFFECDD3),
    redText: Color(0xFFB91C1C),
    signPlateBg: Colors.transparent,
    signPlateBorder: Colors.transparent,
    examCtaBg: Color(0xFF0F172A),
    examCtaFg: Color(0xFFFFFFFF),
    progressTrack: Color(0xFFE2E8F0),
    shadowColor: Color(0x060F172A),
  );

  static const AppColors dark = AppColors(
    canvas: Color(0xFF0B0E14),
    card: Color(0xFF121722),
    cardElevated: Color(0xFF19202E),
    border: Color(0xFF232C3D),
    ink: Color(0xFFF1F5F9),
    inkMuted: Color(0xFF8E9BB0),
    primaryAccent: Color(0xFF3B82F6),
    primarySoft: Color(0xFF132038),
    primaryBorder: Color(0xFF233E6E),
    primaryText: Color(0xFF7FB0FF),
    green: Color(0xFF22C55E),
    greenSoft: Color(0xFF0B2518),
    greenBorder: Color(0xFF185C37),
    greenText: Color(0xFF7BE0A0),
    amber: Color(0xFFFBBF24),
    amberSoft: Color(0xFF2B1C08),
    amberBorder: Color(0xFF7A4B0A),
    amberText: Color(0xFFFCD977),
    red: Color(0xFFEF4444),
    redSoft: Color(0xFF2D1214),
    redBorder: Color(0xFF7A2024),
    redText: Color(0xFFFDA4A4),
    // Light matte plate keeps white-ground/dark-stroke Belgian road signs crisp.
    signPlateBg: Color(0xFFF8FAFC),
    signPlateBorder: Color(0xFF2D384D),
    examCtaBg: Color(0xFFF1F5F9),
    examCtaFg: Color(0xFF0B0E14),
    progressTrack: Color(0xFF1E2636),
    shadowColor: Color(0x28000000),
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
    Color? shadowColor,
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
      shadowColor: shadowColor ?? this.shadowColor,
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
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
    );
  }
}

/// Curated Belgian Precision Editorial design system for CodeRoute BE.
class AppTheme {
  const AppTheme._();

  static const String fontFamily = 'PlusJakartaSans';

  static const Color belgianBlue = Color(0xFF0052B4);
  static const Color dangerRed = Color(0xFFD92B2B);
  static const Color signalAmber = Color(0xFFF59E0B);
  static const Color safeGreen = Color(0xFF16A34A);
  static const Color surfaceBg = Color(0xFFF4F6F9);
  static const Color inkDark = Color(0xFF0F172A);

  static const Color belgianBlueDeep = Color(0xFF003275);
  static const Color belgianBlueSoft = Color(0xFFEAF1FB);
  static const Color dangerRedSoft = Color(0xFFFEF1F2);
  static const Color signalAmberSoft = Color(0xFFFEF7E6);
  static const Color safeGreenSoft = Color(0xFFEDF9F2);
  static const Color cardBorder = Color(0xFFDCE2EC);
  static const Color inkMuted = Color(0xFF526075);

  static const double maxContentWidth = 560.0;
  static const double maxStudyWidth = 680.0;
  static const double maxReviewWidth = 920.0;
  static const double maxWebContentWidth = 1040.0;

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
      outline: isDark ? const Color(0xFF334155) : const Color(0xFFC2CBD9),
      outlineVariant: palette.border,
    );

    final appliedText = baseText.apply(
      fontFamily: fontFamily,
      bodyColor: palette.ink,
      displayColor: palette.ink,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.canvas,
      hoverColor: palette.cardElevated.withValues(alpha: 0.72),
      extensions: <ThemeExtension<dynamic>>[palette],
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: brightness,
        primaryColor: palette.primaryAccent,
        scaffoldBackgroundColor: palette.canvas,
        barBackgroundColor: palette.card.withValues(alpha: 0.94),
        textTheme: CupertinoTextThemeData(
          primaryColor: palette.primaryAccent,
          textStyle: TextStyle(
            fontFamily: fontFamily,
            color: palette.ink,
          ),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        },
      ),
      textTheme: appliedText.copyWith(
        headlineMedium: appliedText.headlineMedium?.copyWith(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.6,
          height: 1.15,
          color: palette.ink,
        ),
        titleLarge: appliedText.titleLarge?.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.45,
          height: 1.2,
          color: palette.ink,
        ),
        titleMedium: appliedText.titleMedium?.copyWith(
          fontSize: 15.5,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.25,
          height: 1.28,
          color: palette.ink,
        ),
        titleSmall: appliedText.titleSmall?.copyWith(
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.15,
          height: 1.3,
          color: palette.ink,
        ),
        bodyLarge: appliedText.bodyLarge?.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          height: 1.48,
          color: palette.ink,
        ),
        bodyMedium: appliedText.bodyMedium?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 1.46,
          color: palette.ink,
        ),
        bodySmall: appliedText.bodySmall?.copyWith(
          fontSize: 12.5,
          fontWeight: FontWeight.w400,
          height: 1.42,
          color: palette.inkMuted,
        ),
        labelLarge: appliedText.labelLarge?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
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
        shadowColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: palette.border, width: 1.0),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: isDark ? palette.primaryAccent : belgianBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(64, 46),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 14,
            letterSpacing: -0.1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.ink,
          elevation: 0,
          minimumSize: const Size(64, 46),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          side: BorderSide(color: palette.border, width: 1.0),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 14,
            letterSpacing: -0.1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.card,
        surfaceTintColor: Colors.transparent,
        indicatorColor: palette.primarySoft,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        height: 64,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: fontFamily,
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? palette.primaryText : palette.inkMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: isSelected ? palette.primaryText : palette.inkMuted,
          );
        }),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: palette.border, width: 1.0),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? const Color(0xFF1E293B) : inkDark,
        contentTextStyle: const TextStyle(
          fontFamily: fontFamily,
          color: Colors.white,
          fontWeight: FontWeight.w500,
          fontSize: 13.5,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      dividerTheme: DividerThemeData(
        color: palette.border,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
