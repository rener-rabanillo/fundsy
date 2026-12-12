import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/app/themes/app_themes.dart';
import 'package:fundsy/features/reports/domain/entities/category_spending.dart';
import 'package:fundsy/features/reports/domain/entities/report_period.dart';
import 'package:fundsy/features/reports/presentation/widgets/grouped_bar_chart.dart';
import 'package:fundsy/features/reports/presentation/widgets/spending_donut.dart';
import 'package:fundsy/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:money2/money2.dart';

import '../../../../helpers/fixtures.dart';

Widget _host(Widget child) => MaterialApp(
  theme: AppTheme.lightTheme,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: Padding(padding: const EdgeInsets.all(24.0), child: child),
  ),
);

void main() {
  testWidgets('a grouped bar chart with many columns scrolls and selects on tap', (tester) async {
    // A 412dp-wide phone.
    tester.view
      ..physicalSize = const Size(412, 900)
      ..devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _host(
        GroupedBarChart(
          currency: currency,
          focusIndex: 11,
          series: const [(color: Colors.green, label: 'Income'), (color: Colors.red, label: 'Expense')],
          groups: [
            for (var month = 1; month <= 12; month++)
              BarGroupSpec(
                label: 'A very long category name $month',
                tooltipTitle: 'Month $month',
                values: [php(month * 100000), php(-500)],
              ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable).first);
    expect(scrollable.position.maxScrollExtent, greaterThan(0));
    expect(scrollable.position.pixels, scrollable.position.maxScrollExtent); // focused on the last column

    await tester.tap(find.byType(BarChart));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('₱0'), findsOneWidget);
  });

  testWidgets('an empty chart shows its message', (tester) async {
    await tester.pumpWidget(
      _host(
        GroupedBarChart(
          currency: currency,
          emptyMessage: 'Nothing here',
          series: const [(color: Colors.green, label: 'Income')],
          groups: [
            BarGroupSpec(label: 'Sun', tooltipTitle: 'Sunday', values: [php(0)]),
          ],
        ),
      ),
    );
    expect(find.text('Nothing here'), findsOneWidget);
  });

  testWidgets('the donut shows the total, then the tapped category', (tester) async {
    final ranking = MostSpentCategories(
      range: ReportRange.containing(ReportPeriod.month, DateTime(2026, 12, 11)),
      totalSpent: php(100000),
      categories: [
        CategorySpending(
          categoryId: foodId,
          name: 'Food',
          icon: 'ic_food',
          color: Colors.amber,
          spent: php(100000),
          share: Fixed.parse('1'),
        ),
      ],
    );
    int? selected;
    await tester.pumpWidget(
      _host(
        StatefulBuilder(
          builder: (context, setState) => SpendingDonut(
            ranking: ranking,
            size: 200,
            selected: selected,
            onSelected: (index) => setState(() => selected = index),
          ),
        ),
      ),
    );
    expect(find.text('Total spent'), findsOneWidget);

    // Tap the ring (the top of the donut), not the hole.
    final center = tester.getCenter(find.byType(PieChart));
    await tester.tapAt(center.translate(0, -85));
    await tester.pumpAndSettle();
    expect(selected, 0);
    expect(find.text('Food'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
  });
}
