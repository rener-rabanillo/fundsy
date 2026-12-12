import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_button.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/brand_lockup.dart';
import 'package:fundsy/features/auth/presentation/widgets/auth_prompt.dart';
import 'package:fundsy/l10n/l10n.dart';

/// `/`: the logo and FUNDSY wordmark, an illustration, a short title and
/// tagline, then Get started and the log-in link.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.page, AppSpacing.page, 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(alignment: AlignmentDirectional.centerStart, child: BrandLockup()),
              const SizedBox(height: AppSpacing.section),
              // Fills the free space, up to a comfortable height on tall screens.
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) => Center(
                    child: SizedBox(
                      width: double.infinity,
                      height: math.min(constraints.maxHeight, _HeroArt.maxHeight),
                      child: const _HeroArt(),
                    ),
                  ),
                ),
              ),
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
    );
  }
}

/// A soft light-blue panel with the wallet in the middle and the plan and
/// growth tiles floating around it. Decorative, so hidden from screen readers.
class _HeroArt extends StatelessWidget {
  const _HeroArt();

  static const double maxHeight = 360.0;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32.0),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [context.accent.withValues(alpha: 0.30), context.accent.withValues(alpha: 0.05)],
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: Container(
                width: 112.0,
                height: 112.0,
                decoration: BoxDecoration(color: context.accent, borderRadius: BorderRadius.circular(32.0)),
                child: Icon(Symbols.account_balance_wallet_rounded, size: 56.0, color: context.onAccent),
              ),
            ),
            const Align(
              alignment: Alignment(0.7, -0.65),
              child: _FloatingTile(icon: Symbols.pie_chart_rounded),
            ),
            const Align(
              alignment: Alignment(-0.7, 0.6),
              child: _FloatingTile(icon: Symbols.trending_up_rounded),
            ),
            const Align(
              alignment: Alignment(0.75, 0.7),
              child: _FloatingTile(icon: Symbols.savings_rounded, small: true),
            ),
            const Align(
              alignment: Alignment(-0.65, -0.6),
              child: _FloatingTile(icon: Symbols.shield_rounded, small: true),
            ),
          ],
        ),
      ),
    );
  }
}

/// A card-colored rounded tile with a brand-colored glyph and a soft shadow.
class _FloatingTile extends StatelessWidget {
  const _FloatingTile({required this.icon, this.small = false});

  final IconData icon;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final size = small ? 44.0 : 60.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(small ? 14.0 : 18.0),
        boxShadow: [
          BoxShadow(color: context.colors.shadow.withValues(alpha: 0.10), blurRadius: 16.0, offset: const Offset(0, 6)),
        ],
      ),
      child: Icon(icon, size: small ? 22.0 : 30.0, color: context.accentForeground, fill: 1.0),
    );
  }
}
