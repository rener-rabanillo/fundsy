import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/domain/app_icons.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_icon.dart';
import 'package:fundsy/l10n/l10n.dart';

/// The icon picker shared by the category, account and goal forms. It offers
/// the catalog's icons for one [AppIconGroup] (accounts also get the bank and
/// e-wallet logos). There's no color picker: a record takes its icon's color
/// (`AppIcons.colorOf`).

/// Opens the icon grid for [group]. Resolves to the chosen icon key, or null.
Future<String?> showIconPicker(BuildContext context, {required AppIconGroup group, required String? selected}) {
  return showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: context.card,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.0))),
    builder: (context) => _IconPickerSheet(group: group, selected: selected),
  );
}

/// The square that shows the chosen icon, or an empty slot before one is
/// picked. Tapping it opens the icon picker. [color] paints a legacy icon.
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

/// The catalog's icons for one group, in sections. Pops with the chosen key.
class _IconPickerSheet extends StatelessWidget {
  const _IconPickerSheet({required this.group, required this.selected});

  final AppIconGroup group;
  final String? selected;

  @override
  Widget build(BuildContext context) {
    final sections = <(String?, List<AppIcon>)>[
      switch (group) {
        AppIconGroup.category => (null, AppIcons.categories),
        AppIconGroup.goal => (null, AppIcons.goals),
        AppIconGroup.account || AppIconGroup.brand => (context.l10n.iconPickerCustomIcons, AppIcons.accounts),
      },
      if (group == AppIconGroup.account || group == AppIconGroup.brand)
        (context.l10n.iconPickerBanksAndWallets, AppIcons.brands),
    ];

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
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
              child: CustomScrollView(
                shrinkWrap: true,
                slivers: [
                  for (final (title, icons) in sections) ...[
                    if (title != null)
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(24.0, 24.0, 24.0, 0.0),
                        sliver: SliverToBoxAdapter(
                          child: Text(
                            title.toUpperCase(),
                            style: context.textStyles.bodyLarge!.copyWith(
                              color: context.colors.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(24.0, title == null ? 24.0 : 16.0, 24.0, 0.0),
                      sliver: SliverGrid.builder(
                        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 72.0,
                          mainAxisSpacing: 16.0,
                          crossAxisSpacing: 16.0,
                        ),
                        itemCount: icons.length,
                        itemBuilder: (context, index) => _IconChoice(icon: icons[index], selected: selected),
                      ),
                    ),
                  ],
                  const SliverToBoxAdapter(child: SizedBox(height: 24.0)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({required this.icon, required this.selected});

  final AppIcon icon;
  final String? selected;

  @override
  Widget build(BuildContext context) {
    final isSelected = icon.key == selected;
    final label = icon.name ?? icon.key.substring(icon.key.indexOf('_') + 1).replaceAll('_', ' ');

    final choice = InkWell(
      onTap: () => Navigator.of(context).pop(icon.key),
      borderRadius: BorderRadius.circular(18.0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18.0),
          border: Border.all(color: isSelected ? context.accentForeground : Colors.transparent, width: 2.0),
        ),
        child: Padding(
          padding: const EdgeInsets.all(4.0),
          child: CategoryIcon(icon: icon.key, color: icon.color, size: 48.0),
        ),
      ),
    );

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: icon.name == null ? choice : Tooltip(message: icon.name, child: choice),
    );
  }
}
