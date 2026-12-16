import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/app/themes/app_themes.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';
import 'package:fundsy/core/widgets/two_pane_layout.dart';
import 'package:fundsy/features/accounts/domain/entities/net_worth.dart';
import 'package:fundsy/features/accounts/presentation/pages/accounts_screen.dart';
import 'package:fundsy/features/accounts/presentation/providers/account_provider.dart';
import 'package:fundsy/features/accounts/presentation/widgets/net_worth_card.dart';
import 'package:fundsy/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fixtures.dart';

Future<void> _pumpAt(WidgetTester tester, double width, Widget body) async {
  tester.view
    ..physicalSize = Size(width, 800.0)
    ..devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: body),
    ),
  );
  await tester.pumpAndSettle();
}

Widget _layout() => TwoPaneLayout(
  single: (_) => const Text('single'),
  start: (_) => const SizedBox.expand(key: Key('start')),
  end: (_) => const SizedBox.expand(key: Key('end')),
);

void main() {
  group('TwoPaneLayout', () {
    testWidgets('stays in one column under 840 wide', (tester) async {
      await _pumpAt(tester, 839.0, _layout());
      expect(find.text('single'), findsOneWidget);
      expect(find.byKey(const Key('start')), findsNothing);
    });

    testWidgets('splits 2 : 3 from 840 wide', (tester) async {
      await _pumpAt(tester, 1000.0, _layout());
      expect(find.text('single'), findsNothing);
      final start = tester.getRect(find.byKey(const Key('start')));
      final end = tester.getRect(find.byKey(const Key('end')));
      expect(start.left, 0.0);
      expect(end.right, closeTo(1000.0, 0.001));
      expect(end.left, greaterThan(start.right));
      expect(start.width / end.width, closeTo(2 / 3, 0.01));
    });

    testWidgets('caps both columns together at the wide width', (tester) async {
      await _pumpAt(tester, 1600.0, _layout());
      final start = tester.getRect(find.byKey(const Key('start')));
      final end = tester.getRect(find.byKey(const Key('end')));
      expect(end.right - start.left, closeTo(ContentWidth.wide, 0.001));
      expect(start.left, (1600.0 - ContentWidth.wide) / 2);
    });
  });

  group('TwoPaneScrollView', () {
    Widget view({List<Widget>? end}) => TwoPaneScrollView(
      start: const [SliverToBoxAdapter(child: Text('summary'))],
      end: end ?? const [SliverToBoxAdapter(child: Text('list'))],
    );

    testWidgets('one scroll view with both parts when narrow', (tester) async {
      await _pumpAt(tester, 412.0, view());
      expect(find.byType(CustomScrollView), findsOneWidget);
      expect(find.text('summary'), findsOneWidget);
      expect(find.text('list'), findsOneWidget);
    });

    testWidgets('a scroll view per column when wide', (tester) async {
      await _pumpAt(tester, 1200.0, view());
      expect(find.byType(CustomScrollView), findsNWidgets(2));
      expect(tester.getTopLeft(find.text('list')).dx, greaterThan(tester.getTopLeft(find.text('summary')).dx));
    });

    testWidgets('stays in one column without an end part', (tester) async {
      await _pumpAt(tester, 1200.0, view(end: const []));
      expect(find.byType(CustomScrollView), findsOneWidget);
    });
  });

  testWidgets('Accounts keeps the Net Worth card on the left and the accounts on the right', (tester) async {
    final account = wallet();
    await _pumpAt(
      tester,
      1200.0,
      ProviderScope(
        overrides: [
          accountsProvider.overrideWith((ref) async => [account]),
          netWorthProvider.overrideWith((ref) async => NetWorth(assets: php(150000), liabilities: php(0))),
        ],
        child: const AccountsScreen(),
      ),
    );
    final card = tester.getRect(find.byType(NetWorthCard));
    final add = tester.getRect(find.text('Add account'));
    final walletRow = tester.getRect(find.text('Wallet'));
    expect(add.left, greaterThan(card.right));
    expect(walletRow.left, greaterThan(card.right));

    // Scrolling the accounts column leaves the card where it is.
    await tester.drag(find.text('Wallet'), const Offset(0.0, -200.0));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(NetWorthCard)), card);
  });
}
