import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';

/// "Already have an account? Log in" style prompt with a tappable action.
class AuthPrompt extends StatelessWidget {
  const AuthPrompt({super.key, required this.message, required this.actionLabel, required this.onPressed});

  final String message;
  final String actionLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(message, style: context.textStyles.bodyMedium!.copyWith(color: context.muted)),
        TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: context.accentForeground,
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            minimumSize: const Size(0, 40.0),
            textStyle: context.textButtonStyle,
          ),
          child: Text(actionLabel),
        ),
      ],
    );
  }
}
