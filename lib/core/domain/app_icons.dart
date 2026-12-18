import 'package:material_ui/material_ui.dart';

/// Which picker an icon belongs to.
enum AppIconGroup { category, account, goal, brand }

/// An icon a record can use, stored as its [key] on the record.
///
/// Drawn icons (`assets/icons/<key>.svg`, 48×48) carry their own colors: a
/// solid square in [color], a white symbol and a long shadow. Picking one
/// sets the record's color to [color], so the forms have no color picker.
/// Brands are bank and e-wallet logos (`assets/brands/<name>.png`, a square
/// tile); [color] is the brand's main color.
@immutable
final class AppIcon {
  const AppIcon(this.key, this.group, this.color, {this.name});

  final String key;
  final AppIconGroup group;
  final Color color;

  /// The brand's name (a proper noun, not translated); null for drawn icons.
  final String? name;

  bool get isBrand => group == AppIconGroup.brand;

  String get assetPath =>
      isBrand ? 'assets/brands/${key.substring(AppIcons.brandPrefix.length)}.png' : 'assets/icons/$key.svg';
}

/// Every icon the pickers offer. Generated with the icon art (one script draws
/// the SVGs and writes these lists), so keys and colors always match.
///
/// Older records may use a legacy icon (`assets/icons/ic_*.svg`: a white
/// symbol on a black square that the app paints in the record's color). They
/// stay bundled and keep rendering, but no picker offers them.
abstract final class AppIcons {
  static const String brandPrefix = 'brand_';

