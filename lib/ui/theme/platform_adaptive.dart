import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_theme.dart';

/// Responsive window-size classifications based on available viewport width.
enum AppLayoutClass { compact, medium, expanded }

/// Platform-idiomatic helpers for rendering genuine Desktop/Tablet Web,
/// Material 3 Android, and Cupertino iOS experiences without importing `dart:io`.
///
/// Platform checks use `Theme.of(context).platform` so widget tests can
/// deterministically exercise Android and iOS behaviors via `ThemeData(platform:)`.
class PlatformAdaptive {
  const PlatformAdaptive._();

  static const double compactBreakpoint = 720.0;
  static const double expandedBreakpoint = 1024.0;

  static AppLayoutClass layoutClassForWidth(double width) {
    if (width < compactBreakpoint) {
      return AppLayoutClass.compact;
    }
    if (width < expandedBreakpoint) {
      return AppLayoutClass.medium;
    }
    return AppLayoutClass.expanded;
  }

  static AppLayoutClass layoutClassOf(BuildContext context) {
    return layoutClassForWidth(MediaQuery.sizeOf(context).width);
  }

  static bool isCupertino(BuildContext context) {
    return !kIsWeb && Theme.of(context).platform == TargetPlatform.iOS;
  }

  static bool isAndroid(BuildContext context) {
    return !kIsWeb && Theme.of(context).platform == TargetPlatform.android;
  }

  static bool isWebExperience(BuildContext context) {
    return kIsWeb || MediaQuery.sizeOf(context).width >= compactBreakpoint;
  }

  static ScrollPhysics scrollPhysics(BuildContext context) {
    return isCupertino(context)
        ? const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics())
        : const ClampingScrollPhysics();
  }

  static IconData backIcon(BuildContext context) {
    return isCupertino(context) ? CupertinoIcons.back : Icons.arrow_back_rounded;
  }

  static IconData closeIcon(BuildContext context) {
    return isCupertino(context) ? CupertinoIcons.xmark : Icons.close_rounded;
  }

  static Widget loadingIndicator(BuildContext context, {Color? color}) {
    if (isCupertino(context)) {
      return CupertinoActivityIndicator(radius: 13, color: color);
    }
    return SizedBox(
      width: 28,
      height: 28,
      child: CircularProgressIndicator(
        strokeWidth: 3,
        color: color,
      ),
    );
  }

  /// Creates a platform-idiomatic route transition:
  /// - iOS: `CupertinoPageRoute` (native edge-swipe back + parallax slide)
  /// - Web / medium+ viewports: crisp 160ms fade transition
  /// - Android compact: `MaterialPageRoute`
  static Route<T> adaptivePageRoute<T>({
    required BuildContext context,
    required WidgetBuilder builder,
  }) {
    if (isCupertino(context)) {
      return CupertinoPageRoute<T>(builder: builder);
    }
    if (isWebExperience(context)) {
      return PageRouteBuilder<T>(
        transitionDuration: const Duration(milliseconds: 160),
        reverseTransitionDuration: const Duration(milliseconds: 130),
        pageBuilder: (routeContext, _, _) => builder(routeContext),
        transitionsBuilder: (_, animation, _, child) => FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          ),
          child: child,
        ),
      );
    }
    return MaterialPageRoute<T>(builder: builder);
  }

  /// Displays a `CupertinoAlertDialog` on iOS and a Material 3 `AlertDialog`
  /// on Android and Web.
  static Future<bool?> showConfirmDialog({
    required BuildContext context,
    required String title,
    required String message,
    required String cancelLabel,
    required String confirmLabel,
    bool isDestructive = false,
    bool barrierDismissible = true,
  }) {
    if (isCupertino(context)) {
      return showCupertinoDialog<bool>(
        context: context,
        barrierDismissible: barrierDismissible,
        builder: (dialogContext) => CupertinoAlertDialog(
          title: Text(title),
          content: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(message),
          ),
          actions: <Widget>[
            CupertinoDialogAction(
              isDefaultAction: isDestructive,
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(cancelLabel),
            ),
            CupertinoDialogAction(
              isDestructiveAction: isDestructive,
              isDefaultAction: !isDestructive,
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(confirmLabel),
            ),
          ],
        ),
      );
    }

    final colors = AppColors.of(context);
    return showDialog<bool>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(cancelLabel),
          ),
          FilledButton(
            style: isDestructive
                ? FilledButton.styleFrom(
                    backgroundColor: colors.red,
                    foregroundColor: Colors.white,
                  )
                : null,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
  }

  static SystemUiOverlayStyle systemUiOverlayStyle(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = AppColors.of(context);
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: colors.card,
      systemNavigationBarIconBrightness:
          isDark ? Brightness.light : Brightness.dark,
      systemNavigationBarDividerColor: colors.border,
    );
  }
}
