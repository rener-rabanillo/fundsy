import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_dialogs.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_icon.dart';
import 'package:fundsy/l10n/l10n.dart';

/// Icon and color pickers shared by the category and account forms. Both
/// pick from `assets/icons/` and paint the icon on the chosen color.

/// Opens the icon grid. Resolves to the chosen icon key, or null.
Future<String?> showIconPicker(BuildContext context, {required String? selected, required Color color}) {
  return showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    backgroundColor: context.card,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.0))),
    builder: (context) => _IconPickerSheet(selected: selected, color: color),
  );
}

/// Opens the color wheel. Resolves to the chosen (opaque) color, or null when
/// cancelled.
Future<Color?> showColorPickerDialog(BuildContext context, Color initial) async {
  var picked = initial;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => CategoryDialog(
      title: context.l10n.pickAColor,
      content: SingleChildScrollView(
        child: ColorPicker(
          pickerColor: initial,
          onColorChanged: (color) => picked = color,
          enableAlpha: false,
          labelTypes: const [],
          portraitOnly: true,
          pickerAreaHeightPercent: 0.8,
          pickerAreaBorderRadius: BorderRadius.circular(16.0),
        ),
      ),
      actions: [
        CategoryDialogAction(label: context.l10n.commonCancel, onPressed: () => Navigator.of(context).pop(false)),
        CategoryDialogAction(label: context.l10n.select, onPressed: () => Navigator.of(context).pop(true)),
      ],
    ),
  );
  return (confirmed ?? false) ? picked.withValues(alpha: 1.0) : null;
}

/// The square that shows the chosen icon in the chosen color, or an empty
/// slot before one is picked. Tapping it opens the icon picker.
class IconPickerButton extends StatelessWidget {
  const IconPickerButton({
    super.key,
    required this.icon,
    required this.color,
    required this.size,
    required this.hasError,
    required this.onPressed,
  });

  final String? icon;
  final Color color;
  final double size;
  final bool hasError;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.3);
    final icon = this.icon;

    return Tooltip(
      message: context.l10n.chooseIcon,
      child: Material(
        color: icon == null ? context.fieldFill : Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox.square(
            dimension: size,
            child: icon == null
                ? Icon(Symbols.add_rounded, color: hasError ? context.colors.error : context.muted)
                : CategoryIcon(icon: icon, color: color, size: size),
          ),
        ),
      ),
    );
  }
}

/// A field-styled row showing the chosen color and its hex code.
class ColorPickerField extends StatelessWidget {
  const ColorPickerField({super.key, required this.color, required this.onPressed, this.radius = 16.0});

  final Color color;
  final double radius;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);

    return Material(
      color: context.fieldFill,
      shape: RoundedRectangleBorder(borderRadius: borderRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: context.outline),
                ),
                child: const SizedBox.square(dimension: 24.0),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: Text(
                  '#${colorToHex(color, enableAlpha: false)}',
                  style: context.textStyles.bodyLarge!.copyWith(color: context.colors.onSurface),
                ),
              ),
              Icon(Symbols.palette_rounded, color: context.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// A grid of every `assets/icons/` icon in the current color. Pops with the
/// chosen icon key.
class _IconPickerSheet extends ConsumerWidget {
  const _IconPickerSheet({required this.selected, required this.color});

  final String? selected;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Text(
              context.l10n.chooseAnIcon,
              style: context.textStyles.titleMedium!.copyWith(color: context.colors.onSurface),
            ),
          ),
          Flexible(
            child: ref
                .watch(categoryIconsProvider)
                .when(
                  loading: () => Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Center(child: CircularProgressIndicator(color: context.accent)),
                  ),
                  error: (error, _) => Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Text(
                      context.l10n.iconsLoadFailed,
                      style: context.textStyles.bodyMedium!.copyWith(color: context.muted),
                    ),
                  ),
                  data: (icons) => GridView.builder(
                    shrinkWrap: true,
                    padding: const EdgeInsets.all(24.0),
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 72.0,
                      mainAxisSpacing: 16.0,
                      crossAxisSpacing: 16.0,
                    ),
                    itemCount: icons.length,
                    itemBuilder: (context, index) {
                      final icon = icons[index];
                      final isSelected = icon == selected;
                      return Semantics(
                        button: true,
                        selected: isSelected,
                        label: icon.replaceFirst('ic_', ''),
                        child: InkWell(
                          onTap: () => Navigator.of(context).pop(icon),
                          borderRadius: BorderRadius.circular(18.0),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18.0),
                              border: Border.all(
                                color: isSelected ? context.accentForeground : Colors.transparent,
                                width: 2.0,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: CategoryIcon(icon: icon, color: color, size: 48.0),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
          ),
        ],
      ),
    );
  }
}
