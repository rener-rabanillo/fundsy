import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/app/background/automation_controller.dart';
import 'package:fundsy/app/themes/app_colors.dart';
import 'package:fundsy/core/domain/app_icons.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/core/domain/id_generator.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/core/widgets/app_button.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/app_text_field.dart';
import 'package:fundsy/core/widgets/async_entity_scaffold.dart';
import 'package:fundsy/features/accounts/domain/brand_interest.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/accounts/presentation/providers/account_provider.dart';
import 'package:fundsy/features/accounts/presentation/widgets/account_feedback.dart';
import 'package:fundsy/features/accounts/presentation/widgets/account_form_fields.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_dialogs.dart';
import 'package:fundsy/features/categories/presentation/widgets/icon_color_pickers.dart';
import 'package:fundsy/features/reminders/domain/entities/reminder.dart';
import 'package:fundsy/features/reminders/presentation/providers/reminder_providers.dart';
import 'package:fundsy/features/reminders/presentation/widgets/reminder_section.dart';
import 'package:fundsy/features/categories/domain/default_categories.dart';
import 'package:fundsy/l10n/formatters.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/l10n/enum_labels.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';

/// The account types offered in step 1, with their card copy. Cash or Bank
/// Account covers both `cash` (on-budget) and `asset` (left out of the
/// budget): the "Include on budget" switch in step 2 picks one.
List<({AccountType type, IconData icon, String title, String description})> _typeOptions(AppLocalizations l10n) => [
  (
    type: AccountType.cash,
    icon: Symbols.account_balance_wallet_rounded,
    title: l10n.accountOptionCashTitle,
    description: l10n.accountOptionCashDescription,
  ),
  (
    type: AccountType.credit,
    icon: Symbols.credit_card_rounded,
    title: l10n.accountTypeCredit,
    description: l10n.accountOptionCreditDescription,
  ),
  (
    type: AccountType.loan,
    icon: Symbols.account_balance_rounded,
    title: l10n.accountTypeLoan,
    description: l10n.accountOptionLoanDescription,
  ),
  (
    type: AccountType.liability,
    icon: Symbols.receipt_long_rounded,
    title: l10n.accountTypeLiability,
    description: l10n.accountOptionLiabilityDescription,
  ),
];

/// The step 1 card an account type belongs to.
AccountType _optionTypeOf(AccountType type) => type == AccountType.asset ? AccountType.cash : type;

String _dayCountDescription(AppLocalizations l10n, DayCountConvention convention) => switch (convention) {
  DayCountConvention.actual360 => l10n.dayCountActual360,
  DayCountConvention.actual365 => l10n.dayCountActual365,
  DayCountConvention.actualActual => l10n.dayCountActualActual,
};

enum _SemiMonthlyPreset {
  firstAndFifteenth(SemiMonthlyDays(1, 15)),
  fifteenthAndLast(SemiMonthlyDays(15, 31)),
  custom(null);

  const _SemiMonthlyPreset(this.days);

  final SemiMonthlyDays? days;

  String label(AppLocalizations l10n) => switch (this) {
    firstAndFifteenth => l10n.semiMonthlyFirstAndFifteenth,
    fifteenthAndLast => l10n.semiMonthlyFifteenthAndLast,
    custom => l10n.commonCustom,
  };

  static _SemiMonthlyPreset of(SemiMonthlyDays? days) =>
      values.firstWhere((preset) => preset.days != null && preset.days == days, orElse: () => custom);
}

/// Creates an account when [account] is null, otherwise edits it.
///
/// Creating takes two steps: pick the account type, then fill in its
/// details. Editing skips the first step, because the type can't change.
class AccountForm extends ConsumerStatefulWidget {
  const AccountForm(this.account, {super.key});

  final Account? account;

