import 'package:material_ui/material_ui.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';

/// The categories a first-time user starts with, in display order (income,
/// then expense). Their ids are fixed (UUID v5 of
/// `fundsy.default-category.<name>`, a few older ones excepted), so every
/// device creates the same rows and the server can match them by id. Each
/// uses the catalog icon (`AppIcons.categories`) and its color.
///
/// The [required] ones are protected: the app itself posts to them, so they
/// can't be deleted and their name and type can't change (their icon and color
/// can). Earned Interest gets every account's interest payout; Other Income and
/// Miscellaneous get imported statement rows without a category of their own.
/// The others are ordinary categories once created.
enum DefaultCategory {
  salary('d46416a8-4d4e-5226-9069-c2fdab96f576', CategoryType.income, 'cat_salary', Color(0xFF2E9E5B)),
  bonus('c55ed8d4-e19f-55f2-be99-a3334a1a5cc8', CategoryType.income, 'cat_bonus', Color(0xFFD9A400)),
  commission('0fb5e15c-3466-5647-a919-776ccb56845f', CategoryType.income, 'cat_commission', Color(0xFF00897B)),
  freelanceWork('413e4c1b-c7c2-5364-a300-9bd5d3f6e825', CategoryType.income, 'cat_freelance', Color(0xFF0277BD)),
  businessIncome('8d66a324-cf84-549e-b1a6-76ddb4d7a715', CategoryType.income, 'cat_business', Color(0xFF6D4C41)),
  earnedInterest('5d6b6f3b-a3b7-5d5c-96c4-4bde867d679b', CategoryType.income, 'cat_interest', Color(0xFF2E7D32)),
  investmentReturns('c9262401-f4f3-54ca-8279-5e7bc5701c7d', CategoryType.income, 'cat_investment', Color(0xFF1565C0)),
  rentalIncome('67b0df00-fc61-55ce-b3ac-f78bdad0e1d5', CategoryType.income, 'cat_rental', Color(0xFF8E5B3E)),
  allowance('4033f03f-6656-5edd-81a1-b2a5e4ba2be6', CategoryType.income, 'cat_allowance', Color(0xFF43A047)),
  remittancesReceived('131dac45-a3fa-59b3-a905-29ae915886a6', CategoryType.income, 'cat_remittance', Color(0xFF00838F)),
  pension('d6542878-d500-5438-be9a-9c1fb8709a51', CategoryType.income, 'cat_pension', Color(0xFF5D6D7E)),
  giftsReceived('a92aa7fc-8c0b-50f2-90f1-1743593bba08', CategoryType.income, 'cat_gift_received', Color(0xFFC2185B)),
  refunds('f23c6006-118e-5c98-aa68-d142ae98a1c2', CategoryType.income, 'cat_refund', Color(0xFF3949AB)),
  otherIncome('0dc0a97d-5175-51cc-94ea-1a362fd183b5', CategoryType.income, 'cat_other_income', Color(0xFF0F9D8A)),
  food('71ca7757-45ba-5670-8114-3cbbbe3a7dc4', CategoryType.expense, 'cat_food', Color(0xFFE5533D)),
  groceries('92a06dd3-bc60-5f09-88d0-ea82d1ff513d', CategoryType.expense, 'cat_groceries', Color(0xFFF08C2E)),
  transportation('a2069e00-d7c3-56b3-b2d4-a9374f631066', CategoryType.expense, 'cat_transportation', Color(0xFF2F80ED)),
  fuel('5889ad18-83e1-5742-8ea5-f94f95d74e5f', CategoryType.expense, 'cat_fuel', Color(0xFFD84315)),
  rentHousing('6dfe1151-bd0f-538c-8e2c-e98338d6d66a', CategoryType.expense, 'cat_housing', Color(0xFF00897B)),
  bills('89f9d011-7cc7-5fbf-8043-481c7a34c9e3', CategoryType.expense, 'cat_bills', Color(0xFFE53935)),
  electricity('7a7f12a9-a30d-5461-bfa7-8df57be1a08b', CategoryType.expense, 'cat_electricity', Color(0xFFF59E0B)),
  water('f6b6db41-b3c0-5ad8-9a0d-1f28fc80e635', CategoryType.expense, 'cat_water', Color(0xFF0288D1)),
  internetPhone('bb3b2d78-d285-5f85-92e5-5dc543a3862d', CategoryType.expense, 'cat_internet', Color(0xFF5E35B1)),
  mobileLoad('f612020d-dd19-5b18-9853-424f3a4f6f52', CategoryType.expense, 'cat_mobile_load', Color(0xFF7B1FA2)),
  health('86e2a1d8-5ea4-5e73-b73c-a8f9595cf381', CategoryType.expense, 'cat_health', Color(0xFFD32F2F)),
  insurance('55b18847-b5ff-5c46-ac32-0c18edbe193a', CategoryType.expense, 'cat_insurance', Color(0xFF455A64)),
  education('7afd8b44-e7da-5fc3-a65d-79b0c0941c3d', CategoryType.expense, 'cat_education', Color(0xFF3949AB)),
  kids('a73600d3-53b5-5ea3-ae95-1c589d695c18', CategoryType.expense, 'cat_kids', Color(0xFFEC407A)),
  familySupport('806c32d9-396d-5230-9e15-fe5ee3a3bcea', CategoryType.expense, 'cat_family', Color(0xFFAD1457)),
  clothing('fb35d5e8-b981-57c2-b3cc-8b1bf93f1de3', CategoryType.expense, 'cat_clothing', Color(0xFFD81B60)),
  personalCare('9ab27170-c4c3-5380-bdb3-b32164d12b20', CategoryType.expense, 'cat_personal_care', Color(0xFF8E24AA)),
  entertainment('4521b9bb-ad55-5916-905c-d983bf22f50e', CategoryType.expense, 'cat_entertainment', Color(0xFF6A1B9A)),
  subscriptions('9f0a29af-9f7c-5ee3-a45b-643f8f782590', CategoryType.expense, 'cat_subscriptions', Color(0xFFC62828)),
  shopping('8f876934-fefc-508e-a27b-1c5dfe702bfc', CategoryType.expense, 'cat_shopping', Color(0xFFF4511E)),
  travel('4ce31673-f71e-5fcb-87e7-09d8809b437a', CategoryType.expense, 'cat_travel', Color(0xFF0097A7)),
  giftsDonations('e1c9501c-3586-5692-9984-fdb367343ee4', CategoryType.expense, 'cat_donations', Color(0xFFE91E63)),
  pets('551ca72d-e31f-53fe-8678-743cfe483b8d', CategoryType.expense, 'cat_pets', Color(0xFF795548)),
  homeMaintenance(
    '6314e603-1faf-5ddb-a9e3-d5e661fccbcb',
    CategoryType.expense,
    'cat_home_maintenance',
    Color(0xFF546E7A),
  ),
  governmentContributions(
    '14147ae0-aa13-5118-bf3f-e6165805d204',
    CategoryType.expense,
    'cat_government',
    Color(0xFF1E3A8A),
  ),
  taxesFees('5e866180-2202-5f5e-8a2e-a12c58c30e2d', CategoryType.expense, 'cat_taxes', Color(0xFFB71C1C)),
  creditCardPayments(
    'ade5cccd-ffb8-5380-ac30-42e357dd1754',
    CategoryType.expense,
    'cat_card_payment',
    Color(0xFF7C3AED),
  ),
  loanPayments('86049c53-cb8b-5e2f-8c57-2e60586de656', CategoryType.expense, 'cat_loan_payment', Color(0xFF5B21B6)),
  savings('574a55e9-aa34-5047-a25c-574ed1e9bdf2', CategoryType.expense, 'cat_savings', Color(0xFFE0569B)),
  miscellaneous('2538c07f-37c0-5973-a8e4-b51b98a1c521', CategoryType.expense, 'cat_miscellaneous', Color(0xFF64748B));

  const DefaultCategory(this.id, this.type, this.icon, this.color);

  /// Bumped when the list or its icons change, so devices that seeded an
  /// older list add the new ones once (`SeedDefaultCategories`). 2 = the
  /// 2026-12-18 list with the long-shadow icons.
  static const int listVersion = 2;

  final String id;
  final CategoryType type;
  final String icon;
  final Color color;

  /// The id of the protected Earned Interest category.
  static final String earnedInterestId = earnedInterest.id;

  /// Where imported statement rows without a category go.
  static final String otherIncomeId = otherIncome.id;
  static final String miscellaneousId = miscellaneous.id;

  /// The categories the app posts to by itself. Every device keeps them
  /// (they're added whenever missing) and they can't be deleted or renamed.
  static const List<DefaultCategory> required = [earnedInterest, otherIncome, miscellaneous];

  /// True for a category that can't be deleted or renamed.
  static bool isProtected(String categoryId) => required.any((category) => category.id == categoryId);

  Category toCategory(String name) =>
      Category(id: id, type: type, name: name, icon: icon, color: color, isHidden: false);
}
