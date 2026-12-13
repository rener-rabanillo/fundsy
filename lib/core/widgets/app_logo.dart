import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// The Fundsy wallet logo (`assets/images/fundsy_logo.svg`), [height] tall.
/// Its colors are part of the artwork, so it looks the same in both themes.
/// Decorative: put the app name next to it (or in a parent [Semantics]).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, required this.height});

  static const String asset = 'assets/images/fundsy_logo.svg';

  final double height;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(child: SvgPicture.asset(asset, height: height));
  }
}
