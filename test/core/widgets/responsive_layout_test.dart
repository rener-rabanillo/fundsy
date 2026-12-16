import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpAt(WidgetTester tester, double width, Widget child) async {
    tester.view.physicalSize = Size(width, 900.0);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: child));
  }

  group('Breakpoints.sizeFor', () {
    test('is a phone under 600 and a tablet from 600 up', () {
      expect(Breakpoints.sizeFor(360.0), ScreenSize.phone);
      expect(Breakpoints.sizeFor(599.0), ScreenSize.phone);
      expect(Breakpoints.sizeFor(600.0), ScreenSize.tablet);
      expect(Breakpoints.sizeFor(1280.0), ScreenSize.tablet);
    });
  });

  group('ResponsiveLayoutBuilder', () {
    Widget layouts() => ResponsiveLayoutBuilder(phone: (_) => const Text('phone'), tablet: (_) => const Text('tablet'));

    testWidgets('builds the phone layout under 600 wide', (tester) async {
      await pumpAt(tester, 599.0, layouts());
      expect(find.text('phone'), findsOneWidget);
      expect(find.text('tablet'), findsNothing);
    });

    testWidgets('builds the tablet layout from 600 wide', (tester) async {
      await pumpAt(tester, 600.0, layouts());
      expect(find.text('tablet'), findsOneWidget);
    });

    testWidgets('falls back to the phone layout without a tablet builder', (tester) async {
      await pumpAt(tester, 800.0, ResponsiveLayoutBuilder(phone: (_) => const Text('phone')));
      expect(find.text('phone'), findsOneWidget);
    });

    testWidgets('decides from the width it is given, not the screen', (tester) async {
      await pumpAt(
        tester,
        1000.0,
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: 500.0, child: layouts()),
        ),
      );
      expect(find.text('phone'), findsOneWidget);
    });

    testWidgets('sized passes the screen size', (tester) async {
      await pumpAt(tester, 900.0, ResponsiveLayoutBuilder.sized(builder: (_, size) => Text(size.name)));
      expect(find.text('tablet'), findsOneWidget);
    });
  });

  group('ResponsiveCenter', () {
    const key = Key('content');

    testWidgets('leaves narrow screens untouched', (tester) async {
      await pumpAt(tester, 400.0, const ResponsiveCenter(child: SizedBox.expand(key: key)));
      expect(tester.getSize(find.byKey(key)).width, 400.0);
    });

    testWidgets('caps and centers the content on wide screens', (tester) async {
      await pumpAt(tester, 1000.0, const ResponsiveCenter(child: SizedBox.expand(key: key)));
      expect(tester.getSize(find.byKey(key)).width, ContentWidth.page);
      expect(tester.getTopLeft(find.byKey(key)).dx, (1000.0 - ContentWidth.page) / 2);
    });
  });
}
