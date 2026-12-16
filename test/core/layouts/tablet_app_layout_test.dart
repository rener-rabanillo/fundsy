import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/app/themes/app_themes.dart';
import 'package:fundsy/core/layouts/main_app_layout.dart';
import 'package:fundsy/core/layouts/tablet_app_layout.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';
import 'package:fundsy/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The app's shell switch (as in `app_router.dart`) over four plain tabs.
GoRouter _router() => GoRouter(
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) => ResponsiveLayoutBuilder(
        phone: (context) => MainAppLayout(navigationShell: navigationShell),
        tablet: (context) => TabletAppLayout(navigationShell: navigationShell),
      ),
      branches: [
        for (final tab in ['home', 'accounts', 'plan', 'transactions'])
          StatefulShellBranch(
            routes: [GoRoute(path: '/$tab', builder: (context, state) => Text('$tab body'))],
          ),
      ],
    ),
    GoRoute(
      path: '/transactions/new',
      name: 'new-transaction',
      builder: (context, state) => const Text('new transaction'),
    ),
  ],
);

Future<void> _pump(WidgetTester tester, double width, {Locale locale = const Locale('en')}) async {
  tester.view
    ..physicalSize = Size(width, 800.0)
    ..devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp.router(
      theme: AppTheme.lightTheme,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: _router(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('phones keep the bottom navigation bar', (tester) async {
    await _pump(tester, 412.0);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
  });

  testWidgets('tablets put the navigation on the side and switch tabs', (tester) async {
    await _pump(tester, 1024.0);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('home body'), findsOneWidget);

    await tester.tap(find.text('Plan'));
    await tester.pumpAndSettle();
    expect(find.text('plan body'), findsOneWidget);
    // The app bar title follows the tab ('Plan' is also the rail label).
    expect(find.descendant(of: find.byType(AppBar), matching: find.text('Plan')), findsOneWidget);
  });

  testWidgets('the rail add button opens a new transaction', (tester) async {
    await _pump(tester, 1024.0);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('new transaction'), findsOneWidget);
  });

  testWidgets('the rail fits the Filipino labels', (tester) async {
    await _pump(tester, 700.0, locale: const Locale('fil'));
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('rotating keeps the selected tab', (tester) async {
    await _pump(tester, 1024.0);
    await tester.tap(find.text('Accounts'));
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(412.0, 800.0);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('accounts body'), findsOneWidget);
  });
}
