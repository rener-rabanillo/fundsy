import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/app/themes/app_colors.dart';

/// A category's `assets/icons/<icon>.svg`, painted on a rounded square of
/// [color] (40px with a 10px radius by default, the card icon size). The glyph turns dark when [color] is light, so it stays readable.
class CategoryIcon extends StatelessWidget {
  const CategoryIcon({super.key, required this.icon, required this.color, this.size = 40.0});

  final String icon;
  final Color color;
  final double size;

  static String assetPath(String icon) => 'assets/icons/$icon.svg';

  /// The glyph color that reads well on [background].
  static Color foregroundOn(Color background) =>
      ThemeData.estimateBrightnessForColor(background) == Brightness.light ? AppColors.onSurface : AppColors.surface;

  @override
  Widget build(BuildContext context) {
    Widget fallback(BuildContext context) => ColoredBox(
      color: color,
      child: Icon(Symbols.category_rounded, size: size * 0.5, color: foregroundOn(color)),
    );

    return ClipRRect(
      // 10px at the standard 40px card icon size, scaled for other sizes.
      borderRadius: BorderRadius.circular(size / 4),
      child: SizedBox.square(
        dimension: size,
        child: SvgPicture.asset(
          assetPath(icon),
          width: size,
          height: size,
          fit: BoxFit.cover,
          colorMapper: _CategoryIconColors(color),
          placeholderBuilder: (context) => ColoredBox(color: color),
          errorBuilder: (context, error, stackTrace) => fallback(context),
        ),
      ),
    );
  }
}

/// Every icon is a black 48×48 `rect` background under a light glyph. This
/// swaps the background for the category color and, on light backgrounds,
/// the glyph for a dark one.
@immutable
class _CategoryIconColors extends ColorMapper {
  const _CategoryIconColors(this.background);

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
  bool operator ==(Object other) => other is _CategoryIconColors && other.background == background;

  @override
  int get hashCode => background.hashCode;
}
