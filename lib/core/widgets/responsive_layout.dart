import 'package:material_ui/material_ui.dart';

/// The layouts Fundsy switches between: [phone] under 600 logical pixels
/// wide, [tablet] from 600 up (Material's and Android's `sw600dp` tablet
/// size).
enum ScreenSize {
  phone,
  tablet;

  bool get isTablet => this == ScreenSize.tablet;
}

/// Widths that decide the layout (logical pixels).
abstract final class Breakpoints {
  /// This wide or wider is a tablet: the shell puts the navigation on the
  /// side and screens may use more columns.
  static const double tablet = 600.0;

  /// From this wide, content is split into two columns (`TwoPaneLayout`):
  /// Material's "expanded" width, where a single column gets too wide and two
  /// columns still have room. A tablet held upright stays in one column.
  static const double twoPane = 840.0;

  /// The size class for an available [width]: a tablet from [breakpoint] up.
  static ScreenSize sizeFor(double width, {double breakpoint = tablet}) =>
      width >= breakpoint ? ScreenSize.tablet : ScreenSize.phone;
}

/// The widest the content of a screen gets on a tablet, so lists and forms
/// don't stretch across the whole screen. Use with [ResponsiveCenter].
abstract final class ContentWidth {
  /// The tab bodies (Home, Accounts, Plan, Transactions).
  static const double tab = 840.0;

  /// Full-screen routes: details, forms, settings, chat, search…
  static const double page = 720.0;

  /// The signed-out screens (onboarding, sign up, log in, codes).
  static const double auth = 480.0;

  /// Two-column layouts (`TwoPaneLayout`), both columns together.
  static const double wide = 1200.0;
}

/// The screen size from the whole screen's width (for code that isn't laid
/// out in the space it decides about, e.g. choosing a dialog's layout).
extension ResponsiveContext on BuildContext {
  ScreenSize get screenSize => Breakpoints.sizeFor(MediaQuery.sizeOf(this).width);

  bool get isTablet => screenSize.isTablet;
}

/// Builds a different layout for phones and tablets, chosen from the width
/// it is given (the whole screen for the app shell, the space left beside
/// the navigation rail for a tab body).
///
/// ```dart
/// ResponsiveLayoutBuilder(
///   phone: (context) => const PhoneLayout(),
///   tablet: (context) => const TabletLayout(),
/// )
/// ```
///
/// Use `ResponsiveLayoutBuilder.sized(builder: …)` when both layouts share most of their
/// tree and only a value changes (e.g. a grid's column count).
class ResponsiveLayoutBuilder extends StatelessWidget {
  /// One builder per size. Without [tablet], tablets get the [phone] layout.
  const ResponsiveLayoutBuilder({
    super.key,
    required WidgetBuilder this.phone,
    this.tablet,
    this.breakpoint = Breakpoints.tablet,
  }) : builder = null;

  /// One builder that receives the [ScreenSize].
  const ResponsiveLayoutBuilder.sized({
    super.key,
    required Widget Function(BuildContext, ScreenSize) this.builder,
    this.breakpoint = Breakpoints.tablet,
  }) : phone = null,
       tablet = null;

  final WidgetBuilder? phone;
  final WidgetBuilder? tablet;
  final Widget Function(BuildContext, ScreenSize)? builder;

  /// The width from which [tablet] is built: [Breakpoints.tablet] (600) by
  /// default, [Breakpoints.twoPane] for two-column layouts.
  final double breakpoint;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Breakpoints.sizeFor(
          constraints.hasBoundedWidth ? constraints.maxWidth : MediaQuery.sizeOf(context).width,
          breakpoint: breakpoint,
        );
        if (builder case final builder?) return builder(context, size);
        return switch ((size, tablet)) {
          (ScreenSize.tablet, final tablet?) => tablet(context),
          _ => phone!(context),
        };
      },
    );
  }
}

/// Keeps [child] at most [maxWidth] wide, centered, by padding it on both
/// sides. Narrower spaces (every phone) get [child] unchanged, so phone
/// layouts never move. Wrap a Scaffold's `body` (and its bottom button bar)
/// with it rather than the whole Scaffold, so the app bar stays full width.
class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({super.key, required this.child, this.maxWidth = ContentWidth.page});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!constraints.hasBoundedWidth || constraints.maxWidth <= maxWidth) return child;
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: (constraints.maxWidth - maxWidth) / 2),
          child: child,
        );
      },
    );
  }
}
