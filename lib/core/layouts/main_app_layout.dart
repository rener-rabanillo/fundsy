import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/l10n/l10n.dart';

class MainAppLayout extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  /// App bar actions for a branch index, replacing the default notification
  /// and search buttons when it returns a list (e.g. the Plan tab's month
  /// stepper). Return null to keep the defaults.
  final List<Widget>? Function(int branchIndex)? actionsFor;

  /// The menu the app bar's leading button opens.
  final Widget? drawer;

  const MainAppLayout({super.key, required this.navigationShell, this.actionsFor, this.drawer});

  @override
  Widget build(BuildContext context) {
    final navigationTheme = NavigationBarTheme.of(context);
    final l10n = context.l10n;
    final titles = [l10n.navHome, l10n.navAccounts, l10n.navPlan, l10n.navTransactions];
    return Scaffold(
      appBar: AppBar(
        leading: Builder(
          builder: (context) =>
              IconButton(onPressed: () => Scaffold.of(context).openDrawer(), icon: const Icon(Symbols.menu_rounded)),
        ),
        title: Text(titles[navigationShell.currentIndex]),
        actions:
            actionsFor?.call(navigationShell.currentIndex) ??
            [
              IconButton(onPressed: () {}, icon: const Icon(Symbols.notifications_none_rounded)),
              IconButton(onPressed: () {}, icon: const Icon(Symbols.search_rounded)),
            ],
      ),
      drawer: drawer,
      body: navigationShell,
      bottomNavigationBar: NavigationBarTheme(
        // Long labels end with an ellipsis instead of wrapping.
        data: navigationTheme.copyWith(
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => (navigationTheme.labelTextStyle?.resolve(states) ?? Theme.of(context).textTheme.labelMedium)
                ?.copyWith(overflow: TextOverflow.ellipsis),
          ),
        ),
        child: NavigationBar(
          // Slot 2 holds the add-transaction button (one for every tab), in
          // line with the destinations, so the bar's slots are the branch
          // indexes with 2 and 3 shifted up by one.
          selectedIndex: _slotOf(navigationShell.currentIndex),
          onDestinationSelected: (slot) {
            if (slot != _gapSlot) navigationShell.goBranch(slot < _gapSlot ? slot : slot - 1);
          },
          destinations: [
            NavigationDestination(
              icon: Icon(Symbols.home_rounded),
              selectedIcon: Icon(Symbols.home_rounded, fill: 1.0),
              label: titles[0],
            ),
            NavigationDestination(
              icon: Icon(Symbols.wallet_rounded),
              selectedIcon: Icon(Symbols.wallet_rounded, fill: 1.0),
              label: titles[1],
            ),
            Center(
              child: FloatingActionButton(
                tooltip: l10n.addTransaction,
                onPressed: () => context.pushNamed('new-transaction'),
                child: const Icon(Symbols.add_rounded),
              ),
            ),
            NavigationDestination(
              icon: Icon(Symbols.inventory_rounded),
              selectedIcon: Icon(Symbols.inventory_rounded, fill: 1.0),
              label: titles[2],
            ),
            NavigationDestination(
              icon: Icon(Symbols.payments_rounded),
              selectedIcon: Icon(Symbols.payments_rounded, fill: 1.0),
              label: titles[3],
            ),
          ],
        ),
      ),
    );
  }

  static const int _gapSlot = 2;

  static int _slotOf(int branchIndex) => branchIndex < _gapSlot ? branchIndex : branchIndex + 1;
}
