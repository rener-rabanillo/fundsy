import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/app/background/automation_controller.dart';
import 'package:fundsy/app/themes/app_colors.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/core/domain/id_generator.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/core/widgets/app_button.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/app_text_field.dart';
import 'package:fundsy/core/widgets/async_entity_scaffold.dart';
import 'package:fundsy/features/accounts/presentation/widgets/account_form_fields.dart';
import 'package:fundsy/features/categories/presentation/widgets/category_dialogs.dart';
import 'package:fundsy/features/categories/presentation/widgets/icon_color_pickers.dart';
import 'package:fundsy/l10n/formatters.dart';
import 'package:fundsy/features/goals/domain/entities/goal.dart';
import 'package:fundsy/features/goals/presentation/providers/goal_providers.dart';
import 'package:fundsy/features/plan/presentation/widgets/fund_sheet.dart';
import 'package:fundsy/features/reminders/domain/entities/reminder.dart';
import 'package:fundsy/features/reminders/presentation/providers/reminder_providers.dart';
import 'package:fundsy/features/reminders/presentation/widgets/reminder_section.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/l10n/enum_labels.dart';
import 'package:fundsy/core/widgets/responsive_layout.dart';

/// The goal types offered in step 1, with their card copy.
List<({GoalType type, IconData icon, String description})> _typeOptions(AppLocalizations l10n) => [
  (type: GoalType.variable, icon: Symbols.savings_rounded, description: l10n.goalVariableDescription),
  (type: GoalType.fixed, icon: Symbols.event_repeat_rounded, description: l10n.goalFixedDescription),
];

/// Same presets as a loan's semi-monthly payment days.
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

/// Creates a goal when [goal] is null, otherwise edits it.
///
/// Creating takes two steps: pick Variable or Fixed, then fill in the
/// details. Editing skips the first step and keeps the goal's type.
class GoalForm extends ConsumerStatefulWidget {
  const GoalForm(this.goal, {super.key});

  final Goal? goal;

  @override
  ConsumerState<GoalForm> createState() => _GoalFormState();
}

class _GoalFormState extends ConsumerState<GoalForm> {
  final _formKey = GlobalKey<FormState>();
  late final Goal? _existing = widget.goal;
  late int _step = _existing == null ? 0 : 1;
  late GoalType _type = _existing?.type ?? GoalType.variable;
  bool _saving = false;

  late final _name = TextEditingController(text: _existing?.name);
  late String? _icon = _existing?.icon;
  late Color _color = _existing?.color ?? AppColors.primary;
  bool _showIconError = false;
  late final _target = TextEditingController(text: _existing == null ? null : _moneyText(_existing.targetAmount));

  // Fixed goals.
  late DateTime? _startDate = _existing?.schedule?.initialDate ?? DateTime.now();
  late final _term = TextEditingController(text: _existing?.schedule?.termInMonths.toString());
  late Frequency? _period = _existing?.schedule?.contributionPeriod;
  late _SemiMonthlyPreset _semiMonthlyPreset = _existing?.schedule?.semiMonthlyDays == null
      ? _SemiMonthlyPreset.firstAndFifteenth
      : _SemiMonthlyPreset.of(_existing!.schedule!.semiMonthlyDays);
  late int? _customFirstDay = _existing?.schedule?.semiMonthlyDays?.first;
  late int? _customSecondDay = _existing?.schedule?.semiMonthlyDays?.second;

  /// Funding-date reminder (fixed goals only: variable goals have no dates).
  ReminderDraft _reminder = ReminderDraft();

  bool get _isEditing => _existing != null;

