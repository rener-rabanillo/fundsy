import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/l10n/l10n.dart';

/// The app shell on tablets (600 wide or more, see `ResponsiveLayoutBuilder`):
/// the same app bar, drawer and tabs as `MainAppLayout`, with the
/// navigation on the side as a [NavigationRail] instead of a bottom bar. The
/// add-transaction button heads the rail.
///
/// The rail takes its colors and label styles from the navigation bar theme
/// (the theme files are frozen and have no rail theme), so both look alike.
class TabletAppLayout extends StatelessWidget {
  const TabletAppLayout({super.key, required this.navigationShell, this.actionsFor, this.drawer});

  final StatefulNavigationShell navigationShell;

  /// App bar actions for a branch index (see `MainAppLayout.actionsFor`).
  final List<Widget>? Function(int branchIndex)? actionsFor;

  /// The menu the app bar's leading button opens.
  final Widget? drawer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final titles = [l10n.navHome, l10n.navAccounts, l10n.navPlan, l10n.navTransactions];
    final index = navigationShell.currentIndex;
    return Scaffold(
      appBar: AppBar(
        leading: Builder(
          builder: (context) =>
              IconButton(onPressed: () => Scaffold.of(context).openDrawer(), icon: const Icon(Symbols.menu_rounded)),
        ),
        title: Text(titles[index]),
        actions: actionsFor?.call(index),
      ),
      drawer: drawer,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Rail(
            titles: titles,
            selectedIndex: index,
            onSelected: navigationShell.goBranch,
            addLabel: l10n.addTransaction,
          ),
          Expanded(child: navigationShell),
        ],
      ),
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail({required this.titles, required this.selectedIndex, required this.onSelected, required this.addLabel});

  final List<String> titles;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final String addLabel;

  static const _icons = [
    Symbols.home_rounded,
    Symbols.wallet_rounded,
    Symbols.inventory_rounded,
    Symbols.payments_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final bar = NavigationBarTheme.of(context);
    const selected = {WidgetState.selected};
    const unselected = <WidgetState>{};
    TextStyle? label(Set<WidgetState> states) =>
        bar.labelTextStyle?.resolve(states)?.copyWith(overflow: TextOverflow.ellipsis);

    return SafeArea(
      top: false,
      right: false,
      child: NavigationRail(
        backgroundColor: bar.backgroundColor,
        indicatorColor: bar.indicatorColor,
        indicatorShape: bar.indicatorShape,
        selectedIconTheme: bar.iconTheme?.resolve(selected),
        unselectedIconTheme: bar.iconTheme?.resolve(unselected),
        selectedLabelTextStyle: label(selected),
        unselectedLabelTextStyle: label(unselected),
        labelType: NavigationRailLabelType.all,
        groupAlignment: -1.0,
        leading: Padding(
          padding: const EdgeInsets.only(top: 8.0, bottom: 16.0),
          child: FloatingActionButton(
            tooltip: addLabel,
            elevation: 0.0,
            onPressed: () => context.pushNamed('new-transaction'),
            child: const Icon(Symbols.add_rounded),
          ),
        ),
        selectedIndex: selectedIndex,
        onDestinationSelected: onSelected,
        destinations: [
          for (final (i, icon) in _icons.indexed)
            NavigationRailDestination(icon: Icon(icon), selectedIcon: Icon(icon, fill: 1.0), label: Text(titles[i])),
        ],
      ),
    );
  }
}
