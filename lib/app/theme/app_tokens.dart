import 'package:material_ui/material_ui.dart';

/// Brand colours inspired by the TripLocal concept: local forest green,
/// warm ivory surfaces, and a lagoon accent.
/// Screens use `Theme.of(context).colorScheme`; only the theme reads these.
abstract final class AppColors {
  static const Color brand = Color(0xFF13805F);
  static const Color lagoon = Color(0xFF0F6E6E);
  static const Color star = Color(0xFFF2A516);

  static const Color canvas = Color(0xFFF7F4E9);
  static const Color card = Color(0xFFFFFDF7);
  static const Color container = Color(0xFFF1EDDF);
  static const Color containerHighest = Color(0xFFE8E4D7);
  static const Color onCanvas = Color(0xFF1D332B);
  static const Color onCanvasVariant = Color(0xFF586B62);
}

/// Spacing scale (4-pt grid).
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Horizontal padding for screen content.
  static const double page = 20;
}

/// Corner radii.
abstract final class AppRadius {
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 24;

  static const BorderRadius card = BorderRadius.all(Radius.circular(md));
  static const BorderRadius control = BorderRadius.all(Radius.circular(14));
}

/// Material 3 window-size classes.
enum WindowSize { compact, medium, expanded }

abstract final class Breakpoints {
  static const double medium = 600;
  static const double expanded = 840;

  /// Max width for readable text columns on tablets.
  static const double contentMaxWidth = 720;

  static WindowSize of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= expanded) return WindowSize.expanded;
    if (width >= medium) return WindowSize.medium;
    return WindowSize.compact;
  }
}

/// Motion durations, kept short and subtle.
abstract final class AppDurations {
  static const fast = Duration(milliseconds: 200);
  static const medium = Duration(milliseconds: 300);
}
