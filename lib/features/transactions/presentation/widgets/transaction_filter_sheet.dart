import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fundsy/core/widgets/app_button.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/accounts/presentation/providers/account_provider.dart';
import 'package:fundsy/features/accounts/presentation/widgets/account_form_fields.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/transactions/domain/entities/transaction_entry.dart';
import 'package:fundsy/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:fundsy/features/transactions/presentation/widgets/transaction_widgets.dart';
import 'package:fundsy/l10n/l10n.dart';
import 'package:fundsy/l10n/enum_labels.dart';

/// Opens the filter sheet for the Transactions tab. Changes apply on
/// "Apply"; "Reset" clears every filter.
Future<void> showTransactionFilterSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.0))),
    builder: (context) => const _FilterSheet(),
  );
}

class _FilterSheet extends ConsumerStatefulWidget {
  const _FilterSheet();

  @override
  ConsumerState<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<_FilterSheet> {
  late final TransactionFilter _initial = ref.read(transactionFilterProvider);
  late TransactionType? _type = _initial.type;
  late String? _accountId = _initial.accountId;
  late String? _categoryId = _initial.categoryId;
  late DateTime? _startDate = _initial.startDate;
  late DateTime? _endDate = _initial.endDate;

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(1970),
      lastDate: DateTime(2100),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : DateTimeRange(start: DateTime(now.year, now.month), end: now),
      builder: (context, child) => context.pickerTheme(child),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  void _apply() {
    ref
        .read(transactionFilterProvider.notifier)
        .set(
          TransactionFilter(
            type: _type,
            accountId: _accountId,
            categoryId: _categoryId,
            startDate: _startDate,
            endDate: _endDate,
          ),
        );
    Navigator.of(context).pop();
  }

  void _reset() {
    ref.read(transactionFilterProvider.notifier).clear();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsProvider).value ?? const <Account>[];
    // Narrow the categories to the chosen type, so only sensible ones show.
    final categories = (ref.watch(categoriesProvider).value ?? const <Category>[])
        .where(
          (category) => switch (_type) {
            TransactionType.inflow => category.type == CategoryType.income,
            TransactionType.outflow => category.type == CategoryType.expense,
            TransactionType.transfer || null => true,
          },
        )
        .toList();
    final categoryById = {for (final category in categories) category.id: category};
    final accountById = {for (final account in accounts) account.id: account};
    const gap = SizedBox(height: 24.0);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24.0, 0.0, 24.0, 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.l10n.filterTransactions,
              style: context.textStyles.titleMedium!.copyWith(
                fontWeight: FontWeight.w700,
                color: context.colors.onSurface,
              ),
            ),
            gap,
            LabeledDropdown<TransactionType?>(
              label: context.l10n.typeLabel,
              value: _type,
              items: const [null, ...TransactionType.values],
              labelOf: (type) => type?.l10nLabel(context) ?? context.l10n.allTypes,
              icon: Symbols.swap_vert_rounded,
              onChanged: (value) => setState(() {
                _type = value;
                // Drop a category that no longer fits the type.
                final category = categoryById[_categoryId];
                if (category != null) {
                  final fits = switch (value) {
                    TransactionType.inflow => category.type == CategoryType.income,
                    TransactionType.outflow => category.type == CategoryType.expense,
                    _ => true,
                  };
                  if (!fits) _categoryId = null;
                }
              }),
            ),
            gap,
            LabeledDropdown<String?>(
              label: context.l10n.accountLabel,
              value: accountById.containsKey(_accountId) ? _accountId : null,
              items: [null, ...accountById.keys],
              labelOf: (id) {
                final account = accountById[id];
                if (account == null) return context.l10n.allAccounts;
                return account.isClosed ? context.l10n.accountClosedSuffix(account.name) : account.name;
              },
              icon: Symbols.account_balance_wallet_rounded,
              onChanged: (value) => setState(() => _accountId = value),
            ),
            gap,
            LabeledDropdown<String?>(
              label: context.l10n.categoryLabel,
              value: categoryById.containsKey(_categoryId) ? _categoryId : null,
              items: [null, ...categoryById.keys],
              labelOf: (id) {
                final category = categoryById[id];
                if (category == null) return context.l10n.allCategories;
                return '${category.name} · ${category.type.l10nLabel(context)}';
              },
              icon: Symbols.category_rounded,
              onChanged: (value) => setState(() => _categoryId = value),
            ),
            gap,
            PickerField(
              label: context.l10n.dateRange,
              icon: Symbols.date_range_rounded,
              text: _startDate == null && _endDate == null ? null : formatDateRange(context, _startDate, _endDate),
              hint: context.l10n.anyDate,
              onTap: _pickDates,
              clearTooltip: context.l10n.clearDates,
              onCleared: () => setState(() {
                _startDate = null;
                _endDate = null;
              }),
            ),
            const SizedBox(height: 32.0),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 52.0,
                    child: OutlinedButton(
                      onPressed: _reset,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: context.accentForeground,
                        side: BorderSide(color: context.accentForeground),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.0)),
                        textStyle: context.textStyles.bodyLarge!.copyWith(fontWeight: FontWeight.w500),
                      ),
                      child: Text(context.l10n.reset),
                    ),
                  ),
                ),
                const SizedBox(width: 16.0),
                Expanded(
                  child: AppButton(label: context.l10n.apply, onPressed: _apply),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