  @override
  ConsumerState<AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends ConsumerState<AccountForm> {
  final _formKey = GlobalKey<FormState>();
  late final Account? _existing = widget.account;
  late int _step = _existing == null ? 0 : 1;
  late AccountType? _type = _existing?.type;
  bool _saving = false;

  // Shared.
  late final _name = TextEditingController(text: _existing?.name);
  late String? _icon = _existing?.icon;
  bool _showIconError = false;
  final _startingBalance = TextEditingController();

  // Cash and asset. Off-budget makes a cash account an asset account; the
  // type can't change once saved.
  late bool _onBudget = _existing?.type != AccountType.asset;
  late bool _earnsInterest = false;
  final _interestRate = TextEditingController();
  final _withholdingTax = TextEditingController();
  final _requiredDailyBalance = TextEditingController();
  DayCountConvention _dayCount = DayCountConvention.actual365;
  Frequency? _payoutCycle;
  DateTime? _interestStart;

  /// Interest is posted to the protected Earned Interest category. Accounts
  /// saved before it existed keep the category they were given.
  String _interestCategoryId = DefaultCategory.earnedInterestId;

  /// With a bank or e-wallet logo that has an interest preset, the preset is
  /// used unless the user chooses to type their own details.
  bool _useOwnInterest = false;

  // Credit.
  final _creditLimit = TextEditingController();
  int? _statementDay;
  int? _gracePeriod;

  // Liability.
  DateTime? _dueDate;

  // Credit, loan and liability due-date reminder.
  ReminderDraft _reminder = ReminderDraft();

  // Loan.
  DateTime? _loanStart;
  final _contractualRate = TextEditingController();
  final _loanTerm = TextEditingController();
  Frequency? _paymentCycle;
  _SemiMonthlyPreset _semiMonthlyPreset = _SemiMonthlyPreset.firstAndFifteenth;
  int? _customFirstDay;
  int? _customSecondDay;

  bool get _isEditing => _existing != null;

  /// The icon's own color; a legacy icon keeps the account's color.
  Color get _color => AppIcons.colorOf(_icon ?? '', fallback: _existing?.color ?? AppColors.primary);

  /// The chosen logo's interest preset, for cash and asset accounts.
  BrandInterest? get _brandInterest =>
      _type == AccountType.cash || _type == AccountType.asset ? BrandInterest.of(_icon) : null;

  /// The preset the account will get, or null when the user types the details.
  BrandInterest? get _activePreset => _useOwnInterest ? null : _brandInterest;

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    switch (_existing) {
      // The details are filled in even while automatic posting is off, so
      // turning it back on restores them.
      case CashAccount(:final earnedInterest?):
        _earnsInterest = earnedInterest.isEnabled;
        _interestRate.text = _fixedText(earnedInterest.annualInterestRate);
        _withholdingTax.text = _fixedText(earnedInterest.withholdingTax);
        _requiredDailyBalance.text = _moneyText(earnedInterest.requiredDailyBalance);
        _dayCount = earnedInterest.dayCountConvention;
        _payoutCycle = earnedInterest.payoutCycle;
        _interestStart = earnedInterest.startDate;
        _interestCategoryId = earnedInterest.categoryId;
      case CreditAccount(:final creditLimit, :final statementDay, :final paymentGracePeriod):
        _creditLimit.text = _moneyText(creditLimit);
        _statementDay = statementDay;
        _gracePeriod = paymentGracePeriod;
      case LiabilityAccount(:final dueDate):
        _dueDate = dueDate;
      case LoanAccount loan:
        _loanStart = loan.initialDate;
        _contractualRate.text = _fixedText(loan.annualContractualRate);
        _loanTerm.text = '${loan.loanTermInMonths}';
        _paymentCycle = loan.paymentCycle;
        _semiMonthlyPreset = _SemiMonthlyPreset.of(loan.semiMonthlyDays);
        _customFirstDay = loan.semiMonthlyDays?.first;
        _customSecondDay = loan.semiMonthlyDays?.second;
      case CashAccount() || null:
        break;
    }
    if (_existing case CashAccount(:final icon, :final earnedInterest)) {
      _useOwnInterest = !(BrandInterest.of(icon)?.matches(earnedInterest) ?? true);
    }
    final reminderType = _reminderType(_existing?.type);
    final existing = _existing;
    if (existing != null && reminderType != null) {
      ref.read(reminderProvider((reminderType, existing.id)).future).then((reminder) {
        if (mounted && reminder != null) setState(() => _reminder = ReminderDraft.of(reminder));
      }, onError: (_) {});
    }
  }

