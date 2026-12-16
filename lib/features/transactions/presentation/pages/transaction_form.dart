import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/app/background/automation_controller.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/core/domain/id_generator.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/core/widgets/app_button.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/app_text_field.dart';
import 'package:fundsy/core/widgets/async_entity_scaffold.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/accounts/presentation/providers/account_provider.dart';
import 'package:fundsy/features/accounts/presentation/widgets/account_form_fields.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_dialogs.dart';
import 'package:fundsy/features/receipts/presentation/providers/receipt_providers.dart';
import 'package:fundsy/features/reminders/domain/entities/reminder.dart';
import 'package:fundsy/features/reminders/presentation/providers/reminder_providers.dart';
import 'package:fundsy/features/reminders/presentation/widgets/reminder_section.dart';
import 'package:fundsy/features/scheduled_transactions/domain/entities/scheduled_transaction.dart';
import 'package:fundsy/features/scheduled_transactions/presentation/providers/scheduled_transaction_providers.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';
import 'package:fundsy/features/transactions/domain/entities/transfer.dart';
import 'package:fundsy/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:fundsy/features/transactions/presentation/routing/transaction_prefill.dart';
import 'package:fundsy/features/transactions/presentation/widgets/transaction_feedback.dart';
import 'package:fundsy/features/transactions/presentation/widgets/transaction_widgets.dart';
import 'package:fundsy/l10n/formatters.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/l10n/enum_labels.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';

/// Which accounts each transaction type can post to (closed ones never).
/// Inflow: cash and asset. Outflow: cash, credit and asset (credit cards are
/// for everyday spending). Transfer: any account.
bool accountAllowedFor(TransactionType type, Account account) => switch (type) {
  TransactionType.inflow => account.type == AccountType.cash || account.type == AccountType.asset,
  TransactionType.outflow =>
    account.type == AccountType.cash || account.type == AccountType.credit || account.type == AccountType.asset,
  TransactionType.transfer => true,
};

/// The category type a transfer needs, or null when it needs none: money
/// leaving the budget (on → off) is an expense, money entering it (off → on)
/// is income, and transfers on one side of the budget aren't categorized.
CategoryType? transferCategoryType(Account? source, Account? destination) {
  if (source == null || destination == null || source.isOnBudget == destination.isOnBudget) return null;
  return source.isOnBudget ? CategoryType.expense : CategoryType.income;
}

/// Same presets as a loan's payment days and a goal's contribution days.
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

/// Creates a transaction when [entry] is null, otherwise edits it. A transfer
/// entry opens the transfer form. With [schedule] it edits that scheduled
/// transaction instead.
///
/// When creating, the repeat button next to the date and time picks a posting
/// cycle. A repeating entry, or one dated in the future, is saved as a
/// scheduled transaction (one-time when it doesn't repeat) that posts itself;
/// anything else is recorded right away.
///
/// [prefill] fills the form when creating: values from the route's query
/// parameters, e.g. the account from an account's details screen (also the
/// "From" account of a transfer) or the details of a scanned receipt. The
/// camera button in the app bar scans a receipt while online.
class TransactionForm extends ConsumerStatefulWidget {
  const TransactionForm(this.entry, {super.key, this.prefill}) : schedule = null;

  const TransactionForm.schedule(ScheduledTransaction this.schedule, {super.key}) : entry = null, prefill = null;

  final TransactionEntry? entry;
  final TransactionPrefill? prefill;
  final ScheduledTransaction? schedule;

