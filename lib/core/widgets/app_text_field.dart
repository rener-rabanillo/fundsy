import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/l10n/l10n.dart';

/// Unfocuses the field (closing the keyboard) when the user taps anywhere
/// outside it. Pass it to every text field's `onTapOutside`.
void unfocusOnTapOutside(PointerDownEvent event) => FocusManager.instance.primaryFocus?.unfocus();

/// The empty slot a field keeps at its start for the leading icon that
/// [LeadingIconField] draws over it.
const Widget leadingIconSlot = SizedBox(width: 48.0);

/// Draws a field's leading [icon] at its top-left corner (beside the first
/// line), instead of centered like `InputDecoration.prefixIcon`, so it stays
/// put when the field grows to several lines or shows an error. The field's
/// decoration must reserve the space with `prefixIcon: leadingIconSlot`.
/// One-line fields look the same either way.
class LeadingIconField extends StatelessWidget {
  const LeadingIconField({super.key, required this.icon, required this.child});

  final IconData? icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    if (icon == null) return child;
    return Stack(
      children: [
        child,
        // 12 centers the 24px icon in the 48px slot; 16 is the fields' top
        // content padding, where the first line starts.
        PositionedDirectional(
          start: 12.0,
          top: 16.0,
          child: IgnorePointer(child: Icon(icon, size: 24.0, color: context.muted)),
        ),
      ],
    );
  }
}

/// A labelled text field with a leading icon. With [isPassword], the input is
/// obscured and a trailing eye icon toggles its visibility.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.leadingIcon,
    this.hint,
    this.isPassword = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.autofocus = false,
    this.readOnly = false,
    this.validator,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final IconData leadingIcon;
  final String? hint;
  final bool isPassword;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final bool autofocus;

  /// Shown muted and can't be edited (e.g. the account email).
  final bool readOnly;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscured = widget.isPassword;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16.0);
    OutlineInputBorder border(Color color, [double width = 1.0]) => OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: color, width: width),
    );
    // No border; only a focused field shows an outline.
    final none = OutlineInputBorder(borderRadius: radius, borderSide: BorderSide.none);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: context.textStyles.bodyMedium!.copyWith(fontWeight: FontWeight.w500, color: context.colors.onSurface),
        ),
        const SizedBox(height: 8.0),
        LeadingIconField(
          icon: widget.leadingIcon,
          child: TextFormField(
            controller: widget.controller,
            onTapOutside: unfocusOnTapOutside,
            obscureText: _obscured,
            enableSuggestions: !widget.isPassword,
            autocorrect: !widget.isPassword,
            keyboardType: widget.isPassword ? TextInputType.visiblePassword : widget.keyboardType,
            textInputAction: widget.textInputAction,
            textCapitalization: widget.textCapitalization,
            autofillHints: widget.autofillHints,
            autofocus: widget.autofocus,
            readOnly: widget.readOnly,
            validator: widget.validator,
            onChanged: widget.onChanged,
            onFieldSubmitted: widget.onSubmitted,
            style: context.textStyles.bodyLarge!.copyWith(
              color: widget.readOnly ? context.muted : context.colors.onSurface,
            ),
            cursorColor: context.accent,
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: context.textStyles.bodyLarge!.copyWith(color: context.muted),
              errorStyle: context.textStyles.bodySmall!.copyWith(color: context.colors.error),
              errorMaxLines: 3,
              filled: true,
              fillColor: context.fieldFill,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              prefixIcon: leadingIconSlot,
              suffixIcon: widget.isPassword
                  ? IconButton(
                      tooltip: _obscured ? context.l10n.showPassword : context.l10n.hidePassword,
                      onPressed: () => setState(() => _obscured = !_obscured),
                      icon: Icon(
                        _obscured ? Symbols.visibility_rounded : Symbols.visibility_off_rounded,
                        color: context.muted,
                      ),
                    )
                  : null,
              border: none,
              enabledBorder: none,
              disabledBorder: none,
              focusedBorder: border(context.accent, 1.5),
              errorBorder: none,
              focusedErrorBorder: border(context.colors.error, 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
