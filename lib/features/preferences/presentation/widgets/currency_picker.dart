import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/widgets/app_design.dart';
import 'package:fundsy/core/widgets/app_style.dart';
import 'package:fundsy/core/widgets/app_text_field.dart';
import 'package:fundsy/l10n/l10n.dart';

/// Every ISO 4217 currency money2 knows, sorted by name.
List<Currency> worldCurrencies() {
  final currencies = Currencies().getRegistered().where((currency) => currency.isIso).toList()
    ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  return currencies;
}

/// "PHP · Philippine Peso (₱)".
String currencyLabel(Currency currency) {
  final symbol = currency.symbol.isEmpty || currency.symbol == currency.isoCode ? '' : ' (${currency.symbol})';
  return '${currency.isoCode} · ${currency.name}$symbol';
}

/// Opens the currency list with a search field; resolves to the ISO code
/// picked, or null when dismissed.
Future<String?> showCurrencyPicker(BuildContext context, {required String selectedCode}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.card,
    builder: (context) => FractionallySizedBox(heightFactor: 0.9, child: _CurrencyPicker(selectedCode: selectedCode)),
  );
}

class _CurrencyPicker extends StatefulWidget {
  const _CurrencyPicker({required this.selectedCode});

  final String selectedCode;

  @override
  State<_CurrencyPicker> createState() => _CurrencyPickerState();
}

class _CurrencyPickerState extends State<_CurrencyPicker> {
  final _query = TextEditingController();
  late final List<Currency> _all = worldCurrencies();
  late List<Currency> _shown = _all;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _filter(String text) {
    final words = text.trim().toLowerCase().split(RegExp(r'\s+')).where((word) => word.isNotEmpty).toList();
    setState(() {
      if (words.isEmpty) {
        _shown = _all;
        return;
      }
      bool matches(Currency currency) {
        final haystack = '${currency.isoCode} ${currency.name} ${currency.country} ${currency.symbol}'.toLowerCase();
        return words.every(haystack.contains);
      }

      // Exact code matches first, then the rest by name.
      final found = _all.where(matches).toList();
      final code = text.trim().toUpperCase();
      found.sort((a, b) => (a.isoCode == code ? 0 : 1).compareTo(b.isoCode == code ? 0 : 1));
      _shown = found;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24.0, 0.0, 24.0, 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.currencyPickerTitle, style: context.headingStyle),
              const SizedBox(height: 16.0),
              TextField(
                controller: _query,
                autofocus: false,
                onChanged: _filter,
                onTapOutside: unfocusOnTapOutside,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.currencySearchHint,
                  prefixIcon: const Icon(Symbols.search_rounded),
                  filled: true,
                  fillColor: context.fieldFill,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(24.0), borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24.0),
                    borderSide: BorderSide(color: context.accent, width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16.0),
                ),
              ),
              const SizedBox(height: 8.0),
              CardLabel(l10n.currencyChangeNote, maxLines: 3),
            ],
          ),
        ),
        Expanded(
          child: _shown.isEmpty
              ? Center(
                  child: Padding(
                    padding: AppSpacing.pagePadding,
                    child: Text(
                      l10n.currencyNoResults(_query.text.trim()),
                      textAlign: TextAlign.center,
                      style: context.bodyText.copyWith(color: context.muted),
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 24.0),
                  itemCount: _shown.length,
                  itemBuilder: (context, index) {
                    final currency = _shown[index];
                    final selected = currency.isoCode == widget.selectedCode;
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 24.0),
                      selected: selected,
                      onTap: () => Navigator.of(context).pop(currency.isoCode),
                      leading: SizedBox(
                        width: 48.0,
                        child: Text(
                          currency.isoCode,
                          style: context.cardTitleStyle.copyWith(
                            color: selected ? context.accentForeground : context.colors.onSurface,
                          ),
                        ),
                      ),
                      title: CardTitle(currency.name),
                      subtitle: currency.country.isEmpty ? null : CardLabel(currency.country),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(currency.symbol, style: context.bodyText.copyWith(color: context.muted)),
                          if (selected) ...[
                            const SizedBox(width: 8.0),
                            Icon(Symbols.check_rounded, color: context.accentForeground),
                          ],
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
