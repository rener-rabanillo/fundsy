import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/app/themes/app_colors.dart';
import 'package:fundsy/core/domain/app_icons.dart';

/// A record's icon on a rounded square (40px with a 10px radius by default,
/// the card icon size), for categories, accounts and goals alike:
/// - a drawn icon (`AppIcons`) shows as it is: it has its own colors;
/// - a brand logo shows its PNG tile;
/// - a legacy `ic_*` icon paints its white symbol on [color] (dark on light
///   colors, so it stays readable).
class CategoryIcon extends StatelessWidget {
  const CategoryIcon({super.key, required this.icon, required this.color, this.size = 40.0});

  final String icon;
  final Color color;
  final double size;

  static String assetPath(String icon) => AppIcons.assetPath(icon);

  /// The glyph color that reads well on [background].
  static Color foregroundOn(Color background) =>
      ThemeData.estimateBrightnessForColor(background) == Brightness.light ? AppColors.onSurface : AppColors.surface;

  @override
  Widget build(BuildContext context) {
    Widget fallback(BuildContext context) => ColoredBox(
      color: color,
      child: Icon(Symbols.category_rounded, size: size * 0.5, color: foregroundOn(color)),
    );

    final entry = AppIcons.of(icon);
    final Widget picture = switch (entry) {
      AppIcon(isBrand: true) => Image.asset(
        entry.assetPath,
        width: size,
        height: size,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
        errorBuilder: (context, error, stackTrace) => fallback(context),
      ),
      AppIcon() => SvgPicture.asset(
        entry.assetPath,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholderBuilder: (context) => ColoredBox(color: entry.color),
        errorBuilder: (context, error, stackTrace) => fallback(context),
      ),
      null => SvgPicture.asset(
        assetPath(icon),
        width: size,
        height: size,
        fit: BoxFit.cover,
        colorMapper: _LegacyIconColors(color),
        placeholderBuilder: (context) => ColoredBox(color: color),
        errorBuilder: (context, error, stackTrace) => fallback(context),
      ),
    };

    return ClipRRect(
      // 10px at the standard 40px card icon size, scaled for other sizes.
      borderRadius: BorderRadius.circular(size / 4),
      child: SizedBox.square(dimension: size, child: picture),
    );
  }
}

/// Every legacy icon is a black 48×48 `rect` background under a light glyph.
/// This swaps the background for the record's color and, on light
/// backgrounds, the glyph for a dark one.
@immutable
class _LegacyIconColors extends ColorMapper {
  const _LegacyIconColors(this.background);

  final Color background;

  @override
  Color substitute(String? id, String elementName, String attributeName, Color color) {
    if (elementName == 'rect' && color.toARGB32() == 0xFF000000) return background;
    if (elementName != 'rect' && color.computeLuminance() > 0.5) return CategoryIcon.foregroundOn(background);
    return color;
  }

  // flutter_svg caches parsed pictures by mapper, so equal colors must compare
  // equal to hit the cache.
  @override
  bool operator ==(Object other) => other is _LegacyIconColors && other.background == background;

  @override
  int get hashCode => background.hashCode;
}
