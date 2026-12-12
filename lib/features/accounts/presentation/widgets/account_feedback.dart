import 'package:material_ui/material_ui.dart';
import 'package:fundsy/l10n/error_messages.dart';
import 'package:fundsy/l10n/l10n.dart';

/// A user-facing message for an error thrown by an account use case.
String accountErrorMessage(BuildContext context, Object error) =>
    appErrorMessage(context, error, notFound: context.l10n.errorAccountNotFound);