  @override
  ConsumerState<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends ConsumerState<TransactionForm> {
  final _formKey = GlobalKey<FormState>();
  late final TransactionEntry? _existing = widget.entry;
  late final ScheduledTransaction? _schedule = widget.schedule;
  final _amount = TextEditingController();
  final _note = TextEditingController();

  TransactionType _type = TransactionType.outflow;
  late DateTime _occurredAt;
  String? _accountId;
  String? _categoryId;
  String? _fromId;
  String? _toId;
  bool _saving = false;

  // Scheduling (creating, or editing a schedule).
  Frequency? _cycle;
  _SemiMonthlyPreset _semiMonthlyPreset = _SemiMonthlyPreset.firstAndFifteenth;
  int? _customFirstDay;
  int? _customSecondDay;
  DateTime? _endDate;
  ReminderDraft _reminder = ReminderDraft();

  bool get _isEditing => _existing != null || _schedule != null;

  /// A posted transaction can't become a scheduled one, so the repeat button
  /// shows only when creating or editing a schedule.
  bool get _canSchedule => _existing == null;

  /// Saved as a scheduled transaction: repeating, dated in the future, or
  /// already a schedule.
  bool get _isScheduled =>
      _schedule != null || (_canSchedule && (_cycle != null || _occurredAt.isAfter(DateTime.now())));

  SemiMonthlyDays? get _semiMonthlyDays =>
      _semiMonthlyPreset.days ??
      (_customFirstDay != null && _customSecondDay != null
          ? SemiMonthlyDays(_customFirstDay!, _customSecondDay!)
          : null);

  /// Starting balances keep their account and direction, and have no
  /// category.
  bool get _isOpeningBalance => _existing?.isOpeningBalance ?? false;

  /// Accounts and the category the entry already uses stay selectable when
  /// editing, even if closed or hidden since; the validator explains a closed
  /// account on save.
  Set<String> get _originalAccountIds => accountIdsOf(_existing);

  String? get _originalCategoryId => _existing?.categoryId;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _occurredAt = DateTime(now.year, now.month, now.day, now.hour, now.minute);

    switch (_existing) {
      case SingleEntry(:final transaction):
        _type = transaction.side == EntrySide.credit ? TransactionType.inflow : TransactionType.outflow;
        _occurredAt = transaction.occurredAt;
        _accountId = transaction.accountId;
        _categoryId = transaction.categoryId;
        _amount.text = _moneyText(transaction.amount);
        _note.text = transaction.note ?? '';
      case TransferEntry(:final transfer):
        _type = TransactionType.transfer;
        _occurredAt = transfer.occurredAt;
        _fromId = transfer.sourceAccountId;
        _toId = transfer.destinationAccountId;
        _categoryId = transfer.categoryId;
        _amount.text = _moneyText(transfer.amount);
        _note.text = transfer.note ?? '';
      case null:
        _applyPrefill(widget.prefill);
    }

    final schedule = _schedule;
    if (schedule != null) {
      _type = schedule.type;
      _occurredAt = schedule.nextOccurrenceAt ?? schedule.startAt;
      _accountId = schedule.primaryAccountId;
      _fromId = schedule.sourceAccountId;
      _toId = schedule.destinationAccountId;
      _categoryId = schedule.categoryId;
      _amount.text = _moneyText(schedule.amount);
      _note.text = schedule.note ?? '';
      _cycle = schedule.postingCycle;
      _endDate = schedule.endDate;
      if (schedule.semiMonthlyDays case final days?) {
        _semiMonthlyPreset = _SemiMonthlyPreset.of(days);
        _customFirstDay = days.first;
        _customSecondDay = days.second;
      }
      ref.read(reminderProvider((ReminderType.scheduledTransaction, schedule.id)).future).then((reminder) {
        if (mounted && reminder != null) setState(() => _reminder = ReminderDraft.of(reminder));
      }, onError: (_) {});
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _applyPrefill(TransactionPrefill? prefill) {
    if (prefill == null) return;
    if (prefill.type case final type? when type != TransactionType.transfer) _type = type;
    if (prefill.occurredAt case final at?) {
      _occurredAt = DateTime(at.year, at.month, at.day, at.hour, at.minute);
    }
    _accountId = prefill.accountId;
    _fromId = prefill.accountId;
    _categoryId = prefill.categoryId;
    // The form has no description field: a scanned receipt's description
    // (usually the store) is kept as the note.
    _note.text = prefill.description ?? '';
    _amount.text = prefill.amount ?? '';
  }

  /// Opens the camera; a scanned receipt reopens the form filled with its
  /// details. The account already chosen is kept when the receipt names none.
  Future<void> _scanReceipt() async {
    final scanned = await context.pushNamed<TransactionPrefill>('scan-receipt');
    if (scanned == null || !mounted) return;
    final prefill = TransactionPrefill(
      type: scanned.type,
      occurredAt: scanned.occurredAt,
      accountId: scanned.accountId ?? (_type == TransactionType.transfer ? _fromId : _accountId),
      categoryId: scanned.categoryId,
      description: scanned.description,
      amount: scanned.amount,
    );
    context.pushReplacementNamed('new-transaction', queryParameters: prefill.toQuery());
  }

  static String _moneyText(Money value) {
    final digits = value.currency.decimalDigits;
    return value.format(digits > 0 ? '0.${'0' * digits}' : '0');
  }

  static Money? _parseMoney(String text, Currency currency) {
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
    final value = _parseMoney(text!, currency);
    if (value == null) return context.l10n.validationValidAmount;
    if (!value.isPositive) return context.l10n.validationGreaterThanZero;
    return null;
  }

  /// Editing can switch between inflow and outflow, but not to or from a
  /// transfer: those are stored differently (one row vs. two legs).
  bool _segmentEnabled(TransactionType type) => switch (_existing) {
    // Schedules store every type in one row, so they can switch freely.
    null => true,
    TransferEntry() => type == TransactionType.transfer,
    SingleEntry() => type != TransactionType.transfer,
  };

  List<Account> _accountChoices(List<Account> all, TransactionType type, {String? exclude}) => all
      .where((account) => accountAllowedFor(type, account))
      .where((account) => !account.isClosed || _originalAccountIds.contains(account.id))
      .where((account) => account.id != exclude)
      .toList();

  List<Category> _categoryChoices(List<Category> all, CategoryType type) => all
      .where((category) => category.type == type)
      .where((category) => !category.isHidden || category.id == _originalCategoryId)
      .toList();

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _occurredAt,
      firstDate: DateTime(1970),
      lastDate: DateTime(2100),
      builder: (context, child) => context.pickerTheme(child),
    );
    if (picked != null) {
      setState(
        () => _occurredAt = DateTime(picked.year, picked.month, picked.day, _occurredAt.hour, _occurredAt.minute),
      );
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_occurredAt),
      builder: (context, child) => context.pickerTheme(child),
    );
    if (picked != null) {
      setState(
        () => _occurredAt = DateTime(_occurredAt.year, _occurredAt.month, _occurredAt.day, picked.hour, picked.minute),
      );
    }
  }

  /// The description of an income or expense. The form has no description
  /// field, so it's the category's name. When editing, a description that
  /// isn't the original category's name (an imported or older one) is kept;
  /// one that is follows the category.
  String _singleDescription(Map<String, Category> categoryById, {String? original, String? originalCategoryId}) {
    if (original != null && original != categoryById[originalCategoryId]?.name) return original;
    return categoryById[_categoryId]?.name ?? original ?? '';
  }

  Future<void> _submit(Currency currency, Map<String, Account> accountById, Map<String, Category> categoryById) async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final existing = _existing;
    final amount = _parseMoney(_amount.text, currency)!;
    final note = _note.text.trim().isEmpty ? null : _note.text.trim();

    setState(() => _saving = true);
    if (_isScheduled) {
      await _submitSchedule(amount, note, accountById, categoryById);
      return;
    }
    try {
      switch (_type) {
        case TransactionType.inflow || TransactionType.outflow:
          final original = existing is SingleEntry ? existing.transaction : null;
          final transaction = Transaction(
            id: original?.id ?? IdGenerator.newId(),
            accountId: _accountId!,
            categoryId: _isOpeningBalance ? null : _categoryId,
            kind: original?.kind ?? TransactionKind.standard,
            occurredAt: _occurredAt,
            description: _singleDescription(
              categoryById,
              original: original?.description,
              originalCategoryId: original?.categoryId,
            ),
            side: _isOpeningBalance
                ? original!.side
                : (_type == TransactionType.inflow ? EntrySide.credit : EntrySide.debit),
            amount: amount,
            note: note,
            automation: original?.automation,
          );
          if (original == null) {
            await (await ref.read(addTransactionProvider.future))(transaction);
          } else {
            await (await ref.read(updateTransactionProvider.future))(transaction);
          }
        case TransactionType.transfer:
          final original = existing is TransferEntry ? existing.transfer : null;
          final source = accountById[_fromId]!;
          final destination = accountById[_toId]!;
          final transfer = Transfer(
            id: original?.id ?? IdGenerator.newId(),
            sourceTransactionId: original?.sourceTransactionId ?? IdGenerator.newId(),
            destinationTransactionId: original?.destinationTransactionId ?? IdGenerator.newId(),
            sourceAccountId: source.id,
            destinationAccountId: destination.id,
            amount: amount,
            occurredAt: _occurredAt,
            // The form has no description field for transfers; each leg shows
            // this on its account's transaction list.
            description: context.l10n.transferDescription(source.name, destination.name),
            note: note,
            categoryId: transferCategoryType(source, destination) == null ? null : _categoryId,
          );
          if (original == null) {
            await (await ref.read(addTransferProvider.future))(transfer);
          } else {
            await (await ref.read(updateTransferProvider.future))(transfer);
          }
      }
      requestAutomationRun(ref);
      if (mounted) context.pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      showCategorySnackBar(context, transactionErrorMessage(context, error));
    }
  }

  /// Saves a scheduled (one-time or repeating) transaction and its reminder.
  /// The automation run that follows posts any occurrence already due.
  Future<void> _submitSchedule(
    Money amount,
    String? note,
    Map<String, Account> accountById,
    Map<String, Category> categoryById,
  ) async {
    final original = _schedule;
    // A transfer's description names its accounts, so it isn't kept when the
    // schedule becomes an income or expense.
    final originalSingle = original?.type == TransactionType.transfer ? null : original;
    final isTransfer = _type == TransactionType.transfer;
    final source = accountById[_fromId];
    final destination = accountById[_toId];
    final schedule = ScheduledTransaction(
      id: original?.id ?? IdGenerator.newId(),
      type: _type,
      sourceAccountId: switch (_type) {
        TransactionType.inflow => null,
        TransactionType.outflow => _accountId,
        TransactionType.transfer => _fromId,
      },
      destinationAccountId: switch (_type) {
        TransactionType.inflow => _accountId,
        TransactionType.outflow => null,
        TransactionType.transfer => _toId,
      },
      categoryId: isTransfer ? (transferCategoryType(source, destination) == null ? null : _categoryId) : _categoryId,
      description: isTransfer
          ? context.l10n.transferDescription(
              source?.name ?? context.l10n.accountFallback,
              destination?.name ?? context.l10n.accountFallback,
            )
          : _singleDescription(
              categoryById,
              original: originalSingle?.description,
              originalCategoryId: originalSingle?.categoryId,
            ),
      amount: amount,
      note: note,
      postingCycle: _cycle,
      semiMonthlyDays: _cycle == Frequency.semiMonthly ? _semiMonthlyDays : null,
      startAt: _occurredAt,
      endDate: _cycle == null ? null : _endDate,
    );
    try {
      if (original == null) {
        await (await ref.read(addScheduledTransactionProvider.future))(schedule);
      } else {
        await (await ref.read(updateScheduledTransactionProvider.future))(schedule);
      }
      await ref.read(setReminderProvider)(ReminderType.scheduledTransaction, schedule.id, _reminder.timing);
      // Posts any occurrence already due.
      requestAutomationRun(ref);
      if (mounted) context.pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      showCategorySnackBar(context, transactionErrorMessage(context, error));
    }
  }

  Future<void> _pickCycle() async {
    final picked = await showModalBottomSheet<_CycleChoice>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _CycleSheet(selected: _cycle),
    );
    if (picked != null) setState(() => _cycle = picked.cycle);
  }

  @override
  Widget build(BuildContext context) {
    final currency = ref.watch(currencyProvider).value;
    final accounts = ref.watch(accountsProvider);
    final categories = ref.watch(categoriesProvider);
    final scanAvailable = ref.watch(receiptScanAvailableProvider);
    final accountById = {for (final account in accounts.value ?? const <Account>[]) account.id: account};
    final categoryById = {for (final category in categories.value ?? const <Category>[]) category.id: category};

    final Widget body;
    if (accounts.hasError || categories.hasError) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Text(
            context.l10n.accountsAndCategoriesLoadFailed,
            textAlign: TextAlign.center,
            style: context.textStyles.bodyLarge!.copyWith(color: context.colors.onSurface),
          ),
        ),
      );
    } else if (currency == null || !accounts.hasValue || !categories.hasValue) {
      body = Center(child: CircularProgressIndicator(color: context.accent));
    } else {
      body = Form(key: _formKey, child: _buildFields(currency, accounts.requireValue, categories.requireValue));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _schedule != null
              ? context.l10n.editScheduledTransaction
              : (_isEditing
                    ? context.l10n.editTransaction
                    : (_isScheduled ? context.l10n.newScheduledTransaction : context.l10n.newTransaction)),
        ),
        actions: [
          if (!_isEditing)
            IconButton(
              tooltip: scanAvailable ? context.l10n.scanReceipt : context.l10n.scanReceiptOffline,
              onPressed: scanAvailable && !_saving ? _scanReceipt : null,
              icon: const Icon(Symbols.photo_camera_rounded),
            ),
        ],
      ),
      body: ResponsiveCenter(child: body),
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
                      onPressed: _saving ? null : () => context.pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: context.accentForeground,
                        side: BorderSide(color: context.accentForeground),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.0)),
                        textStyle: context.textStyles.bodyLarge!.copyWith(fontWeight: FontWeight.w500),
                      ),
                      child: Text(context.l10n.commonCancel),
                    ),
                  ),
                ),
                const SizedBox(width: 16.0),
                Expanded(
                  child: AppButton(
                    label: _isEditing
                        ? context.l10n.commonSave
                        : (_isScheduled ? context.l10n.schedule : context.l10n.commonAdd),
                    isLoading: _saving,
                    onPressed: currency == null ? null : () => _submit(currency, accountById, categoryById),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFields(Currency currency, List<Account> accounts, List<Category> categories) {
    const gap = SizedBox(height: 24.0);
    final isTransfer = _type == TransactionType.transfer;

    return ListView(
      padding: const EdgeInsets.all(24.0),
      children: [
        if (_isOpeningBalance)
          _OpeningBalanceNote(isInflow: _type == TransactionType.inflow)
        else
          _TypeSelector(
            value: _type,
            isEnabled: _segmentEnabled,
            onChanged: _saving ? null : (type) => setState(() => _type = type),
          ),
        gap,
        Row(
          // Bottom-aligned so the label-less repeat button lines up with the
          // pickers' fields.
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              flex: 3,
              child: PickerField(
                label: context.l10n.dateLabel,
                icon: Symbols.calendar_today_rounded,
                text: DateFormat.yMMMd().format(_occurredAt),
                onTap: _saving ? null : _pickDate,
              ),
            ),
            const SizedBox(width: 16.0),
            Expanded(
              flex: 2,
              child: PickerField(
                label: context.l10n.timeLabel,
                icon: Symbols.schedule_rounded,
                text: DateFormat.jm().format(_occurredAt),
                onTap: _saving ? null : _pickTime,
              ),
            ),
            if (_canSchedule) ...[
              const SizedBox(width: 8.0),
              _RepeatButton(cycle: _cycle, onPressed: _saving ? null : _pickCycle),
            ],
          ],
        ),
        if (_isScheduled) ...[const SizedBox(height: 8.0), _ScheduleNote(cycle: _cycle, at: _occurredAt)],
        if (_cycle != null) ..._recurrenceFields(),
        gap,
        if (isTransfer) ..._transferFields(accounts, categories) else ..._singleFields(accounts, categories),
        gap,
        AppTextField(
          controller: _amount,
          label: context.l10n.amountLabel,
          hint: 'e.g. 1,500.00',
          leadingIcon: Symbols.payments_rounded,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.next,
          validator: (value) => _validateAmount(value, currency),
        ),
        gap,
        FieldLabel(context.l10n.noteOptional),
        LeadingIconField(
          icon: Symbols.notes_rounded,
          child: TextFormField(
            controller: _note,
            minLines: 2,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            onTapOutside: unfocusOnTapOutside,
            style: context.textStyles.bodyLarge!.copyWith(color: context.colors.onSurface),
            cursorColor: context.accent,
            decoration: fieldDecoration(context, icon: Symbols.notes_rounded, hint: context.l10n.noteHint),
          ),
        ),
        if (_isScheduled) ...[
          gap,
          ReminderSection(
            value: _reminder,
            description: context.l10n.reminderBeforePosts,
            onChanged: _saving ? null : (value) => setState(() => _reminder = value),
          ),
        ],
      ],
    );
  }

  String _ordinal(int day) => ordinal(context, day);

  /// Semi-monthly days (same presets as loans and goals) and the optional
  /// end date of a repeating entry.
  List<Widget> _recurrenceFields() {
    final firstDays = [for (var day = 1; day <= 30; day++) day];
    final secondDays = [for (var day = (_customFirstDay ?? 1) + 1; day <= 31; day++) day];
    return [
      if (_cycle == Frequency.semiMonthly) ...[
        const SizedBox(height: 24.0),
        FieldLabel(context.l10n.postingDays),
        for (final preset in _SemiMonthlyPreset.values) ...[
          RadioCard(
            title: preset.label(context.l10n),
            selected: _semiMonthlyPreset == preset,
            onTap: _saving ? null : () => setState(() => _semiMonthlyPreset = preset),
          ),
          const SizedBox(height: 8.0),
        ],
        if (_semiMonthlyPreset == _SemiMonthlyPreset.custom) ...[
          const SizedBox(height: 8.0),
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
      const SizedBox(height: 24.0),
      DateField(
        label: context.l10n.endsOnOptional,
        value: _endDate,
        hint: context.l10n.endsOnHint,
        onChanged: (date) => setState(() => _endDate = date),
        onCleared: () => setState(() => _endDate = null),
        validator: (_) {
          final end = _endDate;
          if (end == null) return null;
          final start = DateTime(_occurredAt.year, _occurredAt.month, _occurredAt.day);
          return DateTime(end.year, end.month, end.day).isBefore(start) ? context.l10n.endsOnAfterStart : null;
        },
      ),
    ];
  }

  /// Income and expense: account + category side by side. There's no
  /// description field: the category's name is the description.
  List<Widget> _singleFields(List<Account> accounts, List<Category> categories) {
    final isInflow = _type == TransactionType.inflow;
    final categoryType = isInflow ? CategoryType.income : CategoryType.expense;
    final accountChoices = _accountChoices(accounts, _type);
    final categoryChoices = _categoryChoices(categories, categoryType);

    final Widget accountField;
    if (_isOpeningBalance) {
      final account = accounts.where((account) => account.id == _accountId).firstOrNull;
      accountField = PickerField(
        label: context.l10n.accountLabel,
        icon: Symbols.lock_rounded,
        text: account?.name ?? context.l10n.unknownAccount,
        onTap: null,
      );
    } else {
      accountField = _AccountDropdown(
        label: context.l10n.accountLabel,
        value: _accountId,
        choices: accountChoices,
        emptyMessage: isInflow ? context.l10n.addInflowAccountFirst : context.l10n.addOutflowAccountFirst,
        onChanged: _saving ? null : (value) => setState(() => _accountId = value),
      );
    }

    return [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: accountField),
          if (!_isOpeningBalance) ...[
            const SizedBox(width: 16.0),
            Expanded(
              child: _CategoryDropdown(
                value: _categoryId,
                type: categoryType,
                choices: categoryChoices,
                onChanged: _saving ? null : (value) => setState(() => _categoryId = value),
              ),
            ),
          ],
        ],
      ),
    ];
  }

  /// Transfer: From + To side by side, then a category only when the money
  /// crosses the budget boundary.
  List<Widget> _transferFields(List<Account> accounts, List<Category> categories) {
    final accountById = {for (final account in accounts) account.id: account};
    final fromChoices = _accountChoices(accounts, TransactionType.transfer);
    final toChoices = _accountChoices(accounts, TransactionType.transfer, exclude: _fromId);
    final source = fromChoices.any((account) => account.id == _fromId) ? accountById[_fromId] : null;
    final destination = toChoices.any((account) => account.id == _toId) ? accountById[_toId] : null;
    final categoryType = transferCategoryType(source, destination);

    return [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _AccountDropdown(
              label: context.l10n.fromLabel,
              value: _fromId,
              choices: fromChoices,
              emptyMessage: context.l10n.addAccountFirst,
              onChanged: _saving ? null : (value) => setState(() => _fromId = value),
            ),
          ),
          const SizedBox(width: 16.0),
          Expanded(
            child: _AccountDropdown(
              label: context.l10n.toLabel,
              value: _toId,
              choices: toChoices,
              emptyMessage: context.l10n.addAnotherAccount,
              onChanged: _saving ? null : (value) => setState(() => _toId = value),
            ),
          ),
        ],
      ),
      if (categoryType != null) ...[
        const SizedBox(height: 24.0),
        _CategoryDropdown(
          value: _categoryId,
          type: categoryType,
          choices: _categoryChoices(categories, categoryType),
          onChanged: _saving ? null : (value) => setState(() => _categoryId = value),
        ),
        const SizedBox(height: 8.0),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Symbols.info_rounded, size: 18.0, color: context.muted),
            const SizedBox(width: 8.0),
            Expanded(
              child: Text(
                categoryType == CategoryType.expense
                    ? context.l10n.leavingBudgetNeedsCategory
                    : context.l10n.enteringBudgetNeedsCategory,
                style: context.textStyles.bodySmall!.copyWith(color: context.muted),
              ),
            ),
          ],
        ),
      ],
    ];
  }
}

