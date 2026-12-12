import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_style.dart';

/// Full-width primary action. Shows a spinner and ignores taps while
/// [isLoading].
class AppButton extends StatelessWidget {
  const AppButton({super.key, required this.label, required this.onPressed, this.isLoading = false});

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52.0,
      child: FilledButton(
        onPressed: isLoading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: context.primaryButton,
          foregroundColor: context.onPrimaryButton,
          // While loading the button keeps its colors behind the spinner.
          disabledBackgroundColor: isLoading ? context.primaryButton : context.disabledButton,
          disabledForegroundColor: isLoading ? context.onPrimaryButton : context.onDisabledButton,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.0)),
          textStyle: context.textStyles.bodyLarge!.copyWith(fontWeight: FontWeight.w500),
        ),
        child: isLoading
            ? SizedBox.square(
                dimension: 22.0,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: context.onPrimaryButton),
              )
            : Text(label),
      ),
    );
  }
}
