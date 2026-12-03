import 'package:material_ui/material_ui.dart';

/// Design tokens. Every color used by more than one widget lives here.
abstract final class AtmosColors {
  static const backgroundTop = Color(0xFF0A1530);
  static const backgroundBottom = Color(0xFF14264B);

  static const surface = Color(0xFF152747);
  static const surfaceBorder = Color(0x33A9C7FF);

  /// Border of interactive controls; strong enough to be seen (3:1 or more).
  static const outline = Color(0xFF7C93BD);

  static const onSurface = Color(0xFFF2F6FF);
  static const onSurfaceMuted = Color(0xFFAFC0DC);

  static const primary = Color(0xFF6EC1FF);
  static const onPrimary = Color(0xFF06233F);

  static const error = Color(0xFFFF8A80);
  static const errorContainer = Color(0xFF4A1F28);
  static const onErrorContainer = Color(0xFFFFD9D6);

  static const infoContainer = Color(0xFF1B3A63);
  static const onInfoContainer = Color(0xFFDCEBFF);

  static const sun = Color(0xFFFFC857);
  static const moon = Color(0xFFFFE0A3);
  static const cloud = Color(0xFFD6E8FF);
  static const rain = Color(0xFF6EC1FF);
  static const snow = Color(0xFFEAF5FF);
  static const bolt = Color(0xFFFFD166);
  static const ok = Color(0xFF5BE3A0);
}

abstract final class AtmosTheme {
  static ThemeData dark() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AtmosColors.primary,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AtmosColors.primary,
          onPrimary: AtmosColors.onPrimary,
          surface: AtmosColors.surface,
          onSurface: AtmosColors.onSurface,
          onSurfaceVariant: AtmosColors.onSurfaceMuted,
          outline: AtmosColors.outline,
          outlineVariant: AtmosColors.surfaceBorder,
          error: AtmosColors.error,
          onError: const Color(0xFF3B0A0A),
          errorContainer: AtmosColors.errorContainer,
          onErrorContainer: AtmosColors.onErrorContainer,
          secondaryContainer: AtmosColors.infoContainer,
          onSecondaryContainer: AtmosColors.onInfoContainer,
        );

    final base = ThemeData(colorScheme: scheme, useMaterial3: true);
    final text = base.textTheme.apply(
      bodyColor: AtmosColors.onSurface,
      displayColor: AtmosColors.onSurface,
    );

    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );

    return base.copyWith(
      // The background is painted once, behind the navigator (see AtmosApp).
      scaffoldBackgroundColor: Colors.transparent,
      textTheme: text.copyWith(
        displayLarge: text.displayLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -2,
        ),
        headlineMedium: text.headlineMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        headlineSmall: text.headlineSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: const Color(0x14FFFFFF),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
        border: border(AtmosColors.outline),
        enabledBorder: border(AtmosColors.outline),
        focusedBorder: border(AtmosColors.primary, 2),
        errorBorder: border(AtmosColors.error),
        focusedErrorBorder: border(AtmosColors.error, 2),
        prefixIconColor: AtmosColors.onSurfaceMuted,
        suffixIconColor: AtmosColors.onSurfaceMuted,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: const StadiumBorder(),
          foregroundColor: AtmosColors.onSurface,
          side: const BorderSide(color: AtmosColors.outline),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AtmosColors.primary,
        linearTrackColor: Color(0x33FFFFFF),
      ),
    );
  }
}
