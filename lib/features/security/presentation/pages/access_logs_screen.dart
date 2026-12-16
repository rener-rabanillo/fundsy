import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_card.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/placeholder_view.dart';
import 'package:fundsy/features/security/presentation/providers/security_providers.dart';
import 'package:fundsy/features/security/presentation/widgets/security_widgets.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';

/// `/security/access-logs`: every access log entry as a table (time, action,
/// device, status), scrolling sideways on narrow screens.
class AccessLogsScreen extends ConsumerWidget {
  const AccessLogsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final logs = ref.watch(accessLogsProvider(null));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.accessLogs)),
      body: ResponsiveCenter(
        child: switch (logs) {
          AsyncData(value: final entries) when entries.isEmpty => PlaceholderView(
            icon: Symbols.history_rounded,
            title: l10n.accessLogs,
            message: l10n.accessLogsEmpty,
          ),
          AsyncData(value: final entries) => ListView(
            padding: AppSpacing.pagePadding,
            children: [
              AppCard(
                padding: EdgeInsets.zero,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingTextStyle: context.cardTitleStyle,
                    dataTextStyle: context.bodyText.copyWith(color: context.colors.onSurface),
                    columns: [
                      DataColumn(label: Text(l10n.accessLogTime)),
                      DataColumn(label: Text(l10n.accessLogAction)),
                      DataColumn(label: Text(l10n.accessLogDevice)),
                      DataColumn(label: Text(l10n.accessLogStatus)),
                    ],
                    rows: [
                      for (final entry in entries)
                        DataRow(
                          cells: [
                            DataCell(Text(formatSecurityTime(entry.occurredAt))),
                            DataCell(Text(entry.action.label(context))),
                            DataCell(Text(deviceLabel(context, entry.device))),
                            DataCell(
                              Text(
                                entry.status.label(context),
                                style: context.bodyText.copyWith(color: entry.status.color(context)),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          AsyncError(:final error) => RetryMessage(
            message: securityErrorMessage(context, error),
            onRetry: () => ref.invalidate(accessLogsProvider(null)),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}
