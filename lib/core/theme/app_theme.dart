import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

const _font = 'Manrope';

/// Tabular figures so amounts line up in lists and don't jitter as they change.
const tabular = [FontFeature.tabularFigures()];

abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final dark = b == Brightness.dark;
    final c = dark ? BucklogColors.dark : BucklogColors.light;
    final scheme = ColorScheme(
      brightness: b,
      primary: dark ? Palette.green300 : Palette.green600,
      onPrimary: dark ? Palette.green900 : Colors.white,
      primaryContainer: dark ? const Color(0xFF184D3E) : Palette.green100,
      onPrimaryContainer: dark ? Palette.green100 : Palette.green900,
      secondary: Palette.saffron,
      onSecondary: Palette.ink,
      secondaryContainer: dark ? const Color(0xFF3B2A12) : const Color(0xFFFFE9CC),
      onSecondaryContainer: dark ? const Color(0xFFFFD9A6) : const Color(0xFF5C3600),
      tertiary: c.info,
      onTertiary: Colors.white,
      error: c.danger,
      onError: Colors.white,
      errorContainer: c.dangerSoft,
      onErrorContainer: c.danger,
      surface: c.paper,
      onSurface: c.ink,
      onSurfaceVariant: c.inkMuted,
      surfaceContainerLowest: c.card,
      surfaceContainerLow: c.card,
      surfaceContainer: c.card,
      surfaceContainerHigh: c.sunken,
      surfaceContainerHighest: c.sunken,
      outline: c.line,
      outlineVariant: c.line,
      inverseSurface: c.ink,
      onInverseSurface: c.paper,
      inversePrimary: dark ? Palette.green600 : Palette.green300,
      shadow: Colors.black,
      scrim: Colors.black,
    );

    final text = _textTheme(c);

    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      fontFamily: _font,
      textTheme: text,
      scaffoldBackgroundColor: c.paper,
      canvasColor: c.paper,
      splashFactory: InkSparkle.splashFactory,
      extensions: [c],
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarTheme(
        backgroundColor: c.paper,
        surfaceTintColor: Colors.transparent,
        foregroundColor: c.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
        systemOverlayStyle: dark
            ? SystemUiOverlayStyle.light.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: c.card,
              )
            : SystemUiOverlayStyle.dark.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: c.card,
              ),
      ),
      cardTheme: CardThemeData(
        color: c.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: Radii.card,
          side: BorderSide(color: c.line),
        ),
      ),
      dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 56),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          shape: const RoundedRectangleBorder(borderRadius: Radii.field),
          textStyle: text.labelLarge?.copyWith(fontSize: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 56),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          foregroundColor: c.ink,
          side: BorderSide(color: c.line, width: 1.2),
          shape: const RoundedRectangleBorder(borderRadius: Radii.field),
          textStyle: text.labelLarge?.copyWith(fontSize: 16),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: text.labelLarge,
          shape: const RoundedRectangleBorder(borderRadius: Radii.field),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: c.ink),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.card,
        hintStyle: text.bodyLarge?.copyWith(color: c.inkFaint),
        labelStyle: text.bodyLarge?.copyWith(color: c.inkMuted),
        floatingLabelStyle: text.bodyMedium?.copyWith(color: scheme.primary),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Space.lg,
          vertical: Space.lg,
        ),
        border: OutlineInputBorder(
          borderRadius: Radii.field,
          borderSide: BorderSide(color: c.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: Radii.field,
          borderSide: BorderSide(color: c.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: Radii.field,
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.card,
        side: BorderSide(color: c.line),
        shape: const StadiumBorder(),
        labelStyle: text.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: c.card,
        showDragHandle: true,
        dragHandleColor: c.line,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.xl)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.xl),
        ),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium?.copyWith(color: c.inkMuted),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.ink,
        contentTextStyle: text.bodyMedium?.copyWith(color: c.paper),
        actionTextColor: dark ? Palette.green600 : Palette.green300,
        shape: const RoundedRectangleBorder(borderRadius: Radii.field),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: c.inkMuted,
        titleTextStyle: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
        subtitleTextStyle: text.bodySmall?.copyWith(color: c.inkMuted),
        contentPadding: const EdgeInsets.symmetric(horizontal: Space.page),
        minVerticalPadding: Space.md,
      ),
      switchTheme: SwitchThemeData(
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.transparent : c.line,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        elevation: 2,
        focusElevation: 2,
        hoverElevation: 3,
        highlightElevation: 3,
        shape: const RoundedRectangleBorder(borderRadius: Radii.card),
        extendedTextStyle: text.labelLarge,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: c.sunken,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: c.card,
          selectedBackgroundColor: scheme.primaryContainer,
          selectedForegroundColor: scheme.onPrimaryContainer,
          side: BorderSide(color: c.line),
          textStyle: text.labelLarge,
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }

  static TextTheme _textTheme(BucklogColors c) {
    TextStyle s(double size, FontWeight w, {double h = 1.3, double ls = 0}) =>
        TextStyle(
          fontFamily: _font,
          fontSize: size,
          fontWeight: w,
          height: h,
          letterSpacing: ls,
          color: c.ink,
        );
    return TextTheme(
      displayLarge: s(48, FontWeight.w800, h: 1.05, ls: -1.5),
      displayMedium: s(40, FontWeight.w800, h: 1.1, ls: -1.2),
      displaySmall: s(32, FontWeight.w800, h: 1.1, ls: -0.8),
      headlineLarge: s(28, FontWeight.w700, h: 1.15, ls: -0.6),
      headlineMedium: s(24, FontWeight.w700, h: 1.2, ls: -0.4),
      headlineSmall: s(20, FontWeight.w700, h: 1.25, ls: -0.2),
      titleLarge: s(18, FontWeight.w700, h: 1.3, ls: -0.2),
      titleMedium: s(16, FontWeight.w700, h: 1.35),
      titleSmall: s(14, FontWeight.w700, h: 1.35),
      bodyLarge: s(16, FontWeight.w500, h: 1.45),
      bodyMedium: s(14, FontWeight.w500, h: 1.45),
      bodySmall: s(12.5, FontWeight.w500, h: 1.4),
      labelLarge: s(14, FontWeight.w700, h: 1.2, ls: 0.1),
      labelMedium: s(12.5, FontWeight.w700, h: 1.2, ls: 0.2),
      labelSmall: s(11, FontWeight.w700, h: 1.2, ls: 0.6),
    );
  }
}
