import 'package:beyond_diary/core/design/components/app_status_view.dart';
import 'package:beyond_diary/core/design/error_text.dart';
import 'package:beyond_diary/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shows loaded data, or that it is loading or failed.
///
/// Data stays on screen while a newer version loads, so pages do not flicker.
class AsyncView<T extends Object> extends StatelessWidget {
  const AsyncView({
    required this.value,
    required this.errorTitle,
    required this.onRetry,
    required this.builder,
    this.loading = const AppStatusView.loading(),
    super.key,
  });

  final AsyncValue<T> value;
  final String errorTitle;

  /// Loads again and finishes when that is done, for example
  /// `ref.refresh(provider.future)`.
  final Future<Object?> Function() onRetry;
  final Widget Function(BuildContext context, T data) builder;
  final Widget loading;

  @override
  Widget build(BuildContext context) => switch (value) {
    AsyncValue(value: final data?) => builder(context, data),
    AsyncValue(hasError: true, :final error) => AppStatusView.error(
      title: errorTitle,
      body: errorText(AppLocalizations.of(context), error),
      onRetry: () async {
        try {
          await onRetry();
        } on Object {
          // The error view stays on screen.
        }
      },
    ),
    _ => loading,
  };
}