  /// The due-date reminder each account type can have.
  static ReminderType? _reminderType(AccountType? type) => switch (type) {
    AccountType.credit => ReminderType.creditDue,
    AccountType.loan => ReminderType.loanDue,
    AccountType.liability => ReminderType.liabilityDue,
    _ => null,
  };

  /// The interest details typed in the form, or null when any is missing.
  EarnedInterest? _interestFromFields(Currency currency, {required bool enabled}) {
    final rate = _parseFixed(_interestRate.text);
    final tax = _parseFixed(_withholdingTax.text);
    final required = _parseMoney(_requiredDailyBalance.text, currency);
    if (rate == null || tax == null || required == null) return null;
    if (_payoutCycle == null || _interestStart == null) return null;
    return EarnedInterest(
      annualInterestRate: rate,
      withholdingTax: tax,
      requiredDailyBalance: required,
      dayCountConvention: _dayCount,
      payoutCycle: _payoutCycle!,
      startDate: _interestStart!,
      categoryId: _interestCategoryId,
      isEnabled: enabled,
    );
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _startingBalance,
      _interestRate,
      _withholdingTax,
      _requiredDailyBalance,
      _creditLimit,
      _contractualRate,
      _loanTerm,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  static String _fixedText(Fixed value) {
    final text = value.toString();
    if (!text.contains('.')) return text;
    return text.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  static String _moneyText(Money value) {
    final digits = value.currency.decimalDigits;
    return value.format(digits > 0 ? '0.${'0' * digits}' : '0');
  }

  Money? _parseMoney(String text, Currency currency) {
    final cleaned = text.trim().replaceAll(',', '');
    if (cleaned.isEmpty) return null;
    try {
      return Money.parseWithCurrency(cleaned, currency);
    } catch (_) {
      return null;
    }
  }

  static Fixed? _parseFixed(String text) {
    final cleaned = text.trim();
    if (cleaned.isEmpty) return null;
    try {
      return Fixed.parse(cleaned);
    } catch (_) {
      return null;
    }
  }

  String? _validatePercent(String? text) {
    final value = _parseFixed(text ?? '');
    if (value == null) return context.l10n.validationEnterRate;
    if (value < Fixed.zero || value > Fixed.fromInt(100, decimalDigits: 0)) return context.l10n.validationPercentRange;
    return null;
  }

  String? _validateAmount(String? text, Currency currency, {bool required = false, bool positive = false}) {
    if ((text ?? '').trim().isEmpty) return required ? context.l10n.validationEnterAmount : null;
    final value = _parseMoney(text!, currency);
    if (value == null) return context.l10n.validationValidAmount;
    if (value.isNegative) return context.l10n.validationPositiveAmount;
    if (positive && value.isZero) return context.l10n.validationGreaterThanZero;
    return null;
  }

  Future<void> _pickIcon() async {
    final icon = await showIconPicker(context, group: AppIconGroup.account, selected: _icon);
    if (icon == null) return;
    setState(() {
      // Another logo brings its own interest preset.
      if (BrandInterest.of(icon) != BrandInterest.of(_icon)) _useOwnInterest = false;
      _icon = icon;
      _showIconError = false;
      final brand = AppIcons.of(icon)?.name;
      if (brand != null && _name.text.trim().isEmpty) _name.text = brand;
    });
  }

  /// Unlocks the interest fields, filled in with the preset.
  void _useOwnInterestDetails(Currency currency) {
    setState(() {
      _useOwnInterest = true;
      if (_brandInterest case BrandEarnsInterest preset) {
        _earnsInterest = true;
        _interestRate.text = _fixedText(preset.annualRate);
        _withholdingTax.text = BrandEarnsInterest.withholdingTax;
        _requiredDailyBalance.text = _moneyText(Money.fromIntWithCurrency(preset.requiredDailyBalance, currency));
        _dayCount = BrandEarnsInterest.dayCount;
        _payoutCycle = preset.payoutCycle;
        _interestStart ??= _today();
      } else {
        _earnsInterest = false;
      }
    });
  }

  /// A cash or asset account's interest details. Off pauses automatic
  /// posting but keeps the details (the ones typed in, or else the saved
  /// ones).
  EarnedInterest? _interestToSave(Currency currency) {
    final saved = switch (_existing) {
      CashAccount(:final earnedInterest) => earnedInterest,
      _ => null,
    };
    switch (_activePreset) {
      case BrandEarnsInterest preset:
        return preset.toEarnedInterest(
          currency,
          startDate: preset.matches(saved) ? saved!.startDate : _today(),
          categoryId: _interestCategoryId,
        );
      case BrandNoInterest():
        return saved?.copyWith(isEnabled: false);
      case null:
        if (!_earnsInterest) return _interestFromFields(currency, enabled: false) ?? saved?.copyWith(isEnabled: false);
        return EarnedInterest(
          annualInterestRate: _parseFixed(_interestRate.text)!,
          withholdingTax: _parseFixed(_withholdingTax.text)!,
          requiredDailyBalance:
              _parseMoney(_requiredDailyBalance.text, currency) ?? Money.fromIntWithCurrency(0, currency),
          dayCountConvention: _dayCount,
          payoutCycle: _payoutCycle!,
          startDate: _interestStart!,
          categoryId: _interestCategoryId,
        );
    }
  }

  void _back() {
    if (!_isEditing && _step == 1) {
      setState(() => _step = 0);
    } else {
      context.pop();
    }
  }

  SemiMonthlyDays? get _semiMonthlyDays =>
      _semiMonthlyPreset.days ??
      (_customFirstDay != null && _customSecondDay != null
          ? SemiMonthlyDays(_customFirstDay!, _customSecondDay!)
          : null);

  Future<void> _submit(Currency currency) async {
    FocusScope.of(context).unfocus();
    final valid = _formKey.currentState!.validate();
    setState(() => _showIconError = _icon == null);
    if (!valid || _icon == null) return;

    final existing = _existing;
    final type = _type!;
    final zero = Money.fromIntWithCurrency(0, currency);
    final id = existing?.id ?? IdGenerator.newId();
    final name = _name.text.trim();
    final balance = existing?.balance ?? zero;
    final isClosed = existing?.isClosed ?? false;
    final starting = _parseMoney(_startingBalance.text, currency) ?? zero;

    final Account account = switch (type) {
      AccountType.cash || AccountType.asset => CashAccount(
        id: id,
        type: type,
        name: name,
        icon: _icon!,
        color: _color,
        balance: balance,
        isClosed: isClosed,
        earnedInterest: _interestToSave(currency),
      ),
      AccountType.credit => CreditAccount(
        id: id,
        name: name,
        icon: _icon!,
        color: _color,
        balance: balance,
        isClosed: isClosed,
        creditLimit: _parseMoney(_creditLimit.text, currency)!,
        statementDay: _statementDay!,
        paymentGracePeriod: _gracePeriod!,
      ),
      AccountType.liability => LiabilityAccount(
        id: id,
        name: name,
        icon: _icon!,
        color: _color,
        balance: balance,
        isClosed: isClosed,
        dueDate: _dueDate,
      ),
      AccountType.loan => LoanAccount(
        id: id,
        name: name,
        icon: _icon!,
        color: _color,
        balance: balance,
        isClosed: isClosed,
        // The principal is the starting balance; it can't be changed later.
        principalAmount: existing is LoanAccount ? existing.principalAmount : starting,
        initialDate: _loanStart!,
        annualContractualRate: _parseFixed(_contractualRate.text)!,
        loanTermInMonths: int.parse(_loanTerm.text.trim()),
        paymentCycle: _paymentCycle!,
        semiMonthlyDays: _paymentCycle == Frequency.semiMonthly ? _semiMonthlyDays : null,
      ),
    };

    setState(() => _saving = true);
    try {
      if (existing != null) {
        await (await ref.read(updateAccountProvider.future))(account);
      } else {
        // Owed balances are stored negative.
        final owed = type == AccountType.credit || type == AccountType.liability || type == AccountType.loan;
        final opening = starting.isZero ? null : (owed ? -starting : starting);
        await (await ref.read(addAccountProvider.future))(
          account,
          openingBalance: opening,
          openingDate: account is LoanAccount ? account.initialDate : DateTime.now(),
        );
      }
      final reminderType = _reminderType(type);
      if (reminderType != null) {
        // A liability without a due date has nothing to be reminded of.
        final timing = type == AccountType.liability && _dueDate == null ? null : _reminder.timing;
        await ref.read(setReminderProvider)(reminderType, id, timing);
      }
      requestAutomationRun(ref);
      if (mounted) context.pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      showCategorySnackBar(context, accountErrorMessage(context, error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = ref.watch(currencyProvider).value;

    return PopScope(
      canPop: _isEditing || _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step = 0);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: context.l10n.back,
            onPressed: _back,
            icon: const Icon(Symbols.arrow_back_rounded),
          ),
          title: Text(_isEditing ? context.l10n.editAccount : context.l10n.newAccount),
        ),
        body: ResponsiveCenter(
          child: currency == null
              ? Center(child: CircularProgressIndicator(color: context.accent))
              : Form(key: _formKey, child: _step == 0 ? _buildTypeStep() : _buildDetailsStep(currency)),
        ),
        bottomNavigationBar: ResponsiveCenter(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24.0, 8.0, 24.0, 24.0),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52.0,
                      child: OutlinedButton(
                        onPressed: _saving ? null : _back,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: context.accentForeground,
                          side: BorderSide(color: context.accentForeground),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.0)),
                          textStyle: context.textStyles.bodyLarge!.copyWith(fontWeight: FontWeight.w500),
                        ),
                        child: Text(!_isEditing && _step == 1 ? context.l10n.back : context.l10n.commonCancel),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16.0),
                  Expanded(
                    child: _step == 0
                        ? AppButton(label: context.l10n.next, onPressed: () => setState(() => _step = 1))
                        : AppButton(
                            label: _isEditing ? context.l10n.commonSave : context.l10n.commonAdd,
                            isLoading: _saving,
                            onPressed: currency == null ? null : () => _submit(currency),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _stepHeader(String step, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(step, style: context.textStyles.bodySmall!.copyWith(color: context.muted)),
          const SizedBox(height: 4.0),
          Text(title, style: context.textStyles.titleMedium!.copyWith(color: context.colors.onSurface)),
        ],
      ),
    );
  }

