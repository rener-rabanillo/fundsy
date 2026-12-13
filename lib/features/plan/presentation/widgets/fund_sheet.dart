import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/app/background/automation_controller.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/core/widgets/app_button.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/month_stepper.dart';
import 'package:fundsy/core/widgets/app_text_field.dart';
import 'package:fundsy/features/accounts/presentation/widgets/account_form_fields.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_icon.dart';
import 'package:fundsy/features/goals/domain/entities/goal.dart';
import 'package:fundsy/features/goals/presentation/providers/goal_providers.dart';
import 'package:fundsy/features/plan/domain/entities/fund_location.dart';
import 'package:fundsy/features/plan/presentation/providers/plan_providers.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/l10n/error_messages.dart';

/// A user-facing message for an error thrown while moving funds or editing
/// a goal.
String planErrorMessage(BuildContext context, Object error) =>
    appErrorMessage(context, error, notFound: context.l10n.errorBudgetOrGoalNotFound);

/// Opens the modal that moves money out of [source]: from the money bag it
/// funds a budget or goal ("Fund"); from a budget or goal it moves funds to
/// another one or releases them to the money bag ("Move funds"). At most
/// [available] can be moved. Budgets are funded for [month]. Resolves to
/// true once funds were moved.
Future<bool> showFundSheet(
  BuildContext context, {
  required FundLocation source,
  required Money available,
  required YearMonth month,
}) async {
  final moved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.theme.scaffoldBackgroundColor,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.0))),
    builder: (context) => _FundSheet(source: source, available: available, month: month),
  );
  return moved ?? false;
}

/// One destination in the dropdown.
final class _Option {
  const _Option({required this.location, required this.label, required this.kind, this.icon, this.color});

  final FundLocation location;
  final String label;

  /// "Budget", "Goal" or "Money bag".
  final String kind;
  final String? icon;
  final Color? color;
}

class _FundSheet extends ConsumerStatefulWidget {
  const _FundSheet({required this.source, required this.available, required this.month});

  final FundLocation source;
  final Money available;
  final YearMonth month;

  @override
  ConsumerState<_FundSheet> createState() => _FundSheetState();
}

