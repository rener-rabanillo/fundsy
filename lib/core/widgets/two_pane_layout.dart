import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';

/// Splits a page into two columns once it has room (840 or wider,
/// [Breakpoints.twoPane]): [start] on the left (the summary: a card, a
/// chart, a detail's header and actions) and [end] on the right (the list),
/// side by side under one width cap ([ContentWidth.wide]) with a thin line
/// between them. Each column scrolls on its own and keeps its own page
/// padding. Narrower spaces get [single], capped at [singleMaxWidth].
///
/// The builders run only for the layout shown, so each one can build its own
/// scroll views.
class TwoPaneLayout extends StatelessWidget {
  const TwoPaneLayout({
    super.key,
    required this.single,
    required this.start,
    required this.end,
    this.startFlex = 2,
    this.endFlex = 3,
    this.singleMaxWidth = ContentWidth.page,
  });

  final WidgetBuilder single;
  final WidgetBuilder start;
  final WidgetBuilder end;

  /// The columns' share of the width (2 : 3 by default, the list wider).
  final int startFlex;
  final int endFlex;

  final double singleMaxWidth;

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayoutBuilder(
      breakpoint: Breakpoints.twoPane,
      phone: (context) => ResponsiveCenter(maxWidth: singleMaxWidth, child: single(context)),
      tablet: (context) => ResponsiveCenter(
        maxWidth: ContentWidth.wide,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: startFlex, child: start(context)),
            VerticalDivider(width: 1.0, thickness: 1.0, color: context.outline),
            Expanded(flex: endFlex, child: end(context)),
          ],
        ),
      ),
    );
  }
}

/// A page of slivers laid out with [TwoPaneLayout]: one scroll view with
/// [start] then [end] when narrow, or [start] in the left column and [end]
/// in the right one, each scrolling on its own. Every scroll view ends with
/// the page padding and gets pull-to-refresh when [onRefresh] is set. With
/// no [end] slivers the page stays in one column.
class TwoPaneScrollView extends StatelessWidget {
  const TwoPaneScrollView({
    super.key,
    required this.start,
    required this.end,
    this.onRefresh,
    this.startFlex = 2,
    this.endFlex = 3,
  });

  final List<Widget> start;
  final List<Widget> end;
  final RefreshCallback? onRefresh;
  final int startFlex;
  final int endFlex;

  Widget _scroll(BuildContext context, List<Widget> slivers) {
    final view = CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [...slivers, const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.page))],
    );
    final refresh = onRefresh;
    return refresh == null ? view : RefreshIndicator(color: context.accent, onRefresh: refresh, child: view);
  }

  @override
  Widget build(BuildContext context) {
    if (end.isEmpty) return ResponsiveCenter(child: _scroll(context, start));
    return TwoPaneLayout(
      startFlex: startFlex,
      endFlex: endFlex,
      single: (context) => _scroll(context, [...start, ...end]),
      start: (context) => _scroll(context, start),
      end: (context) => _scroll(context, end),
    );
  }
}
