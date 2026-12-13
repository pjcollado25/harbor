import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AppTheme {
  static const blue = Color(0xFF4C9FE0);
  static const aqua = Color(0xFF7EB6D9);
  static const accent = Color(0xFF4C9FE0);
  static const darkCanvas = Color(0xFF07131C);
  static const lightCanvas = Color(0xFFF3F6F8);
  static const foam = Color(0xFFE7EEF4);
  static const ink = Color(0xFF12202C);
  static const tide = Color(0xFF1B6FA8);
  static const safe = Color(0xFF5EE0B7);
  static const dueSoon = Color(0xFFF0C36A);
  static const overdue = Color(0xFFFF8B7A);

  static Color categoryTint(String category) =>
      switch (category.toLowerCase()) {
        'housing' || 'home' || 'rent' => const Color(0xFF6E8FBF),
        'utilities' || 'internet' || 'power' => const Color(0xFF5A9EAA),
        'food' => const Color(0xFF6F9A78),
        'transport' => const Color(0xFF6A8EAE),
        'subscriptions' => const Color(0xFF8A7EAA),
        'health' => const Color(0xFFB07A82),
        'insurance' => const Color(0xFFB39462),
        _ => const Color(0xFF6A8496),
      };

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: Color(0xFF4C9FE0),
      onPrimary: Colors.white,
      secondary: aqua,
      surface: Color(0xFF101C27),
      onSurface: foam,
      error: overdue,
      outline: Color(0xFF243646),
    );
    return _base(
      scheme: scheme,
      canvas: darkCanvas,
      inputFill: const Color(0xFF0C1822),
      focusedBorder: const Color(0xFF4C9FE0),
      divider: const Color(0xFF243646),
    );
  }

  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: tide,
      onPrimary: Colors.white,
      secondary: Color(0xFF2F8FCF),
      surface: Colors.white,
      onSurface: ink,
      error: Color(0xFFB4453A),
      outline: Color(0xFFD5DEE6),
    );
    return _base(
      scheme: scheme,
      canvas: lightCanvas,
      inputFill: Colors.white,
      focusedBorder: tide,
      divider: const Color(0xFFD5DEE6),
    );
  }

  static ThemeData _base({
    required ColorScheme scheme,
    required Color canvas,
    required Color inputFill,
    required Color focusedBorder,
    required Color divider,
  }) {
    final radius = BorderRadius.circular(12);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: canvas,
      canvasColor: canvas,
      dividerColor: divider,
      splashColor: scheme.primary.withValues(alpha: .12),
      highlightColor: scheme.primary.withValues(alpha: .08),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        modalBarrierColor: Color(0x73000000),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        centerTitle: false,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.primary.withValues(alpha: .45)),
          minimumSize: const Size(48, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: scheme.primary),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return scheme.onSurface.withValues(alpha: .7);
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.primary;
          return scheme.outline.withValues(alpha: .7);
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.outline.withValues(alpha: .7)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.outline.withValues(alpha: .55)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: focusedBorder, width: 1.5),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          visualDensity: VisualDensity.compact,
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ),
      textTheme:
          (scheme.brightness == Brightness.dark
                  ? ThemeData.dark()
                  : ThemeData.light())
              .textTheme
              .apply(
                bodyColor: scheme.onSurface,
                displayColor: scheme.onSurface,
              ),
    );
  }
}

extension HarborThemeContext on BuildContext {
  Color harborOnSurface([double alpha = 0.62]) =>
      Theme.of(this).colorScheme.onSurface.withValues(alpha: alpha);

  TextStyle harborMutedText({
    double alpha = 0.62,
    double? fontSize,
    FontWeight? fontWeight,
  }) {
    final theme = Theme.of(this);
    final base = theme.textTheme.bodySmall ?? theme.textTheme.bodyMedium!;
    return base.copyWith(
      fontSize: fontSize ?? base.fontSize,
      fontWeight: fontWeight ?? base.fontWeight,
      color: theme.colorScheme.onSurface.withValues(alpha: alpha),
    );
  }
}