/// The bottom sheet's answer; [cycle] null means "Doesn't repeat".
final class _CycleChoice {
  const _CycleChoice(this.cycle);

  final Frequency? cycle;
}

/// The square button beside the date and time pickers that picks a posting
/// cycle. Filled while the entry repeats.
class _RepeatButton extends StatelessWidget {
  const _RepeatButton({required this.cycle, required this.onPressed});

  final Frequency? cycle;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final active = cycle != null;
    return Tooltip(
      message: active ? context.l10n.repeatsCycle(cycle!.l10nLabel(context).toLowerCase()) : context.l10n.repeat,
      child: Material(
        color: active ? context.primaryButton : context.fieldFill,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kFieldRadius)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox.square(
            dimension: 56.0,
            child: Icon(
              Symbols.event_repeat_rounded,
              fill: active ? 1.0 : 0.0,
              color: active ? context.onPrimaryButton : context.muted,
            ),
          ),
        ),
      ),
    );
  }
}

/// Explains what saving will do with a scheduled entry.
class _ScheduleNote extends StatelessWidget {
  const _ScheduleNote({required this.cycle, required this.at});

  final Frequency? cycle;
  final DateTime at;

  @override
  Widget build(BuildContext context) {
    final date = '${DateFormat.yMMMd().format(at)}, ${DateFormat.jm().format(at)}';
    final cycle = this.cycle;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Symbols.info_rounded, size: 18.0, color: context.muted),
        const SizedBox(width: 8.0),
        Expanded(
          child: Text(
            cycle == null
                ? context.l10n.scheduledOnce(date)
                : context.l10n.scheduledRepeats(cycle.l10nLabel(context).toLowerCase(), date),
            style: context.textStyles.bodySmall!.copyWith(color: context.muted),
          ),
        ),
      ],
    );
  }
}

