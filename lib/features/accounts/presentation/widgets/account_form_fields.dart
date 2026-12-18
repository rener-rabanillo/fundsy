import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_card.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/app_text_field.dart';
import 'package:fundsy/l10n/l10n.dart';

/// Inputs used by the account form, styled like `AppTextField` (16px radius,
/// label above, card fill, outline border).

const double kFieldRadius = 16.0;

/// The bold label shown above a field.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        text,
        style: context.textStyles.bodyMedium!.copyWith(fontWeight: FontWeight.w500, color: context.colors.onSurface),
      ),
    );
  }
}

/// The decoration shared by dropdowns and date fields. With [icon] it only
/// reserves the icon's slot: wrap the field in a [LeadingIconField] with the
/// same icon, which draws it at the top-left.
///
/// Fields have no border; only a focused field shows an outline.
InputDecoration fieldDecoration(BuildContext context, {IconData? icon, String? hint, Widget? suffix}) {
  final radius = BorderRadius.circular(kFieldRadius);
  OutlineInputBorder border(Color color, [double width = 1.0]) => OutlineInputBorder(
    borderRadius: radius,
    borderSide: BorderSide(color: color, width: width),
  );
  final none = OutlineInputBorder(borderRadius: radius, borderSide: BorderSide.none);

  return InputDecoration(
    hintText: hint,
    hintStyle: context.textStyles.bodyLarge!.copyWith(color: context.muted),
    errorStyle: context.textStyles.bodySmall!.copyWith(color: context.colors.error),
    errorMaxLines: 3,
    filled: true,
    fillColor: context.fieldFill,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
    prefixIcon: icon == null ? null : leadingIconSlot,
    suffixIcon: suffix,
    border: none,
    enabledBorder: none,
    disabledBorder: none,
    focusedBorder: border(context.accent, 1.5),
    errorBorder: none,
    focusedErrorBorder: border(context.colors.error, 1.5),
  );
}

/// A labelled dropdown of [items], each shown with [labelOf].
class LabeledDropdown<T> extends StatelessWidget {
  const LabeledDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.labelOf,
    required this.onChanged,
    this.icon,
    this.hint,
    this.validator,
  });

  final String label;
  final T? value;
  final List<T> items;
  final String Function(T item) labelOf;
  final ValueChanged<T?>? onChanged;
  final IconData? icon;
  final String? hint;
  final FormFieldValidator<T>? validator;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label),
        LeadingIconField(
          // The key resets the field when the selected value is replaced from
          // outside (e.g. a dependent dropdown's range changes).
          key: ValueKey(value),
          icon: icon,
          child: DropdownButtonFormField<T>(
            initialValue: value,
            isExpanded: true,
            items: [
              for (final item in items)
                DropdownMenuItem(
                  value: item,
                  child: Text(labelOf(item), overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: onChanged,
            validator: validator,
            dropdownColor: context.card,
            borderRadius: BorderRadius.circular(kFieldRadius),
            icon: Icon(Symbols.expand_more_rounded, color: context.muted),
            style: context.textStyles.bodyLarge!.copyWith(color: context.colors.onSurface),
            decoration: fieldDecoration(context, icon: icon, hint: hint),
          ),
        ),
      ],
    );
  }
}

/// A labelled field that opens a date picker. With [onCleared] the date is
/// optional and can be removed.
class DateField extends FormField<DateTime> {
  DateField({
    super.key,
    required String label,
    required DateTime? value,
    required ValueChanged<DateTime> onChanged,
    VoidCallback? onCleared,
    String? hint,
    DateTime? firstDate,
    DateTime? lastDate,
    super.validator,
    bool enabled = true,
  }) : super(
         initialValue: value,
         builder: (state) {
           final context = state.context;
           final current = value;

           Future<void> pick() async {
             final picked = await showDatePicker(
               context: context,
               initialDate: current ?? DateTime.now(),
               firstDate: firstDate ?? DateTime(1970),
               lastDate: lastDate ?? DateTime(2100),
               builder: (context, child) => context.pickerTheme(child),
             );
             if (picked != null) {
               state.didChange(picked);
               onChanged(picked);
             }
           }

           return Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               FieldLabel(label),
               LeadingIconField(
                 icon: Symbols.calendar_today_rounded,
                 child: InkWell(
                   onTap: enabled ? pick : null,
                   borderRadius: BorderRadius.circular(kFieldRadius),
                   child: InputDecorator(
                     isEmpty: current == null,
                     decoration: fieldDecoration(
                       context,
                       icon: Symbols.calendar_today_rounded,
                       hint: hint ?? context.l10n.pickADate,
                       suffix: current != null && onCleared != null && enabled
                           ? IconButton(
                               tooltip: context.l10n.clearDate,
                               onPressed: () {
                                 state.didChange(null);
                                 onCleared();
                               },
                               icon: Icon(Symbols.close_rounded, color: context.muted),
                             )
                           : null,
                     ).copyWith(errorText: state.errorText),
                     child: Text(
                       current == null ? '' : DateFormat.yMMMd().format(current),
                       style: context.textStyles.bodyLarge!.copyWith(color: context.colors.onSurface),
                     ),
                   ),
                 ),
               ),
             ],
           );
         },
       );
}

/// A selectable card with a heading and a description; the selected one is
/// highlighted (no radio, no border). It follows the card rules: 24px radius,
/// 16px padding, 14px bold title, 12px light description. The icon sits at
/// the top-left, beside the title, when the description wraps.
class RadioCard extends StatelessWidget {
  const RadioCard({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.description,
    this.icon,
  });

  final String title;
  final String? description;
  final IconData? icon;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(AppCard.radius);

    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      button: true,
      child: Material(
        color: selected ? context.selectedFieldFill : context.fieldFill,
        shape: RoundedRectangleBorder(borderRadius: borderRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.card),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (icon != null) ...[
                  TintedIcon(
                    icon: icon!,
                    color: selected ? context.accentForeground : context.muted,
                    fill: selected ? 1.0 : 0.0,
                  ),
                  const SizedBox(width: AppSpacing.cardIconGap),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CardTitle(title),
                      // Descriptions explain the choice, so they wrap instead
                      // of being cut off.
                      if (description != null) CardLabel(description!, maxLines: 3),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A square radio card for short choices laid out in a row (e.g. the
/// theme): an icon above a one-line title, highlighted when selected.
class SquareRadioCard extends StatelessWidget {
  const SquareRadioCard({
    super.key,
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.tooltip,
  });

  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;

  /// A longer explanation, shown on long press.
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    Widget card = Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      button: true,
      child: Material(
        color: selected ? context.selectedFieldFill : context.fieldFill,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppCard.radius)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: AspectRatio(
            aspectRatio: 1.0,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.card),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TintedIcon(
                    icon: icon,
                    color: selected ? context.accentForeground : context.muted,
                    fill: selected ? 1.0 : 0.0,
                  ),
                  const SizedBox(height: 8.0),
                  CardTitle(title, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (tooltip != null) card = Tooltip(message: tooltip!, child: card);
    return card;
  }
}

/// A card-styled row with a label, an optional description and a switch.
class SwitchField extends StatelessWidget {
  const SwitchField({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.description,
    this.descriptionMaxLines = 3,
  });

  final String title;
  final String? description;
  final int descriptionMaxLines;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.fieldFill,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kFieldRadius)),
      clipBehavior: Clip.antiAlias,
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
        activeThumbColor: context.onAccent,
        activeTrackColor: context.accent,
        title: CardTitle(title),
        subtitle: description == null ? null : CardLabel(description!, maxLines: descriptionMaxLines),
      ),
    );
  }
}