class _FundSheetState extends ConsumerState<_FundSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  FundLocation? _destination;
  bool _saving = false;
  String? _error;

  bool get _fromMoneyBag => widget.source is MoneyBagLocation;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  List<_Option> _options(List<Category> categories, List<Goal> goals) {
    final options = <_Option>[
      if (!_fromMoneyBag)
        _Option(location: const MoneyBagLocation(), label: context.l10n.releaseToMoneyBag, kind: context.l10n.moneyBag),
      for (final category in categories)
        if (category.type == CategoryType.expense && !category.isHidden)
          _Option(
            location: BudgetLocation(categoryId: category.id, month: widget.month),
            label: category.name,
            kind: context.l10n.budget,
            icon: category.icon,
            color: category.color,
          ),
      for (final goal in goals)
        if (!goal.isAchieved)
          _Option(
            location: GoalLocation(goal.id),
            label: goal.name,
            kind: context.l10n.goalLabel,
            icon: goal.icon,
            color: goal.color,
          ),
    ];
    return options.where((option) => option.location != widget.source).toList(growable: false);
  }

  Money? _parse(String text, Currency currency) {
    final cleaned = text.trim().replaceAll(',', '');
    if (cleaned.isEmpty) return null;
    try {
      return Money.parseWithCurrency(cleaned, currency);
    } catch (_) {
      return null;
    }
  }

  String? _validateAmount(String? text, Currency currency) {
    if ((text ?? '').trim().isEmpty) return context.l10n.validationEnterAmount;
    final value = _parse(text!, currency);
    if (value == null) return context.l10n.validationValidAmount;
    if (!value.isPositive) return context.l10n.validationGreaterThanZero;
    if (value > widget.available) {
      final available = '${widget.available}';
      return _fromMoneyBag ? context.l10n.onlyInMoneyBag(available) : context.l10n.onlyCanBeMoved(available);
    }
    return null;
  }

  Future<void> _submit(Currency currency) async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final moveFunds = await ref.read(moveFundsProvider.future);
      await moveFunds(from: widget.source, to: _destination!, amount: _parse(_amount.text, currency)!);
      requestAutomationRun(ref);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = planErrorMessage(context, error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = ref.watch(currencyProvider).value;
    final categories = ref.watch(categoriesProvider);
    final goals = ref.watch(goalsProvider);
    final loaded = currency != null && categories.hasValue && goals.hasValue;
    final options = loaded ? _options(categories.value!, goals.value!) : const <_Option>[];

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24.0, 12.0, 24.0, 24.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40.0,
                  height: 4.0,
                  decoration: BoxDecoration(color: context.outline, borderRadius: BorderRadius.circular(2.0)),
                ),
              ),
              const SizedBox(height: 16.0),
              Text(
                _fromMoneyBag ? context.l10n.fundBudgetOrGoal : context.l10n.moveFunds,
                style: context.textStyles.titleMedium!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: context.colors.onSurface,
                ),
              ),
              const SizedBox(height: 4.0),
              Text(
                _fromMoneyBag
                    ? context.l10n.moneyBagAvailable('${widget.available}', monthLabel(widget.month))
                    : context.l10n.availableToMove('${widget.available}'),
                style: context.textStyles.bodySmall!.copyWith(color: context.muted),
              ),
              const SizedBox(height: 24.0),
              if (!loaded)
                Center(child: CircularProgressIndicator(color: context.accent))
              else ...[
                FieldLabel(context.l10n.moveTo),
                DropdownButtonFormField<FundLocation>(
                  initialValue: _destination,
                  isExpanded: true,
                  itemHeight: null,
                  items: [
                    for (final option in options)
                      DropdownMenuItem(
                        value: option.location,
                        child: _OptionRow(option: option),
                      ),
                  ],
                  onChanged: _saving ? null : (value) => setState(() => _destination = value),
                  validator: (value) => value == null ? context.l10n.chooseDestination : null,
                  dropdownColor: context.card,
                  borderRadius: BorderRadius.circular(kFieldRadius),
                  icon: Icon(Symbols.expand_more_rounded, color: context.muted),
                  style: context.textStyles.bodyLarge!.copyWith(color: context.colors.onSurface),
                  decoration: fieldDecoration(
                    context,
                    hint: options.isEmpty ? context.l10n.noBudgetsOrGoals : context.l10n.chooseBudgetOrGoal,
                  ),
                ),
                const SizedBox(height: 24.0),
                AppTextField(
                  controller: _amount,
                  label: context.l10n.amountLabel,
                  hint: 'e.g. 1,000.00',
                  leadingIcon: Symbols.payments_rounded,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.done,
                  validator: (value) => _validateAmount(value, currency),
                  onSubmitted: (_) => _submit(currency),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12.0),
                  Text(_error!, style: context.textStyles.bodySmall!.copyWith(color: context.colors.error)),
                ],
                const SizedBox(height: 24.0),
                AppButton(
                  label: _fromMoneyBag ? context.l10n.fund : context.l10n.move,
                  isLoading: _saving,
                  onPressed: options.isEmpty ? null : () => _submit(currency),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({required this.option});

  final _Option option;

  @override
  Widget build(BuildContext context) {
    final icon = option.icon;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          if (icon != null)
            CategoryIcon(icon: icon, color: option.color ?? context.accent, size: 28.0)
          else
            Container(
              width: 28.0,
              height: 28.0,
              decoration: BoxDecoration(
                color: context.accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Icon(Symbols.shopping_bag_rounded, size: 18.0, color: context.accentForeground),
            ),
          const SizedBox(width: 12.0),
          Expanded(
            child: Text(
              option.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.bodyLarge!.copyWith(color: context.colors.onSurface),
            ),
          ),
          const SizedBox(width: 8.0),
          Text(option.kind, style: context.textStyles.bodySmall!.copyWith(color: context.muted)),
        ],
      ),
    );
  }
}