/// Lists "Doesn't repeat" and every posting cycle.
class _CycleSheet extends StatelessWidget {
  const _CycleSheet({required this.selected});

  final Frequency? selected;

  @override
  Widget build(BuildContext context) {
    final options = <Frequency?>[null, ...Frequency.values.where(Frequency.postingCycles.contains)];
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(24.0, 0.0, 24.0, 24.0),
          children: [
            SectionTitle(context.l10n.repeat),
            const SizedBox(height: 16.0),
            for (final cycle in options) ...[
              RadioCard(
                title: cycle?.l10nLabel(context) ?? context.l10n.doesntRepeat,
                description: cycle == null ? context.l10n.recordedOnce : null,
                selected: cycle == selected,
                onTap: () => Navigator.of(context).pop(_CycleChoice(cycle)),
              ),
              const SizedBox(height: 8.0),
            ],
          ],
        ),
      ),
    );
  }
}

/// The Income / Expense / Transfer segmented buttons (inflow / outflow /
/// transfer in the domain).
class _TypeSelector extends StatelessWidget {
  const _TypeSelector({required this.value, required this.isEnabled, required this.onChanged});

  final TransactionType value;
  final bool Function(TransactionType type) isEnabled;
  final ValueChanged<TransactionType>? onChanged;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<TransactionType>(
        showSelectedIcon: false,
        segments: [
          for (final (type, icon) in const [
            (TransactionType.inflow, Symbols.south_west_rounded),
            (TransactionType.outflow, Symbols.north_east_rounded),
            (TransactionType.transfer, Symbols.swap_horiz_rounded),
          ])
            ButtonSegment(
              value: type,
              label: Text(type.l10nLabel(context), maxLines: 1, overflow: TextOverflow.ellipsis, softWrap: false),
              icon: Icon(icon),
              enabled: isEnabled(type),
            ),
        ],
        selected: {value},
        onSelectionChanged: onChanged == null ? null : (selection) => onChanged(selection.single),
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size.fromHeight(48.0)),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(kFieldRadius))),
          side: const WidgetStatePropertyAll(BorderSide.none),
          textStyle: WidgetStatePropertyAll(context.textStyles.bodyMedium!.copyWith(fontWeight: FontWeight.w500)),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected) ? context.primaryButton : context.fieldFill,
          ),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return context.onPrimaryButton;
            if (states.contains(WidgetState.disabled)) return context.muted.withValues(alpha: 0.5);
            return context.colors.onSurface;
          }),
          iconColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return context.onPrimaryButton;
            if (states.contains(WidgetState.disabled)) return context.muted.withValues(alpha: 0.5);
            return context.muted;
          }),
        ),
      ),
    );
  }
}

