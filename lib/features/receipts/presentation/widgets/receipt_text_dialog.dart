import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/l10n/l10n.dart';

/// Shows the text read from the receipt photo, as the phone's text
/// recognition (ML Kit) returned it. Resolves to true when the user taps
/// Confirm, so the text is turned into transaction details; Cancel or a tap
/// outside goes back to the camera.
Future<bool> confirmReceiptText(BuildContext context, String text) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => ReceiptTextDialog(text: text),
  );
  return confirmed ?? false;
}

class ReceiptTextDialog extends StatelessWidget {
  const ReceiptTextDialog({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    ButtonStyle buttonStyle() => TextButton.styleFrom(
      foregroundColor: context.accentForeground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.0)),
      textStyle: context.textButtonStyle,
    );
    return AlertDialog(
      backgroundColor: context.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.0)),
      title: Text(
        l10n.receiptTextTitle,
        style: context.textStyles.titleMedium!.copyWith(color: context.colors.onSurface),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.receiptTextHint, style: context.cardLabelStyle.copyWith(overflow: TextOverflow.visible)),
            const SizedBox(height: 16.0),
            // The text as read, one printed row per line; long receipts scroll.
            Flexible(
              child: DecoratedBox(
                decoration: BoxDecoration(color: context.fieldFill, borderRadius: BorderRadius.circular(16.0)),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: SelectableText(text, style: context.bodyText.copyWith(color: context.colors.onSurface)),
                ),
              ),
            ),
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 16.0),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          style: buttonStyle(),
          child: Text(l10n.commonCancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: buttonStyle(),
          child: Text(l10n.receiptTextConfirm),
        ),
      ],
    );
  }
}
