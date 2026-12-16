import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_button.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_logo.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/features/auth/presentation/widgets/auth_prompt.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';

/// `/`: the logo over the FUNDSY wordmark, a short title and tagline, then
/// Get started and the log-in link.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: ResponsiveCenter(
        maxWidth: ContentWidth.auth,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.page, AppSpacing.page, 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Fills the free space; the logo shrinks on short screens.
                const Expanded(child: _Hero()),
                const SizedBox(height: 32.0),
                Text(
                  l10n.onboardingTitle,
                  style: context.textStyles.headlineMedium!.copyWith(
                    fontWeight: FontWeight.w700,
                    color: context.colors.onSurface,
                  ),
                ),
                const SizedBox(height: 8.0),
                Text(
                  l10n.onboardingSubtitle,
                  style: context.textStyles.bodyLarge!.copyWith(fontWeight: FontWeight.w300, color: context.muted),
                ),
                const SizedBox(height: 32.0),
                AppButton(label: l10n.getStarted, onPressed: () => context.push('/signup')),
                const SizedBox(height: 8.0),
                AuthPrompt(
                  message: l10n.haveAccountPrompt,
                  actionLabel: l10n.logIn,
                  onPressed: () => context.push('/login'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The logo centered over the FUNDSY wordmark (Fascinate, brand color).
/// Read by screen readers as the app name.
class _Hero extends StatelessWidget {
  const _Hero();

  static const double _maxLogoHeight = 220.0;
  static const double _gap = 16.0;

  @override
  Widget build(BuildContext context) {
    final style = context.textStyles.headlineLarge!.copyWith(fontFamily: 'Fascinate', color: context.accent);
    final wordmarkHeight =
        (style.fontSize ?? 32.0) * (style.height ?? 1.25) * MediaQuery.textScalerOf(context).scale(1);
    return LayoutBuilder(
      builder: (context, constraints) {
        final logoHeight = math.max(0.0, math.min(_maxLogoHeight, constraints.maxHeight - wordmarkHeight - _gap - 8.0));
        return Center(
          child: Semantics(
            label: context.l10n.appName,
            excludeSemantics: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (logoHeight >= 48.0) ...[AppLogo(height: logoHeight), const SizedBox(height: _gap)],
                Text(context.l10n.appName.toUpperCase(), style: style, maxLines: 1),
              ],
            ),
          ),
        );
      },
    );
  }
}
