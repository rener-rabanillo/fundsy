import 'package:money2/money2.dart';

enum IncomeStability {
  stable('Stable'),
  variable('Variable'),
  freelance('Freelance');

  const IncomeStability(this.label);

  final String label;
}

/// How likely the user is to lose their income for a while.
enum IncomeLossRisk {
  none('None'),
  low('Low'),
  medium('Medium'),
  high('High');

  const IncomeLossRisk(this.label);

  final String label;
}

/// How often unexpected expenses (repairs, medical bills…) happen.
enum EmergencyFrequency {
  none('None'),
  rare('Rare'),
  occasional('Occasional'),
  frequent('Frequent');

  const EmergencyFrequency(this.label);

  final String label;
}

/// Which debt an extra payment goes to: the highest interest rate first
/// (avalanche) or the smallest balance first (snowball).
enum DebtStrategy {
  avalanche('Highest interest first'),
  snowball('Smallest balance first');

  const DebtStrategy(this.label);

  final String label;
}

/// What the user tells the simulation about their future. Anything not here
/// uses the server's defaults (inflation, asset returns, card interest).
final class RiskAssumptions {
  const RiskAssumptions({
    this.horizonMonths = 12,
    this.incomeStability = IncomeStability.stable,
    this.incomeLossRisk = IncomeLossRisk.low,
    this.emergencyFrequency = EmergencyFrequency.occasional,
    this.debtStrategy = DebtStrategy.avalanche,
    this.extraDebtPayment,
  });

  /// The horizons the server simulates.
  static const List<int> horizons = [6, 12, 24, 60];

  final int horizonMonths;
  final IncomeStability incomeStability;
  final IncomeLossRisk incomeLossRisk;
  final EmergencyFrequency emergencyFrequency;
  final DebtStrategy debtStrategy;

  /// Paid each month on top of the required payments, when cash allows.
  final Money? extraDebtPayment;

  RiskAssumptions copyWith({
    int? horizonMonths,
    IncomeStability? incomeStability,
    IncomeLossRisk? incomeLossRisk,
    EmergencyFrequency? emergencyFrequency,
    DebtStrategy? debtStrategy,
    Money? Function()? extraDebtPayment,
  }) => RiskAssumptions(
    horizonMonths: horizonMonths ?? this.horizonMonths,
    incomeStability: incomeStability ?? this.incomeStability,
    incomeLossRisk: incomeLossRisk ?? this.incomeLossRisk,
    emergencyFrequency: emergencyFrequency ?? this.emergencyFrequency,
    debtStrategy: debtStrategy ?? this.debtStrategy,
    extraDebtPayment: extraDebtPayment != null ? extraDebtPayment() : this.extraDebtPayment,
  );
}

/// Stand-ins for a short history (fewer than three complete months).
final class RiskEstimates {
  const RiskEstimates({required this.monthlyIncome, required this.monthlyExpenses});

  final Money monthlyIncome;
  final Money monthlyExpenses;
}
