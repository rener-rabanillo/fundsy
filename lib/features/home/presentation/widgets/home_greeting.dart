import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/brand_lockup.dart';
import 'package:fundsy/features/profile/presentation/providers/profile_providers.dart';
import 'package:fundsy/l10n/l10n.dart';

/// Picked once per app launch, so the greeting stays the same while the app
/// is open and changes the next time it's opened.
final greetingSeedProvider = Provider<int>((ref) => Random().nextInt(1 << 31));

/// The time of day at [hour] (0–23): morning 5–11, afternoon 12–17, evening
/// 18–21, night 22–4.
enum DayPart {
  morning,
  afternoon,
  evening,
  night;

  static DayPart of(int hour) => switch (hour) {
    >= 5 && < 12 => morning,
    >= 12 && < 18 => afternoon,
    >= 18 && < 22 => evening,
    _ => night,
  };
}

/// "Good evening, Ana": the hero's title.
String greetingTitle(AppLocalizations l10n, int hour, String name) => switch (DayPart.of(hour)) {
  DayPart.morning => l10n.greetingTitleMorning(name),
  DayPart.afternoon => l10n.greetingTitleAfternoon(name),
  DayPart.evening => l10n.greetingTitleEvening(name),
  DayPart.night => l10n.greetingTitleNight(name),
};

/// The short budgeting tips for the time of day at [hour], one shown under
/// the title. They're written into the app (no AI), so they work offline.
List<String> greetingTipsFor(AppLocalizations l10n, int hour) => switch (DayPart.of(hour)) {
  DayPart.morning => [
    l10n.greetingMorning1,
    l10n.greetingMorning2,
    l10n.greetingMorning3,
    l10n.greetingMorning4,
    l10n.greetingMorning5,
    l10n.greetingMorning6,
    l10n.greetingMorning7,
    l10n.greetingMorning8,
  ],
  DayPart.afternoon => [
    l10n.greetingAfternoon1,
    l10n.greetingAfternoon2,
    l10n.greetingAfternoon3,
    l10n.greetingAfternoon4,
    l10n.greetingAfternoon5,
    l10n.greetingAfternoon6,
    l10n.greetingAfternoon7,
    l10n.greetingAfternoon8,
  ],
  DayPart.evening => [
    l10n.greetingEvening1,
    l10n.greetingEvening2,
    l10n.greetingEvening3,
    l10n.greetingEvening4,
    l10n.greetingEvening5,
    l10n.greetingEvening6,
  ],
  DayPart.night => [l10n.greetingNight1, l10n.greetingNight2, l10n.greetingNight3, l10n.greetingNight4],
};

/// The top of Home: the logo and the FUNDSY wordmark with the day and time at
/// the other end, then a greeting for the time of day and one short tip.
class HomeGreeting extends ConsumerStatefulWidget {
  const HomeGreeting({super.key});

  @override
  ConsumerState<HomeGreeting> createState() => _HomeGreetingState();
}

class _HomeGreetingState extends ConsumerState<HomeGreeting> {
  DateTime _now = DateTime.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _scheduleTick();
  }

  /// Updates the clock at the start of each minute.
  void _scheduleTick() {
    final now = DateTime.now();
    final nextMinute = DateTime(now.year, now.month, now.day, now.hour, now.minute + 1);
    _timer = Timer(nextMinute.difference(now), () {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
      _scheduleTick();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fullName = ref.watch(profileProvider).value?.name.trim() ?? '';
    final firstName = fullName.isEmpty ? l10n.greetingFallbackName : fullName.split(RegExp(r'\s+')).first;
    final tips = greetingTipsFor(l10n, _now.hour);
    final tip = tips[ref.watch(greetingSeedProvider) % tips.length];
    final dateTime = '${DateFormat.MMMEd().format(_now)} · ${DateFormat.jm().format(_now)}';
    final muted = context.textStyles.bodySmall!.copyWith(fontWeight: FontWeight.w300, color: context.muted);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const BrandLockup(),
            const SizedBox(width: AppSpacing.card),
            Flexible(
              child: Text(
                dateTime,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: muted,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.section),
        Text(
          greetingTitle(l10n, _now.hour, firstName),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.textStyles.headlineSmall!.copyWith(
            fontWeight: FontWeight.w700,
            color: context.colors.onSurface,
          ),
        ),
        const SizedBox(height: 4.0),
        Text(tip, maxLines: 2, overflow: TextOverflow.ellipsis, style: muted),
      ],
    );
  }
}
