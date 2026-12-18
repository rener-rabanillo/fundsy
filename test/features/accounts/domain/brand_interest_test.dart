import 'package:flutter_test/flutter_test.dart';
import 'package:money2/money2.dart';
import 'package:fundsy/core/domain/app_icons.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/features/accounts/domain/brand_interest.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/categories/domain/default_categories.dart';

import '../../../helpers/fixtures.dart';

void main() {
  final start = DateTime(2026, 12, 18);

  test('every preset belongs to a brand logo', () {
    for (final icon in AppIcons.brands) {
      BrandInterest.of(icon.key); // no throw
    }
    expect(BrandInterest.of('acc_bank'), isNull);
    expect(BrandInterest.of(null), isNull);
    expect(BrandInterest.of('brand_unionbank'), isNull, reason: 'no published rate: no preset');
    expect(BrandInterest.of('brand_gcash'), isA<BrandNoInterest>());
  });

  test('a preset becomes the interest details: 20% tax, actual/365, Earned Interest', () {
    final bdo = BrandInterest.of('brand_bdo')! as BrandEarnsInterest;

    final interest = bdo.toEarnedInterest(currency, startDate: start);

    expect(interest.annualInterestRate, Fixed.parse('0.0625'));
    expect(interest.withholdingTax, Fixed.parse('20'));
    expect(interest.requiredDailyBalance, php(500000));
    expect(interest.dayCountConvention, DayCountConvention.actual365);
    expect(interest.payoutCycle, Frequency.monthly);
    expect(interest.startDate, start);
    expect(interest.categoryId, DefaultCategory.earnedInterestId);
    expect(interest.isEnabled, isTrue);
    expect((BrandInterest.of('brand_maya')! as BrandEarnsInterest).payoutCycle, Frequency.daily);
    final mari = BrandInterest.of('brand_maribank')! as BrandEarnsInterest;
    expect((mari.annualRate, mari.payoutCycle), (Fixed.parse('3.25'), Frequency.daily));
    final tonik = BrandInterest.of('brand_tonik')! as BrandEarnsInterest;
    expect(
      (tonik.annualRate, tonik.payoutCycle, tonik.requiredDailyBalance),
      (Fixed.parse('0.1'), Frequency.monthly, 0),
    );
  });

  test('matches tells the preset from details the user typed', () {
    final bdo = BrandInterest.of('brand_bdo')! as BrandEarnsInterest;
    final preset = bdo.toEarnedInterest(currency, startDate: start, categoryId: 'other');

    expect(bdo.matches(preset), isTrue, reason: 'start date and category aside');
    expect(bdo.matches(preset.copyWith(isEnabled: false)), isFalse);
    expect(bdo.matches(null), isFalse);
    final custom = EarnedInterest(
      annualInterestRate: Fixed.parse('1'),
      withholdingTax: Fixed.parse('20'),
      requiredDailyBalance: php(500000),
      dayCountConvention: DayCountConvention.actual365,
      payoutCycle: Frequency.monthly,
      startDate: start,
      categoryId: DefaultCategory.earnedInterestId,
    );
    expect(bdo.matches(custom), isFalse);

    const gcash = BrandNoInterest();
    expect(gcash.matches(null), isTrue);
    expect(gcash.matches(preset.copyWith(isEnabled: false)), isTrue);
    expect(gcash.matches(preset), isFalse);
  });
}
