import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/features/profile/presentation/widgets/account_actions.dart';
import 'package:fundsy/l10n/l10n.dart';

/// The app bar's menu: the Fundsy logo, then Account, Preferences, Security
/// and Privacy Policy, then Log out.
class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    void open(String routeName) {
      Navigator.of(context).pop();
      context.pushNamed(routeName);
    }

    return Drawer(
      backgroundColor: context.card,
      // Sharp corners.
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24.0, 24.0, 24.0, 16.0),
              child: Text(
                l10n.appName.toUpperCase(),
                semanticsLabel: l10n.appName,
                style: context.textStyles.headlineLarge!.copyWith(fontFamily: 'Fascinate', color: context.accent),
              ),
            ),
            const _DrawerDivider(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                children: [
                  _DrawerItem(
                    icon: Symbols.account_circle_rounded,
                    label: l10n.drawerAccount,
                    onTap: () => open('profile'),
                  ),
                  _DrawerItem(
                    icon: Symbols.tune_rounded,
                    label: l10n.drawerPreferences,
                    onTap: () => open('preferences'),
                  ),
                  _DrawerItem(
                    icon: Symbols.shield_lock_rounded,
                    label: l10n.drawerSecurity,
                    onTap: () => open('security'),
                  ),
                  _DrawerItem(
                    icon: Symbols.policy_rounded,
                    label: l10n.drawerPrivacyPolicy,
                    onTap: () => open('privacy-policy'),
                  ),
                ],
              ),
            ),
            const _DrawerDivider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: _DrawerItem(
                icon: Symbols.logout_rounded,
                label: l10n.logOut,
                // Asked over the open drawer: closing it first would dispose this
                // widget's context and ref before the dialog could use them. On
                // confirm the router leaves the app, which removes the drawer.
                onTap: () => confirmLogOut(context, ref),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerDivider extends StatelessWidget {
  const _DrawerDivider();

  @override
  Widget build(BuildContext context) =>
      Divider(height: 1.0, thickness: 1.0, indent: 24.0, endIndent: 24.0, color: context.outline);
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24.0),
      leading: Icon(icon, color: context.accentForeground),
      title: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.textButtonStyle.copyWith(color: context.colors.onSurface),
      ),
      onTap: onTap,
    );
  }
}
