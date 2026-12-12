import 'package:material_ui/material_ui.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

extension L10nContext on BuildContext {
  /// The app's strings in the current language (`lib/l10n/app_*.arb`).
  AppLocalizations get l10n => AppLocalizations.of(this);
}
