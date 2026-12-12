import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  /// The brand color (light blue, set by the user 2026-12-11; it replaced the
  /// navy #1C0F8A everywhere). Fills, indicators, borders and highlights, in
  /// both themes. Text and icons on it use [onPrimary]; text and icons drawn in
  /// the brand color on light surfaces use [primaryDark], since the light blue
  /// is too faint to read there.
  static const primary = Color(0xFF5DBFF8);

  /// The same hue, darker: pressed / focused primary fills.
  static const onHoverPrimary = Color(0xFF23A8F5);
  static const onFocusPrimary = Color(0xFF0B9EF4);

  /// Text and icons on [primary] fills: a deep blue of the same hue (6.5:1 on
  /// the light blue; white is only 2:1).
  static const onPrimary = Color(0xFF03334E);

  /// The brand color as text and icons on light surfaces: the same hue,
  /// darker (5.6:1 on the scaffold background). Dark mode uses [primary].
  static const primaryDark = Color(0xFF0769A1);

  /// A very light tint of [primary]: the navigation bar indicator in light
  /// mode and other soft brand backgrounds.
  static const primaryLight = Color(0xFFD8F0FD);

  static const surface = Color(0xFFFAF8FE);
  static const onSurface = Color(0xFF1A1A1A);
  static const onSurfaceVariant = Color(0xFF9A9A9A);
  static const onSurfaceVariant2 = Color(0xFFE9E9E9);
  static const scaffoldBackground = Color(0xFFF8F8F8);
  static const darkSurface = Color(0xFF1A1A1A);
  static const onDarkSurface = Color(0xFFE9E9E9);
  static const onDarkSurfaceVariant = Color(0xFFCACACA);
  static const onDarkSurfaceVariant2 = Color(0xFF3D3D3D);
  static const darkScaffoldBackground = Color(0xFF0C0C0C);

  /// The Net Worth card's radial gradient (from the user's card design,
  /// kept when the brand moved to light blue): light center, dark edge.
  static const netWorthGradientCenter = Color(0xFF857BD5);
  static const netWorthGradientEdge = Color(0xFF1C0F8A);

  /// Money in (credited amounts) and what's left or done on track bars.
  static const credit = Color(0xFF98BF4E);

  /// Money out (debited amounts) and overdrafts / overspending on track bars.
  static const debit = Color(0xFFE72121);
}
