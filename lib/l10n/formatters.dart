import 'package:material_ui/material_ui.dart';

import 'l10n.dart';

/// A day number as an ordinal: "1st", "22nd" in English; "ika-1" in Filipino.
String ordinal(BuildContext context, int n) {
  if (!context.l10n.localeName.startsWith('en')) return context.l10n.ordinal('$n');
  if (n % 100 >= 11 && n % 100 <= 13) return '${n}th';
  return switch (n % 10) {
    1 => '${n}st',
    2 => '${n}nd',
    3 => '${n}rd',
    _ => '${n}th',
  };
}