  static const List<AppIcon> categories = [
    AppIcon('cat_salary', AppIconGroup.category, Color(0xFF2E9E5B)), // Salary
    AppIcon('cat_bonus', AppIconGroup.category, Color(0xFFD9A400)), // Bonus & 13th Month
    AppIcon('cat_commission', AppIconGroup.category, Color(0xFF00897B)), // Commission
    AppIcon('cat_freelance', AppIconGroup.category, Color(0xFF0277BD)), // Freelance Work
    AppIcon('cat_business', AppIconGroup.category, Color(0xFF6D4C41)), // Business Income
    AppIcon('cat_interest', AppIconGroup.category, Color(0xFF2E7D32)), // Earned Interest
    AppIcon('cat_investment', AppIconGroup.category, Color(0xFF1565C0)), // Investment Returns
    AppIcon('cat_rental', AppIconGroup.category, Color(0xFF8E5B3E)), // Rental Income
    AppIcon('cat_allowance', AppIconGroup.category, Color(0xFF43A047)), // Allowance
    AppIcon('cat_remittance', AppIconGroup.category, Color(0xFF00838F)), // Remittances Received
    AppIcon('cat_pension', AppIconGroup.category, Color(0xFF5D6D7E)), // Pension
    AppIcon('cat_gift_received', AppIconGroup.category, Color(0xFFC2185B)), // Gifts Received
    AppIcon('cat_refund', AppIconGroup.category, Color(0xFF3949AB)), // Refunds & Reimbursements
    AppIcon('cat_other_income', AppIconGroup.category, Color(0xFF0F9D8A)), // Other Income
    AppIcon('cat_food', AppIconGroup.category, Color(0xFFE5533D)), // Food
    AppIcon('cat_groceries', AppIconGroup.category, Color(0xFFF08C2E)), // Groceries
    AppIcon('cat_transportation', AppIconGroup.category, Color(0xFF2F80ED)), // Transportation
    AppIcon('cat_fuel', AppIconGroup.category, Color(0xFFD84315)), // Fuel
    AppIcon('cat_housing', AppIconGroup.category, Color(0xFF00897B)), // Rent & Housing
    AppIcon('cat_bills', AppIconGroup.category, Color(0xFFE53935)), // Bills
    AppIcon('cat_electricity', AppIconGroup.category, Color(0xFFF59E0B)), // Electricity
    AppIcon('cat_water', AppIconGroup.category, Color(0xFF0288D1)), // Water
    AppIcon('cat_internet', AppIconGroup.category, Color(0xFF5E35B1)), // Internet & Phone
    AppIcon('cat_mobile_load', AppIconGroup.category, Color(0xFF7B1FA2)), // Mobile Load
    AppIcon('cat_health', AppIconGroup.category, Color(0xFFD32F2F)), // Health & Medical
    AppIcon('cat_insurance', AppIconGroup.category, Color(0xFF455A64)), // Insurance
    AppIcon('cat_education', AppIconGroup.category, Color(0xFF3949AB)), // Education
    AppIcon('cat_kids', AppIconGroup.category, Color(0xFFEC407A)), // Kids & Childcare
    AppIcon('cat_family', AppIconGroup.category, Color(0xFFAD1457)), // Family Support
    AppIcon('cat_clothing', AppIconGroup.category, Color(0xFFD81B60)), // Clothing
    AppIcon('cat_personal_care', AppIconGroup.category, Color(0xFF8E24AA)), // Personal Care
    AppIcon('cat_entertainment', AppIconGroup.category, Color(0xFF6A1B9A)), // Entertainment
    AppIcon('cat_subscriptions', AppIconGroup.category, Color(0xFFC62828)), // Subscriptions
    AppIcon('cat_shopping', AppIconGroup.category, Color(0xFFF4511E)), // Shopping
    AppIcon('cat_travel', AppIconGroup.category, Color(0xFF0097A7)), // Travel
    AppIcon('cat_donations', AppIconGroup.category, Color(0xFFE91E63)), // Gifts & Donations
    AppIcon('cat_pets', AppIconGroup.category, Color(0xFF795548)), // Pets
    AppIcon('cat_home_maintenance', AppIconGroup.category, Color(0xFF546E7A)), // Home Maintenance
    AppIcon('cat_government', AppIconGroup.category, Color(0xFF1E3A8A)), // Government Contributions
    AppIcon('cat_taxes', AppIconGroup.category, Color(0xFFB71C1C)), // Taxes & Fees
    AppIcon('cat_card_payment', AppIconGroup.category, Color(0xFF7C3AED)), // Credit Card Payments
    AppIcon('cat_loan_payment', AppIconGroup.category, Color(0xFF5B21B6)), // Loan Payments
    AppIcon('cat_savings', AppIconGroup.category, Color(0xFFE0569B)), // Savings & Investments
    AppIcon('cat_miscellaneous', AppIconGroup.category, Color(0xFF64748B)), // Miscellaneous
    AppIcon('cat_coffee', AppIconGroup.category, Color(0xFF6F4E37)), // Coffee
    AppIcon('cat_fitness', AppIconGroup.category, Color(0xFFEF6C00)), // Fitness
    AppIcon('cat_games', AppIconGroup.category, Color(0xFF4527A0)), // Games
    AppIcon('cat_parking', AppIconGroup.category, Color(0xFF1976D2)), // Parking & Tolls
    AppIcon('cat_laundry', AppIconGroup.category, Color(0xFF26A69A)), // Laundry
    AppIcon('cat_drinks', AppIconGroup.category, Color(0xFFAD1457)), // Drinks
  ];

