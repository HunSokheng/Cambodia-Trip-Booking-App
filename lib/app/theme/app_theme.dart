import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

/// Light and dark Material 3 themes built from one seed so both modes share
/// a tonal palette that meets contrast guidelines.
abstract final class AppTheme {
  /// Bundled font used for Khmer script; Latin text keeps the platform font.
  static const khmerFont = 'NotoSansKhmer';

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final generatedScheme = ColorScheme.fromSeed(
      seedColor: AppColors.brand,
      secondary: brightness == Brightness.light ? AppColors.lagoon : null,
      brightness: brightness,
    );
    final scheme = brightness == Brightness.light
        ? generatedScheme.copyWith(
            surface: AppColors.canvas,
            surfaceDim: AppColors.containerHighest,
            surfaceBright: AppColors.card,
            surfaceContainerLowest: Colors.white,
            surfaceContainerLow: AppColors.card,
            surfaceContainer: AppColors.container,
            surfaceContainerHigh: AppColors.container,
            surfaceContainerHighest: AppColors.containerHighest,
            onSurface: AppColors.onCanvas,
            onSurfaceVariant: AppColors.onCanvasVariant,
          )
        : generatedScheme;
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
    );
    final text = _typography(base.textTheme);

    const controlShape = RoundedRectangleBorder(
      borderRadius: AppRadius.control,
    );
    return base.copyWith(
      textTheme: text,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: controlShape,
          textStyle: text.titleMedium,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: controlShape,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        border: const OutlineInputBorder(
          borderRadius: AppRadius.control,
          borderSide: BorderSide.none,
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: AppRadius.control,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.control,
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.control,
          borderSide: BorderSide(color: scheme.error),
        ),
        contentPadding: const EdgeInsets.all(AppSpacing.lg),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: const StadiumBorder(),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  /// Typography: weight/letter-spacing adjustments, and Noto Sans Khmer as a
  /// fallback on every style so Khmer renders consistently on all devices.
  static TextTheme _typography(TextTheme base) {
    TextStyle? k(TextStyle? s, {FontWeight? weight, double? spacing}) =>
        s?.copyWith(
          fontWeight: weight,
          letterSpacing: spacing,
          fontFamilyFallback: const [khmerFont],
        );
    return base.copyWith(
      displaySmall: k(base.displaySmall),
      headlineMedium: k(
        base.headlineMedium,
        weight: FontWeight.w700,
        spacing: -0.5,
      ),
      headlineSmall: k(
        base.headlineSmall,
        weight: FontWeight.w700,
        spacing: -0.3,
      ),
      titleLarge: k(base.titleLarge, weight: FontWeight.w700),
      titleMedium: k(base.titleMedium, weight: FontWeight.w600),
      titleSmall: k(base.titleSmall, weight: FontWeight.w600),
      bodyLarge: k(base.bodyLarge),
      bodyMedium: k(base.bodyMedium),
      bodySmall: k(base.bodySmall),
      labelLarge: k(base.labelLarge),
      labelMedium: k(base.labelMedium),
      labelSmall: k(base.labelSmall),
    );
  }
}
