import 'dart:typed_data';

import 'dart:ui' as ui;

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/app/themes/app_colors.dart';
import 'package:fundsy/core/domain/app_icons.dart';
import 'package:fundsy/features/reminders/domain/services/reminder_planner.dart';

/// Draws a notification's large icon as PNG bytes, the same way the app
/// draws category, account and goal icons (`CategoryIcon`): drawn icons and
/// brand logos as they are, legacy glyphs on a rounded square of the record's
/// color (dark glyph on light colors).
abstract final class NotificationArtRenderer {
  static const int _size = 192;

  /// Null when the icon can't be drawn (missing asset, no renderer): the
  /// notification is then shown without a large icon.
  static Future<Uint8List?> render(NotificationArt art) async {
    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      const size = Size(_size * 1.0, _size * 1.0);
      final rect = Offset.zero & size;
      canvas.clipRRect(RRect.fromRectAndRadius(rect, const Radius.circular(_size / 4)));
      canvas.drawRect(rect, Paint()..color = art.color);

      final icon = art.icon;
      if (icon == null) {
        _drawGlyph(canvas, Symbols.swap_horiz_rounded, _foregroundOn(art.color), size);
      } else {
        await _drawIcon(canvas, icon, art.color, size);
      }

      final image = await recorder.endRecording().toImage(_size, _size);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return bytes?.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }

  /// A drawn icon as it is, a brand logo's PNG tile, or a legacy icon's
  /// glyph painted on [color].
  static Future<void> _drawIcon(Canvas canvas, String icon, Color color, Size size) async {
    final entry = AppIcons.of(icon);
    if (entry != null && entry.isBrand) {
      final data = await rootBundle.load(entry.assetPath);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      final image = frame.image;
      canvas.drawImageRect(
        image,
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
        Offset.zero & size,
        Paint()..filterQuality = FilterQuality.medium,
      );
      image.dispose();
      codec.dispose();
      return;
    }
    final picture = await vg.loadPicture(
      SvgAssetLoader(AppIcons.assetPath(icon), colorMapper: entry == null ? _ArtColors(color) : null),
      null,
    );
    canvas.save();
    canvas.scale(size.width / picture.size.width, size.height / picture.size.height);
    canvas.drawPicture(picture.picture);
    canvas.restore();
    picture.picture.dispose();
  }

  static void _drawGlyph(Canvas canvas, IconData icon, Color color, Size size) {
    final painter = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: size.width * 0.55,
          color: color,
        ),
      ),
    )..layout();
    painter.paint(canvas, Offset((size.width - painter.width) / 2, (size.height - painter.height) / 2));
    painter.dispose();
  }

  static Color _foregroundOn(Color background) =>
      ThemeData.estimateBrightnessForColor(background) == Brightness.light ? AppColors.onSurface : AppColors.surface;
}

/// Same substitution as the in-app legacy icon: the black background
/// `rect` becomes the record's color, and light glyphs turn dark on light
/// colors.
@immutable
class _ArtColors extends ColorMapper {
  const _ArtColors(this.background);

  final Color background;

  @override
  Color substitute(String? id, String elementName, String attributeName, Color color) {
    if (elementName == 'rect' && color.toARGB32() == 0xFF000000) return background;
    if (elementName != 'rect' && color.computeLuminance() > 0.5) {
      return NotificationArtRenderer._foregroundOn(background);
    }
    return color;
  }

  @override
  bool operator ==(Object other) => other is _ArtColors && other.background == background;

  @override
  int get hashCode => background.hashCode;
}
