import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/app/background/automation_controller.dart';
import 'package:fundsy/core/domain/year_month.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/core/widgets/amount_text.dart';
import 'package:fundsy/core/widgets/app_button.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/app_text_field.dart';
import 'package:fundsy/core/widgets/month_stepper.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';
import 'package:fundsy/features/accounts/presentation/widgets/account_form_fields.dart';
import 'package:fundsy/features/budgets/presentation/providers/budget_providers.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_dialogs.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_icon.dart';
import 'package:fundsy/features/plan/presentation/providers/plan_providers.dart';
import 'package:fundsy/l10n/error_messages.dart';
import 'package:fundsy/l10n/l10n.dart';

/// Adds a budget for [month] (the month shown on the Plan tab): an expense
/// category without a budget yet, and the funds to allocate from the money
/// bag (zero by default). The amount left in the money bag is shown at the
/// bottom as the user types.
class BudgetForm extends ConsumerStatefulWidget {
  const BudgetForm({super.key, required this.month});

  final YearMonth month;

  @override
  ConsumerState<BudgetForm> createState() => _BudgetFormState();
}

class _BudgetFormState extends ConsumerState<BudgetForm> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  String? _categoryId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _amount.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  /// The typed amount; empty is zero, null when it isn't a valid amount.
  Money? _parse(String text, Currency currency) {
    final cleaned = text.trim().replaceAll(',', '');
    if (cleaned.isEmpty) return Money.fromIntWithCurrency(0, currency);
    try {
      return Money.parseWithCurrency(cleaned, currency);
    } catch (_) {
      return null;
    }
  }

  String? _validateAmount(String? text, Currency currency, Money moneyBag) {
    final value = _parse(text ?? '', currency);
    if (value == null) return context.l10n.validationValidAmount;
    if (value.isNegative) return context.l10n.validationPositiveAmount;
    if (value > moneyBag) return context.l10n.onlyInMoneyBag(moneyBag.isNegative ? '0' : '$moneyBag');
    return null;
  }

  Future<void> _submit(Currency currency) async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final addBudget = await ref.read(addBudgetProvider.future);
      await addBudget(categoryId: _categoryId!, month: widget.month, amount: _parse(_amount.text, currency)!);
      requestAutomationRun(ref);
      if (mounted) context.pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      showCategorySnackBar(context, appErrorMessage(context, error, notFound: context.l10n.errorCategoryNotFound));
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = ref.watch(currencyProvider).value;
    final moneyBag = ref.watch(moneyBagProvider).value;
    final categories = ref.watch(categoriesProvider).value;
    final budgets = ref.watch(budgetsProvider(widget.month)).value;
    final loaded = currency != null && moneyBag != null && categories != null && budgets != null;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.newBudget)),
      body: ResponsiveCenter(
        child: !loaded
            ? Center(child: CircularProgressIndicator(color: context.accent))
            : _buildFields(currency, moneyBag, [
                for (final category in categories)
                  if (category.type == CategoryType.expense &&
                      !category.isHidden &&
                      !budgets.any((budget) => budget.categoryId == category.id))
                    category,
              ]),
      ),
      bottomNavigationBar: !loaded ? null : _buildBottomBar(currency, moneyBag),
    );
  }

  Widget _buildFields(Currency currency, Money moneyBag, List<Category> available) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: AppSpacing.pagePadding,
        children: [
          CardLabel(context.l10n.budgetStartsIn(monthLabel(widget.month)), maxLines: 3),
          const SizedBox(height: 24.0),
          FieldLabel(context.l10n.budgetCategoryLabel),
          DropdownButtonFormField<String>(
            initialValue: _categoryId,
            isExpanded: true,
            itemHeight: null,
            items: [
              for (final category in available)
                DropdownMenuItem(
                  value: category.id,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      children: [
                        CategoryIcon(icon: category.icon, color: category.color, size: 28.0),
                        const SizedBox(width: 12.0),
                        Expanded(
                          child: Text(
                            category.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textStyles.bodyLarge!.copyWith(color: context.colors.onSurface),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
            onChanged: _saving ? null : (value) => setState(() => _categoryId = value),
            validator: (value) => value == null ? context.l10n.budgetCategoryRequired : null,
            dropdownColor: context.card,
            borderRadius: BorderRadius.circular(kFieldRadius),
            icon: Icon(Symbols.expand_more_rounded, color: context.muted),
            style: context.textStyles.bodyLarge!.copyWith(color: context.colors.onSurface),
            decoration: fieldDecoration(
              context,
              hint: available.isEmpty ? context.l10n.budgetNoCategoriesLeft : context.l10n.budgetChooseCategory,
            ),
          ),
          if (available.isEmpty) ...[
            const SizedBox(height: 8.0),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppTextButton(
                icon: Symbols.add_rounded,
                label: context.l10n.addCategory,
                highlighted: true,
                onPressed: () => context.pushNamed('new-category', queryParameters: {'type': 'expense'}),
              ),
            ),
          ],
          const SizedBox(height: 24.0),
          AppTextField(
            controller: _amount,
            label: context.l10n.allocateFunds,
            hint: Money.fromIntWithCurrency(0, currency).format(currency.decimalDigits > 0 ? '0.00' : '0'),
            leadingIcon: Symbols.payments_rounded,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            validator: (value) => _validateAmount(value, currency, moneyBag),
            onSubmitted: (_) => _submit(currency),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(Currency currency, Money moneyBag) {
    final amount = _parse(_amount.text, currency);
    final left = amount == null ? moneyBag : moneyBag - amount;

    return ResponsiveCenter(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24.0, 8.0, 24.0, 24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(child: CardLabel(context.l10n.leftInMoneyBag)),
                  const SizedBox(width: 8.0),
                  AmountText(
                    amount: left,
                    style: context.textStyles.bodyLarge!.copyWith(
                      fontWeight: FontWeight.w700,
                      color: left.isNegative ? context.debitColor : context.colors.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16.0),
              AppButton(label: context.l10n.addBudget, isLoading: _saving, onPressed: () => _submit(currency)),
            ],
          ),
        ),
      ),
    );
  }
}
