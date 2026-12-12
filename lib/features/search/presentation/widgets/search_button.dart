import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/l10n/l10n.dart';

/// The app bar's search action: opens `/search`.
class SearchButton extends StatelessWidget {
  const SearchButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.l10n.search,
    onPressed: () => context.pushNamed('search'),
    icon: const Icon(Symbols.search_rounded),
  );
}
