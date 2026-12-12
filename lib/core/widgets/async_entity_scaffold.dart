import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/placeholder_scaffold.dart';
import 'package:fundsy/l10n/error_messages.dart';

/// For full-screen routes that load one entity by id: shows a loading,
/// not-found or error screen, and calls [builder] once the entity is loaded.
class AsyncEntityScaffold<T extends Object> extends StatelessWidget {
  const AsyncEntityScaffold({
    super.key,
    required this.value,
    required this.title,
    required this.notFoundMessage,
    required this.builder,
  });

  final AsyncValue<T?> value;

  /// App bar title while loading or when something went wrong.
  final String title;
  final String notFoundMessage;
  final Widget Function(T entity) builder;

  @override
  Widget build(BuildContext context) {
    return switch (value) {
      AsyncData(value: final T entity) => builder(entity),
      AsyncData() => PlaceholderScaffold(title: title, icon: Symbols.search_off_rounded, message: notFoundMessage),
      AsyncError(:final error) => PlaceholderScaffold(
        title: title,
        icon: Symbols.error_rounded,
        message: appErrorMessage(context, error),
      ),
      _ => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(child: CircularProgressIndicator(color: context.accent)),
      ),
    };
  }
}
