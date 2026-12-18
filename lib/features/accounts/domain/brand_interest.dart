import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/categories/domain/default_categories.dart';

/// The usual savings interest of a bank or e-wallet whose logo an account
/// uses (`AppIcons.brands`), so the account form can fill it in.
///
/// These are the published regular-savings rates as of 2026-12-18 (bank and
/// e-wallet sites and Philippine rate round-ups). They change, so the user can
/// always type their own. Brands not listed here have no preset.
sealed class BrandInterest {
  const BrandInterest();

  /// The preset for an account icon key, or null when there's none.
  static BrandInterest? of(String? iconKey) => _presets[iconKey];

  /// Whether an account's saved [interest] is this preset (start date and
  /// category aside), so the form knows the user hasn't typed their own.
  bool matches(EarnedInterest? interest);

  static const Map<String, BrandInterest> _presets = {
    'brand_bdo': BrandEarnsInterest('0.0625', requiredDailyBalance: 500000),
    'brand_bpi': BrandEarnsInterest('0.0625', requiredDailyBalance: 500000),
    'brand_metrobank': BrandEarnsInterest('0.0625'),
    'brand_landbank': BrandEarnsInterest('0.125'),
    'brand_pnb': BrandEarnsInterest('0.25'),
    'brand_securitybank': BrandEarnsInterest('0.05'),
    'brand_rcbc': BrandEarnsInterest('0.125', requiredDailyBalance: 2500000),
    'brand_maya': BrandEarnsInterest('3.0', payoutCycle: Frequency.daily),
    'brand_gotyme': BrandEarnsInterest('3.0', payoutCycle: Frequency.daily),
    'brand_cimb': BrandEarnsInterest('2.3', payoutCycle: Frequency.daily),
    // Given by the user (2026-12-18).
    'brand_maribank': BrandEarnsInterest('3.25', payoutCycle: Frequency.daily),
    // tonikbank.com/deposit-interest-rates (Tonik Account, end-of-day balance) and its FAQ: accrued daily, credited
    // monthly (2026-12-18).
    'brand_tonik': BrandEarnsInterest('0.1'),
    'brand_gcash': BrandNoInterest(),
  };
}

/// A savings account that earns interest: [rate] percent a year, before the
/// 20% final tax, on days the balance is at least [requiredDailyBalance]
/// (minor units of the app's currency), paid every [payoutCycle].
final class BrandEarnsInterest extends BrandInterest {
  const BrandEarnsInterest(this.rate, {this.requiredDailyBalance = 0, this.payoutCycle = Frequency.monthly});

  /// Percent per annum, as decimal text.
  final String rate;
  final int requiredDailyBalance;
  final Frequency payoutCycle;

  /// The 20% final tax on Philippine deposit interest.
  static const String withholdingTax = '20';
  static const DayCountConvention dayCount = DayCountConvention.actual365;

  Fixed get annualRate => Fixed.parse(rate);

  /// The interest details, paid from [startDate] into [categoryId] (Earned
  /// Interest by default).
  EarnedInterest toEarnedInterest(Currency currency, {required DateTime startDate, String? categoryId}) {
    return EarnedInterest(
      annualInterestRate: annualRate,
      withholdingTax: Fixed.parse(withholdingTax),
      requiredDailyBalance: Money.fromIntWithCurrency(requiredDailyBalance, currency),
      dayCountConvention: dayCount,
      payoutCycle: payoutCycle,
      startDate: startDate,
      categoryId: categoryId ?? DefaultCategory.earnedInterestId,
    );
  }

  @override
  bool matches(EarnedInterest? interest) =>
      interest != null &&
      interest.isEnabled &&
      interest.annualInterestRate == annualRate &&
      interest.withholdingTax == Fixed.parse(withholdingTax) &&
      interest.requiredDailyBalance.minorUnits.toInt() == requiredDailyBalance &&
      interest.dayCountConvention == dayCount &&
      interest.payoutCycle == payoutCycle;
}

/// A wallet that doesn't pay interest (GCash's main wallet).
final class BrandNoInterest extends BrandInterest {
  const BrandNoInterest();

  @override
  bool matches(EarnedInterest? interest) => interest == null || !interest.isEnabled;
}
