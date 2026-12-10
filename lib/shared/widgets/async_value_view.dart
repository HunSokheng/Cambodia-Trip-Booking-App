import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/localization/l10n.dart';
import '../../app/theme/app_tokens.dart';
import '../../core/widgets/state_views.dart';

/// Renders an [AsyncValue] with the app's standard loading and error states.
/// Keeps showing previous data while a refresh is in flight.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    required this.value,
    required this.data,
    this.onRetry,
    this.loadingMessage,
    this.errorTitle,
    this.standalone = false,
    super.key,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback? onRetry;
  final String? loadingMessage;
  final String? errorTitle;

  /// For pushed screens: wraps loading/error states in a [Scaffold] with a
  /// back button (the data builder supplies its own Scaffold).
  final bool standalone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasData = value.hasValue;
    Widget child = switch (value) {
      AsyncValue(:final T value) when hasData => data(value),
      AsyncError(:final error) => MessageView.error(
        title: errorTitle ?? l10n.errorTitle,
        message: context.formats.error(error),
        actionLabel: l10n.retry,
        onRetry: onRetry,
      ),
      _ => LoadingView(message: loadingMessage ?? l10n.loading),
    };
    if (standalone && !hasData) {
      child = Scaffold(appBar: AppBar(), body: child);
    }
    return AnimatedSwitcher(
      duration: AppDurations.medium,
      child: KeyedSubtree(
        key: ValueKey(hasData ? 'data' : value.runtimeType),
        child: child,
      ),
    );
  }
}
