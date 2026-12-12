import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_card.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/l10n/l10n.dart';

/// Fundsy's layout and type rules (decided by the user on 2026-12-10). Every
/// screen takes its spacing and text roles from here, so they stay
/// consistent. See `.claude/rules/presentation.md` → Design rules.
abstract final class AppSpacing {
  /// Padding around every page body.
  static const double page = 24.0;

  /// Between sections of a page (e.g. Add account, On-budget, Excluded).
  static const double section = 24.0;

  /// Between a section title and its list.
  static const double sectionTitleGap = 16.0;

  /// Between items of a list.
  static const double listItem = 8.0;

  /// Inside every card.
  static const double card = 16.0;

  /// Between a card's icon and its title.
  static const double cardIconGap = 8.0;

  /// Size and corner radius of icons in cards.
  static const double cardIcon = 40.0;
  static const double cardIconRadius = 10.0;

  /// Bottom padding of tab bodies, so the docked FAB never covers the last item.
  static const double fabClearance = 96.0;

  static const EdgeInsets pagePadding = EdgeInsets.all(page);

  /// A tab body's list: page padding, plus room for the FAB at the bottom.
  static const EdgeInsets tabListPadding = EdgeInsets.fromLTRB(page, page, page, fabClearance);
}

/// Text roles (updated by the user on 2026-12-11). 12px regular is the
/// default size for text that has no other role. App bar titles (20px
/// medium) and navigation bar labels (12px light) come from the theme.
extension AppText on BuildContext {
  /// Default text: 12px regular.
  TextStyle get bodyText => textStyles.bodySmall!.copyWith(fontWeight: FontWeight.w400, color: colors.onSurface);

  /// Titles and important details in cards and radio cards (names,
  /// descriptions, amounts): 14px bold.
  TextStyle get cardTitleStyle => textStyles.bodyMedium!.copyWith(fontWeight: FontWeight.w700, color: colors.onSurface);

  /// Labels and subheadings in cards, radio cards and forms: 12px light,
  /// muted.
  TextStyle get cardLabelStyle => textStyles.bodySmall!.copyWith(fontWeight: FontWeight.w300, color: muted);

  /// Headings (detail screen names, empty-state titles, totals): 16px bold.
  TextStyle get headingStyle => textStyles.bodyLarge!.copyWith(fontWeight: FontWeight.w700, color: colors.onSurface);

  /// Section titles: 16px bold, written in capitals by [SectionTitle].
  TextStyle get sectionTitleStyle => headingStyle;

  /// Text buttons (Add account, Filter, Sort, Try again…): 16px medium.
  TextStyle get textButtonStyle => textStyles.bodyLarge!.copyWith(fontWeight: FontWeight.w500, color: colors.onSurface);
}

/// A section title: all caps, 16px bold, with an optional trailing widget
/// (e.g. a sort button) at the end of the row.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      title.toUpperCase(),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.sectionTitleStyle,
    );
    if (trailing == null) return text;
    return Row(
      children: [
        Expanded(child: text),
        trailing!,
      ],
    );
  }
}

/// A section: its title, a 16px gap, then [children] 8px apart. Sections are
/// placed 24px apart with [AppSpacing.section].
class AppSection extends StatelessWidget {
  const AppSection({super.key, required this.title, required this.children, this.trailing});

  final String title;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(title, trailing: trailing),
        const SizedBox(height: AppSpacing.sectionTitleGap),
        ...spaced(children, AppSpacing.listItem),
      ],
    );
  }
}

/// [children] with a [gap] between each pair (for columns and lists).
List<Widget> spaced(List<Widget> children, double gap) => [
  for (final (index, child) in children.indexed) ...[if (index > 0) SizedBox(height: gap), child],
];

/// A text button with a 20px icon and a 16px medium label (Add account,
/// Filter, Sort…). With [highlighted] it turns the accent color and fills
/// its icon (e.g. a filter is active).
class AppTextButton extends StatelessWidget {
  const AppTextButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final color = highlighted ? context.accentForeground : context.colors.onSurface;
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20.0, fill: highlighted ? 1.0 : 0.0),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      style: TextButton.styleFrom(
        foregroundColor: color,
        iconColor: color,
        iconSize: 20.0,
        textStyle: context.textButtonStyle,
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      ),
    );
  }
}

/// The look of an [AppTextButton], for the child of another tappable widget
/// (e.g. a `PopupMenuButton`).
class AppTextButtonLabel extends StatelessWidget {
  const AppTextButtonLabel({super.key, required this.icon, required this.label, this.highlighted = false});

  final IconData icon;
  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final color = highlighted ? context.accentForeground : context.colors.onSurface;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20.0, color: color, fill: highlighted ? 1.0 : 0.0),
          const SizedBox(width: 8.0),
          Text(label, style: context.textButtonStyle.copyWith(color: color)),
        ],
      ),
    );
  }
}

