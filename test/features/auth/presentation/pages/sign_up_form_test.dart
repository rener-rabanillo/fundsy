import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/app/themes/app_themes.dart';
import 'package:fundsy/features/auth/presentation/pages/sign_up_form.dart';
import 'package:fundsy/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const _agreement = "By signing up to Fundsy, you agree to the app's Privacy Policy.";

Future<void> _pumpForm(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(412.0, 900.0)
    ..devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/signup',
    routes: [
      GoRoute(path: '/signup', builder: (context, state) => const SignUpForm()),
      GoRoute(
        path: '/privacy-policy',
        name: 'privacy-policy',
        builder: (context, state) => const Text('privacy policy screen'),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp.router(
        theme: AppTheme.lightTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Fills the name, email and password steps to reach confirm password.
Future<void> _goToLastStep(WidgetTester tester) async {
  for (final value in ['Ana', 'ana@example.com', 'Str0ng!Passw0rd']) {
    await tester.enterText(find.byType(EditableText), value);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('the privacy statement shows only on the confirm password step', (tester) async {
    await _pumpForm(tester);
    expect(find.text(_agreement, findRichText: true), findsNothing);

    await _goToLastStep(tester);
    expect(find.text('Confirm your password'), findsOneWidget);
    expect(find.text(_agreement, findRichText: true), findsOneWidget);
  });

  testWidgets('Privacy Policy opens the policy screen', (tester) async {
    await _pumpForm(tester);
    await _goToLastStep(tester);

    await tester.tapOnText(find.textRange.ofSubstring('Privacy Policy'));
    await tester.pumpAndSettle();
    expect(find.text('privacy policy screen'), findsOneWidget);
  });
}
