import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/features/auth/presentation/validators/auth_validators.dart';
import 'package:fundsy/l10n/l10n.dart';

/// Live checklist of the password rules.
class PasswordChecklist extends StatelessWidget {
  const PasswordChecklist({super.key, required this.password});

  final String password;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final requirement in AuthFieldValidators(context.l10n).passwordRequirements)
          Padding(
            padding: const EdgeInsets.only(bottom: 6.0),
            child: Row(
              children: [
                Icon(
                  requirement.isMetBy(password) ? Symbols.check_circle_rounded : Symbols.radio_button_unchecked_rounded,
                  size: 18.0,
                  fill: requirement.isMetBy(password) ? 1.0 : 0.0,
                  color: requirement.isMetBy(password) ? context.accentForeground : context.muted,
                ),
                const SizedBox(width: 8.0),
                Text(
                  requirement.label,
                  style: context.textStyles.bodySmall!.copyWith(
                    color: requirement.isMetBy(password) ? context.colors.onSurface : context.muted,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