/// A one-line card title (14px bold) that ends with an ellipsis.
class CardTitle extends StatelessWidget {
  const CardTitle(this.text, {super.key, this.color, this.textAlign});

  final String text;
  final Color? color;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: textAlign,
      style: context.cardTitleStyle.copyWith(color: color),
    );
  }
}

/// A card label or subheading (12px light, muted) that ends with an
/// ellipsis.
class CardLabel extends StatelessWidget {
  const CardLabel(this.text, {super.key, this.color, this.textAlign, this.maxLines = 1});

  final String text;
  final Color? color;
  final TextAlign? textAlign;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      textAlign: textAlign,
      style: context.cardLabelStyle.copyWith(color: color),
    );
  }
}

/// The standard list card: [leading] icon (40px), then the title with its
/// label right under it (no gap), then an end-aligned [trailing] column.
/// [footer] goes under the row (e.g. a track bar).
class ListItemCard extends StatelessWidget {
  const ListItemCard({
    super.key,
    required this.title,
    this.leading,
    this.label,
    this.trailing,
    this.footer,
    this.onTap,
    this.dimmed = false,
    this.titleColor,
  });

  final Widget? leading;
  final String title;
  final String? label;
  final Color? titleColor;

  /// Shown at the end of the row, as given. Use [ListItemTrailing] for a
  /// label + amount pair.
  final Widget? trailing;
  final Widget? footer;
  final VoidCallback? onTap;

  /// Closed or achieved items are drawn at 60% opacity.
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: AppSpacing.cardIconGap)],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              CardTitle(title, color: titleColor),
              if (label != null) CardLabel(label!),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: AppSpacing.cardIconGap), trailing!],
      ],
    );

    return Opacity(
      opacity: dimmed ? 0.6 : 1.0,
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.card),
        child: footer == null
            ? row
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  row,
                  const SizedBox(height: AppSpacing.listItem),
                  footer!,
                ],
              ),
      ),
    );
  }
}

/// The end column of a [ListItemCard]: a top and a bottom widget, aligned to
/// the end. Neither is cut off with an ellipsis (amounts and dates must stay
/// whole), so keep them short.
class ListItemTrailing extends StatelessWidget {
  const ListItemTrailing({super.key, required this.top, this.bottom});

  final Widget top;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [top, ?bottom]);
  }
}

/// A big figure with its label above it, as on the detail screens and the
/// money bag: [label] (16px, muted), 4px, then [value].
class HeroFigure extends StatelessWidget {
  const HeroFigure({super.key, required this.label, required this.value, this.center = true});

  final String label;
  final Widget value;
  final bool center;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: center ? TextAlign.center : TextAlign.start,
          style: context.textStyles.bodyLarge!.copyWith(color: context.muted),
        ),
        const SizedBox(height: 4.0),
        value,
      ],
    );
  }
}

/// A detail screen's app bar title: the item's icon, then its name (16px
/// bold heading) with a 12px light subheading under it.
class DetailAppBarTitle extends StatelessWidget {
  const DetailAppBarTitle({super.key, required this.icon, required this.title, this.subtitle});

  final Widget icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        icon,
        const SizedBox(width: AppSpacing.cardIconGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.headingStyle),
              if (subtitle != null) CardLabel(subtitle!),
            ],
          ),
        ),
      ],
    );
  }
}

/// An icon on an accent-tinted 40px rounded square, for list items without
/// their own icon (transfers, starting balances, schedule rows).
class TintedIcon extends StatelessWidget {
  const TintedIcon({super.key, required this.icon, this.size = AppSpacing.cardIcon, this.color, this.fill = 0.0});

  final IconData icon;
  final double size;
  final Color? color;
  final double fill;

  @override
  Widget build(BuildContext context) {
    // Without a color: a light blue tint behind the brand-blue icon (the
    // darker blue in light mode, so the icon stays visible on the tint).
    final background = (color ?? context.accent).withValues(alpha: color == null ? 0.15 : 0.1);
    final foreground = color ?? context.accentForeground;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * AppSpacing.cardIconRadius / AppSpacing.cardIcon),
      ),
      child: Icon(icon, size: size * 0.55, color: foreground, fill: fill),
    );
  }
}

/// An empty or error state's message with a retry button, centered.
class RetryMessage extends StatelessWidget {
  const RetryMessage({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.pagePadding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Symbols.error_rounded, size: 40.0, color: context.muted),
          const SizedBox(height: 8.0),
          Text(message, textAlign: TextAlign.center, style: context.bodyText),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(foregroundColor: context.accentForeground, textStyle: context.textButtonStyle),
            child: Text(context.l10n.commonTryAgain),
          ),
        ],
      ),
    );
  }
}
