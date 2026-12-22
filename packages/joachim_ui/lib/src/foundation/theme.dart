import 'package:material_ui/material_ui.dart';

import 'tokens.g.dart';

/// Motion curves of the system: fast, with a light bounce, never blocking.
abstract final class JoachimCurves {
  /// Entrance of toasts, dialogs and the mascot (`cubic-bezier(.2,.9,.3,1.25)`).
  static const Curve enter = Cubic(0.2, 0.9, 0.3, 1.25);

  /// Switch thumb (`cubic-bezier(.2,.9,.3,1.3)`).
  static const Curve bounce = Cubic(0.2, 0.9, 0.3, 1.3);

  /// Progress and screen transitions (`cubic-bezier(.2,.8,.2,1)`).
  static const Curve standard = Cubic(0.2, 0.8, 0.2, 1);
}

/// The "bubble corner" signature: three large corners and the bottom-left
/// one folded (`radius-xs`), so the interface looks like it is talking.
abstract final class JoachimShapes {
  static const Radius _lg = Radius.circular(JoachimRadius.lg);
  static const Radius _xs = Radius.circular(JoachimRadius.xs);
  static const Radius _xl = Radius.circular(JoachimRadius.xl);
  static const Radius _sm = Radius.circular(JoachimRadius.sm);

  /// Cards, toasts, bubbles.
  static const BorderRadius bubble =
      BorderRadius.only(topLeft: _lg, topRight: _lg, bottomRight: _lg, bottomLeft: _xs);

  /// Bubble whose folded corner is bottom-right (mascot on the right).
  static const BorderRadius bubbleRight =
      BorderRadius.only(topLeft: _lg, topRight: _lg, bottomRight: _xs, bottomLeft: _lg);

  /// Dialogs.
  static const BorderRadius dialog =
      BorderRadius.only(topLeft: _xl, topRight: _xl, bottomRight: _xl, bottomLeft: _sm);

  /// Bottom sheets.
  static const BorderRadius sheet = BorderRadius.only(topLeft: _xl, topRight: _xl);

  static const BorderRadius md = BorderRadius.all(Radius.circular(JoachimRadius.md));
  static const BorderRadius pill = BorderRadius.all(Radius.circular(JoachimRadius.pill));
}

/// Builds Material [ThemeData] wired to the Joachim tokens.
///
/// ```dart
/// MaterialApp(
///   theme: JoachimTheme.light(),
///   darkTheme: JoachimTheme.dark(),
///   themeMode: ThemeMode.system,
/// )
/// ```
abstract final class JoachimTheme {
  /// Dark theme, the reference theme (the mascot is drawn for it).
  static ThemeData dark() => fromTokens(JoachimTokens.dark);

  /// Light theme.
  static ThemeData light() => fromTokens(JoachimTokens.light);

  /// Theme for any [JoachimTokens] (for example a `copyWith` of a built-in one).
  static ThemeData fromTokens(JoachimTokens t) {
    final scheme = ColorScheme(
      brightness: t.brightness,
      primary: t.amber,
      onPrimary: t.onAmber,
      primaryContainer: t.amberSoft,
      onPrimaryContainer: t.amberText,
      secondary: t.sage,
      onSecondary: t.brightness == Brightness.light ? const Color(0xFFFFFFFF) : t.bg,
      secondaryContainer: t.sageSoft,
      onSecondaryContainer: t.sageText,
      tertiary: t.infoText,
      onTertiary: t.bg,
      error: t.danger,
      onError: t.onDanger,
      errorContainer: t.dangerSoft,
      onErrorContainer: t.dangerText,
      surface: t.bg,
      onSurface: t.ink,
      onSurfaceVariant: t.inkMuted,
      surfaceContainerLowest: t.bg,
      surfaceContainerLow: t.surface1,
      surfaceContainer: t.surface1,
      surfaceContainerHigh: t.surface2,
      surfaceContainerHighest: t.surface3,
      outline: t.lineStrong,
      outlineVariant: t.line,
      shadow: Colors.black,
      scrim: t.scrim,
      inverseSurface: t.ink,
      onInverseSurface: t.bg,
      inversePrimary: t.amberText,
    );

    TextStyle c(TextStyle s, [Color? color]) => s.copyWith(color: color ?? t.ink);
    final textTheme = TextTheme(
      displayLarge: c(JoachimTypeScale.displayXl),
      displayMedium: c(JoachimTypeScale.displayL),
      displaySmall: c(JoachimTypeScale.titleL),
      headlineLarge: c(JoachimTypeScale.titleL),
      headlineMedium: c(JoachimTypeScale.titleM),
      headlineSmall: c(JoachimTypeScale.titleS),
      titleLarge: c(JoachimTypeScale.titleS),
      titleMedium: c(JoachimTypeScale.bodyL.copyWith(fontWeight: FontWeight.w600)),
      titleSmall: c(JoachimTypeScale.label),
      bodyLarge: c(JoachimTypeScale.bodyL),
      bodyMedium: c(JoachimTypeScale.body),
      bodySmall: c(JoachimTypeScale.bodyS, t.inkMuted),
      labelLarge: c(JoachimTypeScale.label),
      labelMedium: c(JoachimTypeScale.label.copyWith(fontSize: 13)),
      labelSmall: c(JoachimTypeScale.caption),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: t.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: t.bg,
      canvasColor: t.bg,
      fontFamily: 'packages/${JoachimFonts.package}/${JoachimFonts.sans}',
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      dividerColor: t.line,
      dividerTheme: DividerThemeData(color: t.line, thickness: 1, space: 1),
      iconTheme: IconThemeData(color: t.ink, size: 20),
      focusColor: t.amberSoft,
      hoverColor: t.surface2,
      splashFactory: InkRipple.splashFactory,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: t.amber,
        selectionColor: t.amberSoft,
        selectionHandleColor: t.amber,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: t.bg,
        foregroundColor: t.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: c(JoachimTypeScale.titleS),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: t.sage, linearTrackColor: t.surface3),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: t.surface3,
        contentTextStyle: c(JoachimTypeScale.body),
        actionTextColor: t.amberText,
        shape: const RoundedRectangleBorder(borderRadius: JoachimShapes.bubble),
        behavior: SnackBarBehavior.floating,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(color: t.surface3, borderRadius: JoachimShapes.md),
        textStyle: c(JoachimTypeScale.bodyS),
      ),
      extensions: [t],
    );
  }
}

/// Shortcuts to read the Joachim tokens from a [BuildContext].
extension JoachimContext on BuildContext {
  /// The current [JoachimTokens] (colors and shadows). Falls back to the
  /// dark theme when the app theme was not built with [JoachimTheme].
  JoachimTokens get jo {
    final theme = Theme.of(this);
    return theme.extension<JoachimTokens>() ??
        (theme.brightness == Brightness.light ? JoachimTokens.light : JoachimTokens.dark);
  }

  /// Whether animations should be skipped (system "reduce motion" setting).
  bool get joReduceMotion => MediaQuery.maybeDisableAnimationsOf(this) ?? false;
}