  @override
  void initState() {
    super.initState();
    final existing = _existing;
    if (existing != null) {
      ref.read(reminderProvider((ReminderType.goalFunding, existing.id)).future).then((reminder) {
        if (mounted && reminder != null) setState(() => _reminder = ReminderDraft.of(reminder));
      }, onError: (_) {});
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    _term.dispose();
    super.dispose();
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

  String _ordinal(int day) => ordinal(context, day);

  SemiMonthlyDays? get _semiMonthlyDays =>
      _semiMonthlyPreset.days ??
      (_customFirstDay != null && _customSecondDay != null
          ? SemiMonthlyDays(_customFirstDay!, _customSecondDay!)
          : null);

  void _back() {
    if (!_isEditing && _step == 1) {
      setState(() => _step = 0);
    } else {
      context.pop();
    }
  }

  Future<void> _pickIcon() async {
    final icon = await showIconPicker(context, selected: _icon, color: _color);
    if (icon != null) {
      setState(() {
        _icon = icon;
        _showIconError = false;
      });
    }
  }

  Future<void> _pickColor() async {
    final color = await showColorPickerDialog(context, _color);
    if (color != null) setState(() => _color = color);
  }

  Future<void> _submit(Currency currency) async {
    FocusScope.of(context).unfocus();
    final valid = _formKey.currentState!.validate();
    setState(() => _showIconError = _icon == null);
    if (!valid || _icon == null) return;

    final existing = _existing;
    final goal = Goal(
      id: existing?.id ?? IdGenerator.newId(),
      name: _name.text.trim(),
      icon: _icon!,
      color: _color,
      targetAmount: _parseMoney(_target.text, currency)!,
      amountFunded: existing?.amountFunded ?? Money.fromIntWithCurrency(0, currency),
      achievedAt: existing?.achievedAt,
      schedule: _type == GoalType.fixed
          ? GoalSchedule(
              initialDate: _startDate!,
              contributionPeriod: _period!,
              termInMonths: int.parse(_term.text.trim()),
              semiMonthlyDays: _period == Frequency.semiMonthly ? _semiMonthlyDays : null,
            )
          : null,
    );

    setState(() => _saving = true);
    try {
      if (existing != null) {
        await (await ref.read(updateGoalProvider.future))(goal);
      } else {
        await (await ref.read(addGoalProvider.future))(goal);
      }
      await ref.read(setReminderProvider)(
        ReminderType.goalFunding,
        goal.id,
        goal.type == GoalType.fixed ? _reminder.timing : null,
      );
      requestAutomationRun(ref);
      if (mounted) context.pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      showCategorySnackBar(context, planErrorMessage(context, error));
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
          title: Text(_isEditing ? context.l10n.editGoal : context.l10n.newGoal),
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
    return ListView(
      padding: const EdgeInsets.all(24.0),
      children: [
        _stepHeader(context.l10n.stepOneOfTwo, context.l10n.goalTypeQuestion),
        for (final option in _typeOptions(context.l10n)) ...[
          RadioCard(
            title: option.type.l10nLabel(context),
            description: option.description,
            icon: option.icon,
            selected: _type == option.type,
            onTap: () => setState(() => _type = option.type),
          ),
          const SizedBox(height: 8.0),
        ],
      ],
    );
  }

  Widget _buildDetailsStep(Currency currency) {
    const gap = SizedBox(height: 24.0);

    return ListView(
      padding: const EdgeInsets.all(24.0),
      children: [
        _stepHeader(
          _isEditing ? context.l10n.goalTypeGoal(_type.l10nLabel(context)) : context.l10n.stepTwoOfTwo,
          _isEditing ? context.l10n.goalDetails : context.l10n.goalTypeGoalDetails(_type.l10nLabel(context)),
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
                hint: context.l10n.goalNameHint,
                leadingIcon: Symbols.label_rounded,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validator: (value) => (value ?? '').trim().isEmpty ? context.l10n.goalNameRequired : null,
              ),
            ),
          ],
        ),
        if (_showIconError) ...[
          const SizedBox(height: 8.0),
          Text(context.l10n.chooseAnIcon, style: context.textStyles.bodySmall!.copyWith(color: context.colors.error)),
        ],
        gap,
        FieldLabel(context.l10n.commonColor),
        ColorPickerField(color: _color, onPressed: _saving ? null : _pickColor),
        gap,
        AppTextField(
          controller: _target,
          label: context.l10n.targetAmount,
          hint: 'e.g. 10,000.00',
          leadingIcon: Symbols.flag_rounded,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: _type == GoalType.fixed ? TextInputAction.next : TextInputAction.done,
          validator: (value) {
            if ((value ?? '').trim().isEmpty) return context.l10n.targetAmountRequired;
            final amount = _parseMoney(value!, currency);
            if (amount == null) return context.l10n.validationValidAmount;
            if (!amount.isPositive) return context.l10n.validationGreaterThanZero;
            return null;
          },
        ),
        if (_type == GoalType.fixed) ..._fixedFields(),
      ],
    );
  }

  List<Widget> _fixedFields() {
    const gap = SizedBox(height: 24.0);
    final firstDays = [for (var day = 1; day <= 30; day++) day];
    final secondDays = [for (var day = (_customFirstDay ?? 1) + 1; day <= 31; day++) day];

    return [
      gap,
      DateField(
        label: context.l10n.startDate,
        value: _startDate,
        hint: context.l10n.startDateHint,
        onChanged: (date) => setState(() => _startDate = date),
        validator: (_) => _startDate == null ? context.l10n.startDateRequired : null,
      ),
      gap,
      AppTextField(
        controller: _term,
        label: context.l10n.goalTermMonths,
        hint: 'e.g. 12',
        leadingIcon: Symbols.date_range_rounded,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        validator: (value) {
          final months = int.tryParse((value ?? '').trim());
          if (months == null) return context.l10n.goalTermRequired;
          if (months <= 0) return context.l10n.loanTermMin;
          return null;
        },
      ),
      gap,
      LabeledDropdown<Frequency>(
        label: context.l10n.contributionPeriod,
        value: _period,
        items: Frequency.values.where(Frequency.paymentCycles.contains).toList(),
        labelOf: (frequency) => frequency.l10nLabel(context),
        icon: Symbols.event_repeat_rounded,
        hint: context.l10n.contributionPeriodHint,
        onChanged: _saving ? null : (value) => setState(() => _period = value),
        validator: (value) => value == null ? context.l10n.contributionPeriodRequired : null,
      ),
      if (_period == Frequency.semiMonthly) ...[
        gap,
        FieldLabel(context.l10n.contributionDays),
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
      ReminderSection(
        value: _reminder,
        description: context.l10n.reminderEachContribution,
        onChanged: _saving ? null : (value) => setState(() => _reminder = value),
      ),
    ];
  }
}

/// The edit route: loads the goal by id, then shows [GoalForm].
class EditGoalLoader extends ConsumerWidget {
  const EditGoalLoader({super.key, required this.goalId});

  final String goalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncEntityScaffold<Goal>(
      value: ref.watch(goalProvider(goalId)),
      title: context.l10n.editGoal,
      notFoundMessage: context.l10n.errorGoalNotFound,
      builder: GoalForm.new,
    );
  }
}
