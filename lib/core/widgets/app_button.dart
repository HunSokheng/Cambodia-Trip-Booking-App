import 'package:material_ui/material_ui.dart';

enum AppButtonVariant { primary, secondary, text }

/// The app's button: consistent sizing, full-width option and a loading
/// state that disables the button and announces progress to screen readers.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.loading = false,
    this.loadingLabel,
    this.expand = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonVariant variant;
  final bool loading;

  /// Spoken while [loading]; defaults to [label].
  final String? loadingLabel;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final onTap = loading ? null : onPressed;
    final Widget child = loading
        ? Semantics(
            label: loadingLabel ?? label,
            liveRegion: true,
            child: const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          )
        : Text(label);
    final iconWidget = icon == null || loading ? null : Icon(icon);

    final button = switch (variant) {
      AppButtonVariant.primary =>
        iconWidget == null
            ? FilledButton(onPressed: onTap, child: child)
            : FilledButton.icon(
                onPressed: onTap,
                icon: iconWidget,
                label: child,
              ),
      AppButtonVariant.secondary =>
        iconWidget == null
            ? OutlinedButton(onPressed: onTap, child: child)
            : OutlinedButton.icon(
                onPressed: onTap,
                icon: iconWidget,
                label: child,
              ),
      AppButtonVariant.text =>
        iconWidget == null
            ? TextButton(onPressed: onTap, child: child)
            : TextButton.icon(onPressed: onTap, icon: iconWidget, label: child),
    };
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
