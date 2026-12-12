import 'dart:typed_data';

import 'dart:ui' as ui;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/app/themes/app_colors.dart';
import 'package:fundsy/features/reminders/domain/services/reminder_planner.dart';

/// Draws a notification's large icon as PNG bytes, the same way the app
/// draws category and account icons: the `assets/icons/<icon>.svg` glyph on a
/// rounded square of the record's color (dark glyph on light colors).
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
        final picture = await vg.loadPicture(
          SvgAssetLoader('assets/icons/$icon.svg', colorMapper: _ArtColors(art.color)),
          null,
        );
        canvas.save();
        canvas.scale(size.width / picture.size.width, size.height / picture.size.height);
        canvas.drawPicture(picture.picture);
        canvas.restore();
        picture.picture.dispose();
      }

      final image = await recorder.endRecording().toImage(_size, _size);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return bytes?.buffer.asUint8List();
    } catch (_) {
      return null;
    }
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

/// Same substitution as the in-app category icon: the black background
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