  static const List<AppIcon> accounts = [
    AppIcon('acc_wallet', AppIconGroup.account, Color(0xFF8D5A3B)), // Wallet
    AppIcon('acc_cash', AppIconGroup.account, Color(0xFF2E9E5B)), // Cash
    AppIcon('acc_coins', AppIconGroup.account, Color(0xFFC99700)), // Coins
    AppIcon('acc_piggy_bank', AppIconGroup.account, Color(0xFFE0569B)), // Piggy Bank
    AppIcon('acc_jar', AppIconGroup.account, Color(0xFF00ACC1)), // Savings Jar
    AppIcon('acc_bank', AppIconGroup.account, Color(0xFF4F46E5)), // Bank
    AppIcon('acc_debit_card', AppIconGroup.account, Color(0xFF0F766E)), // Debit Card
    AppIcon('acc_card', AppIconGroup.account, Color(0xFF7C3AED)), // Credit Card
    AppIcon('acc_ewallet', AppIconGroup.account, Color(0xFF0891B2)), // E-wallet
    AppIcon('acc_safe', AppIconGroup.account, Color(0xFF334155)), // Safe
    AppIcon('acc_time_deposit', AppIconGroup.account, Color(0xFF1E40AF)), // Time Deposit
    AppIcon('acc_investment', AppIconGroup.account, Color(0xFF1565C0)), // Investments
    AppIcon('acc_gold', AppIconGroup.account, Color(0xFFB8860B)), // Gold
    AppIcon('acc_foreign', AppIconGroup.account, Color(0xFF00695C)), // Foreign Currency
    AppIcon('acc_business', AppIconGroup.account, Color(0xFF6D4C41)), // Business
    AppIcon('acc_payroll', AppIconGroup.account, Color(0xFF3949AB)), // Payroll
    AppIcon('acc_loan', AppIconGroup.account, Color(0xFF5B21B6)), // Loan
    AppIcon('acc_house_loan', AppIconGroup.account, Color(0xFF00897B)), // Home Loan
    AppIcon('acc_car_loan', AppIconGroup.account, Color(0xFFF97316)), // Car Loan
    AppIcon('acc_student_loan', AppIconGroup.account, Color(0xFF1D4ED8)), // Student Loan
    AppIcon('acc_iou', AppIconGroup.account, Color(0xFF9F1239)), // IOU
  ];

  static const List<AppIcon> goals = [
    AppIcon('goal_travel', AppIconGroup.goal, Color(0xFF0EA5E9)), // Travel
    AppIcon('goal_vacation', AppIconGroup.goal, Color(0xFF14B8A6)), // Vacation
    AppIcon('goal_house', AppIconGroup.goal, Color(0xFF10B981)), // New House
    AppIcon('goal_renovation', AppIconGroup.goal, Color(0xFFF59E0B)), // Renovation
    AppIcon('goal_furniture', AppIconGroup.goal, Color(0xFF8D6E63)), // Furniture
    AppIcon('goal_appliance', AppIconGroup.goal, Color(0xFF607D8B)), // Appliances
    AppIcon('goal_laptop', AppIconGroup.goal, Color(0xFF475569)), // New Laptop
    AppIcon('goal_phone', AppIconGroup.goal, Color(0xFF0891B2)), // New Phone
    AppIcon('goal_camera', AppIconGroup.goal, Color(0xFF374151)), // Camera
    AppIcon('goal_gaming', AppIconGroup.goal, Color(0xFF4527A0)), // Gaming
    AppIcon('goal_car', AppIconGroup.goal, Color(0xFFF97316)), // New Car
    AppIcon('goal_motorcycle', AppIconGroup.goal, Color(0xFFDC2626)), // Motorcycle
    AppIcon('goal_bicycle', AppIconGroup.goal, Color(0xFF16A34A)), // Bicycle
    AppIcon('goal_wedding', AppIconGroup.goal, Color(0xFFE11D48)), // Wedding
    AppIcon('goal_baby', AppIconGroup.goal, Color(0xFFA855F7)), // For Baby
    AppIcon('goal_education', AppIconGroup.goal, Color(0xFF1D4ED8)), // Education
    AppIcon('goal_emergency', AppIconGroup.goal, Color(0xFFDC2626)), // Emergency Fund
    AppIcon('goal_health', AppIconGroup.goal, Color(0xFFE11D48)), // Health
    AppIcon('goal_retirement', AppIconGroup.goal, Color(0xFFEA580C)), // Retirement
    AppIcon('goal_business', AppIconGroup.goal, Color(0xFF6D4C41)), // Business
    AppIcon('goal_investment', AppIconGroup.goal, Color(0xFF1565C0)), // Investment
    AppIcon('goal_debt_free', AppIconGroup.goal, Color(0xFF059669)), // Debt-free
    AppIcon('goal_pet', AppIconGroup.goal, Color(0xFF795548)), // Pet
    AppIcon('goal_gift', AppIconGroup.goal, Color(0xFFC2185B)), // Gift
    AppIcon('goal_christmas', AppIconGroup.goal, Color(0xFF15803D)), // Christmas
    AppIcon('goal_concert', AppIconGroup.goal, Color(0xFF7C3AED)), // Concert
    AppIcon('goal_jewelry', AppIconGroup.goal, Color(0xFF0EA5E9)), // Jewelry
  ];