/// Shown instead of the type buttons when editing a starting balance.
class _OpeningBalanceNote extends StatelessWidget {
  const _OpeningBalanceNote({required this.isInflow});

  final bool isInflow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: context.accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(kFieldRadius),
      ),
      child: Row(
        children: [
          Icon(Symbols.flag_rounded, color: context.accentForeground),
          const SizedBox(width: 12.0),
          Expanded(
            child: Text(
              isInflow ? context.l10n.startingBalanceNoteInflow : context.l10n.startingBalanceNoteOutflow,
              style: context.textStyles.bodySmall!.copyWith(color: context.colors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountDropdown extends StatelessWidget {
  const _AccountDropdown({
    required this.label,
    required this.value,
    required this.choices,
    required this.emptyMessage,
    required this.onChanged,
  });

  final String label;
  final String? value;
  final List<Account> choices;
  final String emptyMessage;
  final ValueChanged<String?>? onChanged;

  @override
  Widget build(BuildContext context) {
    if (choices.isEmpty) {
      return _EmptyChoice(
        label: label,
        message: emptyMessage,
        actionLabel: context.l10n.addAccount,
        onAction: () => context.pushNamed('new-account'),
        error: context.l10n.pickAnAccount,
      );
    }
    final byId = {for (final account in choices) account.id: account};
    return LabeledDropdown<String>(
      label: label,
      value: byId.containsKey(value) ? value : null,
      items: byId.keys.toList(),
      labelOf: (id) => byId[id]!.isClosed ? context.l10n.closedSuffix(byId[id]!.name) : byId[id]!.name,
      hint: context.l10n.selectHint,
      onChanged: onChanged,
      validator: (value) => value == null ? context.l10n.pickAnAccount : null,
    );
  }
}

class _CategoryDropdown extends StatelessWidget {
  const _CategoryDropdown({required this.value, required this.type, required this.choices, required this.onChanged});

  final String? value;
  final CategoryType type;
  final List<Category> choices;
  final ValueChanged<String?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final income = type == CategoryType.income;
    if (choices.isEmpty) {
      return _EmptyChoice(
        label: context.l10n.categoryLabel,
        message: income ? context.l10n.addIncomeCategoryFirst : context.l10n.addExpenseCategoryFirst,
        actionLabel: context.l10n.addCategory,
        onAction: () => context.pushNamed('new-category', queryParameters: {'type': type.name}),
        error: context.l10n.pickACategory,
      );
    }
    final byId = {for (final category in choices) category.id: category};
    return LabeledDropdown<String>(
      label: context.l10n.categoryLabel,
      value: byId.containsKey(value) ? value : null,
      items: byId.keys.toList(),
      labelOf: (id) => byId[id]!.isHidden ? context.l10n.hiddenSuffix(byId[id]!.name) : byId[id]!.name,
      hint: context.l10n.selectHint,
      onChanged: onChanged,
      validator: (value) =>
          value == null ? (income ? context.l10n.pickIncomeCategory : context.l10n.pickExpenseCategory) : null,
    );
  }
}

/// Stands in for a dropdown with nothing to pick: explains why, links to
/// where the user can add one, and blocks saving.
class _EmptyChoice extends StatelessWidget {
  const _EmptyChoice({
    required this.label,
    required this.message,
    required this.actionLabel,
    required this.onAction,
    required this.error,
  });

  final String label;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;
  final String error;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label),
        Text(message, style: context.textStyles.bodySmall!.copyWith(color: context.muted)),
        AppTextButton(onPressed: onAction, icon: Symbols.add_circle_rounded, label: actionLabel, highlighted: true),
        FormField<void>(
          validator: (_) => error,
          builder: (state) => state.hasError
              ? Text(state.errorText!, style: context.textStyles.bodySmall!.copyWith(color: context.colors.error))
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// The edit route: loads the transaction (or the transfer it belongs to) by
/// id, then shows [TransactionForm].
class EditTransactionLoader extends ConsumerWidget {
  const EditTransactionLoader({super.key, required this.transactionId});

  final String transactionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncEntityScaffold<TransactionEntry>(
      value: ref.watch(transactionEntryProvider(transactionId)),
      title: context.l10n.editTransaction,
      notFoundMessage: context.l10n.errorTransactionNotFound,
      builder: (entry) => TransactionForm(entry),
    );
  }
}
