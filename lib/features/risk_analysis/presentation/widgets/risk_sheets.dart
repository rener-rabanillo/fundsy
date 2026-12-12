import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/core/widgets/app_button.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/app_text_field.dart';
import 'package:fundsy/features/accounts/presentation/widgets/account_form_fields.dart';
import 'package:fundsy/features/risk_analysis/domain/entities/risk_assumptions.dart';
import 'package:fundsy/l10n/enum_labels.dart';
import 'package:fundsy/l10n/l10n.dart';

Future<T?> _showSheet<T>(BuildContext context, Widget Function(BuildContext) builder) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: context.theme.scaffoldBackgroundColor,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.0))),
  builder: builder,
);

/// Asks for the simulation's assumptions; returns the new ones, or null when
/// dismissed.
Future<RiskAssumptions?> showRiskSettingsSheet(BuildContext context, RiskAssumptions current) =>
    _showSheet(context, (_) => _SettingsSheet(current: current));

/// Asks for a typical month's income and spending when the history is too
/// short; returns null when dismissed.
Future<RiskEstimates?> showRiskEstimatesSheet(BuildContext context, RiskEstimates? current) =>
    _showSheet(context, (_) => _EstimatesSheet(current: current));

Money? _parse(String text, Currency currency) {
  final cleaned = text.trim().replaceAll(',', '');
  if (cleaned.isEmpty) return null;
  try {
    return Money.parseWithCurrency(cleaned, currency);
  } catch (_) {
    return null;
  }
}

String _plain(Money money) => money.format('#,##0.00');

String? _validateAmount(BuildContext context, String? text, Currency currency, {required bool optional}) {
  final value = text ?? '';
  if (value.trim().isEmpty) return optional ? null : context.l10n.validationEnterAmount;
  final money = _parse(value, currency);
  if (money == null) return context.l10n.validationValidAmount;
  if (money.isNegative) return context.l10n.validationGreaterThanZero;
  return null;
}

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: AppSpacing.pagePadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: context.headingStyle),
            const SizedBox(height: AppSpacing.sectionTitleGap),
            ...spaced(children, AppSpacing.card),
          ],
        ),
      ),
    );
  }
}

class _SettingsSheet extends ConsumerStatefulWidget {
  const _SettingsSheet({required this.current});

  final RiskAssumptions current;

  @override
  ConsumerState<_SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends ConsumerState<_SettingsSheet> {
  final _formKey = GlobalKey<FormState>();
  late RiskAssumptions _value = widget.current;
  late final _extra = TextEditingController(
    text: widget.current.extraDebtPayment == null ? '' : _plain(widget.current.extraDebtPayment!),
  );

  @override
  void dispose() {
    _extra.dispose();
    super.dispose();
  }

  void _submit(Currency currency) {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final extra = _parse(_extra.text, currency);
    Navigator.of(context).pop(_value.copyWith(extraDebtPayment: () => extra == null || extra.isZero ? null : extra));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currency = ref.watch(currencyProvider).value;
    return Form(
      key: _formKey,
      child: _SheetFrame(
        title: l10n.riskAnalysisSettings,
        children: [
          LabeledDropdown<int>(
            label: l10n.riskSettingsHorizon,
            icon: Symbols.date_range_rounded,
            value: _value.horizonMonths,
            items: RiskAssumptions.horizons,
            labelOf: (months) => l10n.riskHorizonOption('$months'),
            onChanged: (months) => setState(() => _value = _value.copyWith(horizonMonths: months)),
          ),
          LabeledDropdown<IncomeStability>(
            label: l10n.riskSettingsIncomeStability,
            icon: Symbols.work_rounded,
            value: _value.incomeStability,
            items: IncomeStability.values,
            labelOf: (item) => item.l10nLabel(context),
            onChanged: (item) => setState(() => _value = _value.copyWith(incomeStability: item)),
          ),
          LabeledDropdown<IncomeLossRisk>(
            label: l10n.riskSettingsIncomeLoss,
            icon: Symbols.work_off_rounded,
            value: _value.incomeLossRisk,
            items: IncomeLossRisk.values,
            labelOf: (item) => item.l10nLabel(context),
            onChanged: (item) => setState(() => _value = _value.copyWith(incomeLossRisk: item)),
          ),
          LabeledDropdown<EmergencyFrequency>(
            label: l10n.riskSettingsEmergencies,
            icon: Symbols.emergency_rounded,
            value: _value.emergencyFrequency,
            items: EmergencyFrequency.values,
            labelOf: (item) => item.l10nLabel(context),
            onChanged: (item) => setState(() => _value = _value.copyWith(emergencyFrequency: item)),
          ),
          LabeledDropdown<DebtStrategy>(
            label: l10n.riskSettingsDebtStrategy,
            icon: Symbols.credit_score_rounded,
            value: _value.debtStrategy,
            items: DebtStrategy.values,
            labelOf: (item) => item.l10nLabel(context),
            onChanged: (item) => setState(() => _value = _value.copyWith(debtStrategy: item)),
          ),
          if (currency != null)
            AppTextField(
              controller: _extra,
              label: l10n.riskSettingsExtraPayment,
              leadingIcon: Symbols.payments_rounded,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.done,
              validator: (text) => _validateAmount(context, text, currency, optional: true),
              onSubmitted: (_) => _submit(currency),
            ),
          AppButton(label: l10n.riskAnalysisRun, onPressed: currency == null ? null : () => _submit(currency)),
        ],
      ),
    );
  }
}

class _EstimatesSheet extends ConsumerStatefulWidget {
  const _EstimatesSheet({required this.current});

  final RiskEstimates? current;

  @override
  ConsumerState<_EstimatesSheet> createState() => _EstimatesSheetState();
}

class _EstimatesSheetState extends ConsumerState<_EstimatesSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _income = TextEditingController(text: widget.current == null ? '' : _plain(widget.current!.monthlyIncome));
  late final _expenses = TextEditingController(
    text: widget.current == null ? '' : _plain(widget.current!.monthlyExpenses),
  );

  @override
  void dispose() {
    _income.dispose();
    _expenses.dispose();
    super.dispose();
  }

  void _submit(Currency currency) {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      RiskEstimates(monthlyIncome: _parse(_income.text, currency)!, monthlyExpenses: _parse(_expenses.text, currency)!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currency = ref.watch(currencyProvider).value;
    return Form(
      key: _formKey,
      child: _SheetFrame(
        title: l10n.riskEstimatesTitle,
        children: [
          Text(l10n.riskEstimatesBody, style: context.bodyText),
          if (currency != null) ...[
            AppTextField(
              controller: _income,
              label: l10n.riskEstimatesIncome,
              leadingIcon: Symbols.trending_up_rounded,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.next,
              validator: (text) => _validateAmount(context, text, currency, optional: false),
            ),
            AppTextField(
              controller: _expenses,
              label: l10n.riskEstimatesExpenses,
              leadingIcon: Symbols.trending_down_rounded,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.done,
              validator: (text) => _validateAmount(context, text, currency, optional: false),
              onSubmitted: (_) => _submit(currency),
            ),
          ],
          AppButton(label: l10n.riskAnalysisRun, onPressed: currency == null ? null : () => _submit(currency)),
        ],
      ),
    );
  }
}