  /// Philippine banks and e-wallets, by name.
  static const List<AppIcon> brands = [
    AppIcon('brand_aub', AppIconGroup.brand, Color(0xFFE41B23), name: 'AUB'),
    AppIcon('brand_bdo', AppIconGroup.brand, Color(0xFF0B2972), name: 'BDO'),
    AppIcon('brand_bpi', AppIconGroup.brand, Color(0xFFB11116), name: 'BPI'),
    AppIcon('brand_chinabank', AppIconGroup.brand, Color(0xFFE30613), name: 'Chinabank'),
    AppIcon('brand_cimb', AppIconGroup.brand, Color(0xFFDC241F), name: 'CIMB'),
    AppIcon('brand_dbp', AppIconGroup.brand, Color(0xFF0508D3), name: 'DBP'),
    AppIcon('brand_eastwest', AppIconGroup.brand, Color(0xFF591A7C), name: 'EastWest'),
    AppIcon('brand_gcash', AppIconGroup.brand, Color(0xFF007CFF), name: 'GCash'),
    AppIcon('brand_gotyme', AppIconGroup.brand, Color(0xFF2D2D3A), name: 'GoTyme'),
    AppIcon('brand_landbank', AppIconGroup.brand, Color(0xFF1CB14D), name: 'Landbank'),
    AppIcon('brand_maribank', AppIconGroup.brand, Color(0xFFEA5F00), name: 'MariBank'),
    AppIcon('brand_maya', AppIconGroup.brand, Color(0xFF00A86B), name: 'Maya'),
    AppIcon('brand_metrobank', AppIconGroup.brand, Color(0xFF023184), name: 'Metrobank'),
    AppIcon('brand_pnb', AppIconGroup.brand, Color(0xFF10357F), name: 'PNB'),
    AppIcon('brand_psbank', AppIconGroup.brand, Color(0xFF0855A5), name: 'PSBank'),
    AppIcon('brand_rcbc', AppIconGroup.brand, Color(0xFF4892CF), name: 'RCBC'),
    AppIcon('brand_securitybank', AppIconGroup.brand, Color(0xFF0168B3), name: 'Security Bank'),
    AppIcon('brand_tonik', AppIconGroup.brand, Color(0xFF785AFF), name: 'Tonik'),
    AppIcon('brand_unionbank', AppIconGroup.brand, Color(0xFFF39200), name: 'UnionBank'),
  ];

  static final Map<String, AppIcon> _byKey = {
    for (final icon in [...categories, ...accounts, ...goals, ...brands]) icon.key: icon,
  };

  /// The catalog entry for [key], or null for a legacy (or unknown) icon.
  static AppIcon? of(String key) => _byKey[key];

  /// A legacy icon is painted in the record's own color.
  static bool isLegacy(String key) => _byKey[key] == null;

  static String assetPath(String key) => of(key)?.assetPath ?? 'assets/icons/$key.svg';

  /// The color a record gets with [key]: the icon's own, or [fallback] for a
  /// legacy icon (the record keeps the color it had).
  static Color colorOf(String key, {required Color fallback}) => of(key)?.color ?? fallback;
}
