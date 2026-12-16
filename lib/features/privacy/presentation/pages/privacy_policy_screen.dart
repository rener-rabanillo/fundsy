import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';

/// `/privacy-policy`: what Fundsy does with the user's data.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  /// Change with the policy text.
  static final DateTime lastUpdated = DateTime(2026, 12, 13);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sections = [
      (l10n.privacyIntroTitle, l10n.privacyIntroBody),
      (l10n.privacyCollectTitle, l10n.privacyCollectBody),
      (l10n.privacyUseTitle, l10n.privacyUseBody),
      (l10n.privacyStorageTitle, l10n.privacyStorageBody),
      (l10n.privacyAiTitle, l10n.privacyAiBody),
      (l10n.privacyOnDeviceTitle, l10n.privacyOnDeviceBody),
      (l10n.privacySharingTitle, l10n.privacySharingBody),
      (l10n.privacyRetentionTitle, l10n.privacyRetentionBody),
      (l10n.privacySecurityTitle, l10n.privacySecurityBody),
      (l10n.privacyRightsTitle, l10n.privacyRightsBody),
      (l10n.privacyPermissionsTitle, l10n.privacyPermissionsBody),
      (l10n.privacyChildrenTitle, l10n.privacyChildrenBody),
      (l10n.privacyChangesTitle, l10n.privacyChangesBody),
      (l10n.privacyContactTitle, l10n.privacyContactBody),
    ];
    final body = context.textStyles.bodyMedium!.copyWith(color: context.colors.onSurface, height: 1.5);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.drawerPrivacyPolicy)),
      body: ResponsiveCenter(
        child: SelectionArea(
          child: ListView(
            padding: AppSpacing.pagePadding,
            children: spaced([
              CardLabel(l10n.privacyLastUpdated(DateFormat.yMMMMd().format(lastUpdated))),
              for (final (index, (title, text)) in sections.indexed)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${index + 1}. $title', style: context.headingStyle),
                    const SizedBox(height: 8.0),
                    Text(text, style: body),
                  ],
                ),
            ], AppSpacing.section),
          ),
        ),
      ),
    );
  }
}