  Widget _buildTypeStep() {
    _type ??= AccountType.cash;
    final options = _typeOptions(context.l10n);
    return ListView(
      padding: const EdgeInsets.all(24.0),
      children: [
        _stepHeader(context.l10n.stepOneOfTwo, context.l10n.accountTypeQuestion),
        ...spaced([
          for (final option in options)
            RadioCard(
              title: option.title,
              description: option.description,
              icon: option.icon,
              selected: _optionTypeOf(_type!) == option.type,
              onTap: () => setState(
                () => _type = option.type == AccountType.cash && !_onBudget ? AccountType.asset : option.type,
              ),
            ),
        ], AppSpacing.listItem),
      ],
    );
  }

  Widget _buildDetailsStep(Currency currency) {
    final type = _type!;
    final typeTitle = _typeOptions(context.l10n).firstWhere((option) => option.type == _optionTypeOf(type)).title;
    final owed = type == AccountType.credit || type == AccountType.liability || type == AccountType.loan;
    const gap = SizedBox(height: 24.0);

    return ListView(
      padding: const EdgeInsets.all(24.0),
      children: [
        _stepHeader(
          _isEditing ? typeTitle : context.l10n.stepTwoOfTwo,
          _isEditing ? context.l10n.accountDetails : context.l10n.accountTypeDetails(typeTitle),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FieldLabel(context.l10n.commonIcon),
                IconPickerButton(
                  icon: _icon,
                  color: _color,
                  size: 56.0,
                  hasError: _showIconError,
                  onPressed: _saving ? null : _pickIcon,
                ),
              ],
            ),
            const SizedBox(width: 16.0),
            Expanded(
              child: AppTextField(
                controller: _name,
                label: context.l10n.commonName,
                hint: switch (type) {
                  AccountType.cash => context.l10n.accountNameHintCash,
                  AccountType.credit => context.l10n.accountNameHintCredit,
                  AccountType.asset => context.l10n.accountNameHintAsset,
                  AccountType.liability => context.l10n.accountNameHintLiability,
                  AccountType.loan => context.l10n.accountNameHintLoan,
                },
                leadingIcon: Symbols.label_rounded,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validator: (value) => (value ?? '').trim().isEmpty ? context.l10n.accountNameRequired : null,
              ),
            ),
          ],
        ),
        if (_showIconError) ...[
          const SizedBox(height: 8.0),
          Text(context.l10n.chooseAnIcon, style: context.textStyles.bodySmall!.copyWith(color: context.colors.error)),
        ],
        if (!_isEditing) ...[
          gap,
          _amountField(
            _startingBalance,
            label: type == AccountType.loan ? context.l10n.startingBalanceBorrowed : context.l10n.startingBalance,
            hint: owed ? context.l10n.startingBalanceOwedHint : context.l10n.amountHint,
            validator: (value) => _validateAmount(
              value,
              currency,
              required: type == AccountType.loan,
              positive: type == AccountType.loan,
            ),
          ),
        ],
        ...switch (type) {
          AccountType.cash || AccountType.asset => _cashFields(currency),
          AccountType.credit => _creditFields(currency),
          AccountType.liability => _liabilityFields(),
          AccountType.loan => _loanFields(),
        },
      ],
    );
  }

  Widget _amountField(
    TextEditingController controller, {
    required String label,
    required FormFieldValidator<String> validator,
    String? hint,
    IconData icon = Symbols.payments_rounded,
  }) {
    return AppTextField(
      controller: controller,
      label: label,
      hint: hint,
      leadingIcon: icon,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.next,
      validator: validator,
    );
  }

  Widget _percentField(TextEditingController controller, String label, {String? hint}) {
    return AppTextField(
      controller: controller,
      label: label,
      hint: hint,
      leadingIcon: Symbols.percent_rounded,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.next,
      validator: _validatePercent,
    );
  }

  static final _days = [for (var day = 1; day <= 31; day++) day];

  String _ordinal(int day) => ordinal(context, day);

  List<Widget> _cashFields(Currency currency) {
    const gap = SizedBox(height: 24.0);
    return [
      gap,
      // Decides between a cash (on-budget) and an asset (off-budget) account,
      // so it's fixed once the account is saved.
      SwitchField(
        title: context.l10n.includeOnBudget,
        description: _isEditing
            ? context.l10n.includeOnBudgetLocked
            : (_onBudget ? context.l10n.includeOnBudgetOnDescription : context.l10n.includeOnBudgetOffDescription),
        value: _onBudget,
        onChanged: _saving || _isEditing
            ? null
            : (value) => setState(() {
                _onBudget = value;
                _type = value ? AccountType.cash : AccountType.asset;
              }),
      ),
      gap,
      ..._interestSwitch(currency),
      if (_activePreset == null && _earnsInterest) ...[
        gap,
        _percentField(_interestRate, context.l10n.interestRateLabel),
        gap,
        _percentField(_withholdingTax, context.l10n.withholdingTaxLabel, hint: context.l10n.withholdingTaxHint),
        gap,
        _amountField(
          _requiredDailyBalance,
          label: context.l10n.requiredDailyBalance,
          hint: context.l10n.requiredDailyBalanceHint,
          icon: Symbols.account_balance_rounded,
          validator: (value) => _validateAmount(value, currency, required: true),
        ),
        gap,
        FieldLabel(context.l10n.dayCountConvention),
        for (final convention in DayCountConvention.values) ...[
          RadioCard(
            title: convention.l10nLabel(context),
            description: _dayCountDescription(context.l10n, convention),
            selected: _dayCount == convention,
            onTap: _saving ? null : () => setState(() => _dayCount = convention),
          ),
          const SizedBox(height: 8.0),
        ],
        const SizedBox(height: 16.0),
        LabeledDropdown<Frequency>(
          label: context.l10n.payoutCycle,
          value: _payoutCycle,
          items: Frequency.values.where(Frequency.payoutCycles.contains).toList(),
          labelOf: (frequency) => frequency.l10nLabel(context),
          icon: Symbols.event_repeat_rounded,
          hint: context.l10n.payoutCycleHint,
          onChanged: _saving ? null : (value) => setState(() => _payoutCycle = value),
          validator: (value) => value == null ? context.l10n.payoutCycleRequired : null,
        ),
        gap,
        DateField(
          label: context.l10n.interestStartsOn,
          value: _interestStart,
          hint: context.l10n.interestStartsOnHint,
          onChanged: (date) => setState(() => _interestStart = date),
          validator: (_) => _interestStart == null ? context.l10n.interestStartRequired : null,
        ),
      ],
    ];
  }

  /// The Earns interest switch. With a logo's preset it's locked and says
  /// what will be used, with a button to type other details instead.
  List<Widget> _interestSwitch(Currency currency) {
    final preset = _activePreset;
    final brandInterest = _brandInterest;
    final bank = AppIcons.of(_icon ?? '')?.name ?? '';
    return [
      SwitchField(
        title: context.l10n.earnsInterest,
        descriptionMaxLines: 5,
        description: switch (preset) {
          BrandEarnsInterest(:final annualRate, :final requiredDailyBalance, :final payoutCycle) =>
            requiredDailyBalance == 0
                ? context.l10n.brandInterestDescription(
                    bank,
                    _fixedText(annualRate),
                    payoutCycle.l10nLabel(context).toLowerCase(),
                  )
                : context.l10n.brandInterestWithMinimum(
                    bank,
                    _fixedText(annualRate),
                    payoutCycle.l10nLabel(context).toLowerCase(),
                    Money.fromIntWithCurrency(requiredDailyBalance, currency).toString(),
                  ),
          BrandNoInterest() => context.l10n.brandNoInterest(bank),
          null =>
            switch (_existing) {
                  CashAccount(:final isDemandDeposit) => isDemandDeposit,
                  _ => false,
                }
                ? context.l10n.earnsInterestOnDescription
                : context.l10n.earnsInterestOffDescription,
        },
        value: preset == null ? _earnsInterest : preset is BrandEarnsInterest,
        onChanged: _saving || preset != null ? null : (value) => setState(() => _earnsInterest = value),
      ),
      if (brandInterest != null) ...[
        const SizedBox(height: 8.0),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppTextButton(
            icon: preset == null ? Symbols.undo_rounded : Symbols.edit_rounded,
            label: preset == null ? context.l10n.brandInterestUsePreset(bank) : context.l10n.brandInterestUseOwn,
            highlighted: true,
            onPressed: _saving
                ? null
                : preset == null
                ? () => setState(() => _useOwnInterest = false)
                : () => _useOwnInterestDetails(currency),
          ),
        ),
      ],
    ];
  }

  List<Widget> _creditFields(Currency currency) {
    const gap = SizedBox(height: 24.0);
    return [
      gap,
      _amountField(
        _creditLimit,
        label: context.l10n.creditLimit,
        hint: 'e.g. 50,000.00',
        icon: Symbols.credit_card_rounded,
        validator: (value) => _validateAmount(value, currency, required: true, positive: true),
      ),
      gap,
      LabeledDropdown<int>(
        label: context.l10n.statementDay,
        value: _statementDay,
        items: _days,
        labelOf: (day) => context.l10n.dayOfMonth(_ordinal(day)),
        icon: Symbols.calendar_month_rounded,
        hint: context.l10n.statementDayHint,
        onChanged: _saving ? null : (value) => setState(() => _statementDay = value),
        validator: (value) => value == null ? context.l10n.statementDayRequired : null,
      ),
      gap,
      LabeledDropdown<int>(
        label: context.l10n.paymentGracePeriod,
        value: _gracePeriod,
        items: _days,
        labelOf: context.l10n.graceDays,
        icon: Symbols.hourglass_rounded,
        hint: context.l10n.gracePeriodHint,
        onChanged: _saving ? null : (value) => setState(() => _gracePeriod = value),
        validator: (value) => value == null ? context.l10n.gracePeriodRequired : null,
      ),
      gap,
      _reminderSection(context.l10n.reminderCreditDue),
    ];
  }

  Widget _reminderSection(String description) => ReminderSection(
    value: _reminder,
    description: description,
    onChanged: _saving ? null : (value) => setState(() => _reminder = value),
  );

  List<Widget> _liabilityFields() {
    return [
      const SizedBox(height: 24.0),
      DateField(
        label: context.l10n.dueDateOptional,
        value: _dueDate,
        hint: context.l10n.dueDateHint,
        onChanged: (date) => setState(() => _dueDate = date),
        onCleared: () => setState(() => _dueDate = null),
      ),
      if (_dueDate != null) ...[const SizedBox(height: 24.0), _reminderSection(context.l10n.reminderBeforeDue)],
    ];
  }

  List<Widget> _loanFields() {
    const gap = SizedBox(height: 24.0);
    final firstDays = [for (var day = 1; day <= 30; day++) day];
    final secondDays = [for (var day = (_customFirstDay ?? 1) + 1; day <= 31; day++) day];

    return [
      gap,
      DateField(
        label: context.l10n.loanStartDate,
        value: _loanStart,
        hint: context.l10n.loanStartDateHint,
        onChanged: (date) => setState(() => _loanStart = date),
        validator: (_) => _loanStart == null ? context.l10n.loanStartRequired : null,
      ),
      gap,
      _percentField(_contractualRate, context.l10n.contractualRate, hint: context.l10n.contractualRateHint),
      gap,
      AppTextField(
        controller: _loanTerm,
        label: context.l10n.loanTermMonths,
        hint: 'e.g. 36',
        leadingIcon: Symbols.date_range_rounded,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        validator: (value) {
          final months = int.tryParse((value ?? '').trim());
          if (months == null) return context.l10n.loanTermRequired;
          if (months <= 0) return context.l10n.loanTermMin;
          return null;
        },
      ),
      gap,
      LabeledDropdown<Frequency>(
        label: context.l10n.paymentCycle,
        value: _paymentCycle,
        items: Frequency.values.where(Frequency.paymentCycles.contains).toList(),
        labelOf: (frequency) => frequency.l10nLabel(context),
        icon: Symbols.event_repeat_rounded,
        hint: context.l10n.paymentCycleHint,
        onChanged: _saving ? null : (value) => setState(() => _paymentCycle = value),
        validator: (value) => value == null ? context.l10n.paymentCycleRequired : null,
      ),
      if (_paymentCycle == Frequency.semiMonthly) ...[
        gap,
        FieldLabel(context.l10n.paymentDays),
        for (final preset in _SemiMonthlyPreset.values) ...[
          RadioCard(
            title: preset.label(context.l10n),
            selected: _semiMonthlyPreset == preset,
            onTap: _saving ? null : () => setState(() => _semiMonthlyPreset = preset),
          ),
          const SizedBox(height: 8.0),
        ],
        if (_semiMonthlyPreset == _SemiMonthlyPreset.custom) ...[
          const SizedBox(height: 16.0),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: LabeledDropdown<int>(
                  label: context.l10n.firstDay,
                  value: _customFirstDay,
                  items: firstDays,
                  labelOf: _ordinal,
                  onChanged: _saving
                      ? null
                      : (value) => setState(() {
                          _customFirstDay = value;
                          if (_customSecondDay != null && value != null && _customSecondDay! <= value) {
                            _customSecondDay = null;
                          }
                        }),
                  validator: (value) => value == null ? context.l10n.validationChooseDay : null,
                ),
              ),
              const SizedBox(width: 16.0),
              Expanded(
                child: LabeledDropdown<int>(
                  label: context.l10n.secondDay,
                  value: _customSecondDay,
                  items: secondDays,
                  labelOf: (day) => day == 31 ? context.l10n.lastDay : _ordinal(day),
                  onChanged: _saving ? null : (value) => setState(() => _customSecondDay = value),
                  validator: (value) => value == null ? context.l10n.validationChooseDay : null,
                ),
              ),
            ],
          ),
        ],
      ],
      gap,
      _reminderSection(context.l10n.reminderEachPayment),
    ];
  }
}

/// The edit route: loads the account by id, then shows [AccountForm].
class EditAccountLoader extends ConsumerWidget {
  const EditAccountLoader({super.key, required this.accountId});

  final String accountId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncEntityScaffold(
      value: ref.watch(accountProvider(accountId)),
      title: context.l10n.editAccount,
      notFoundMessage: context.l10n.errorAccountNotFound,
      builder: AccountForm.new,
    );
  }
}
