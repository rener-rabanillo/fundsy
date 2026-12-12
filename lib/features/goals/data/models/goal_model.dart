import 'dart:typed_data';

import 'package:money2/money2.dart';

import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/features/goals/domain/entities/goal.dart';

class GoalModel {
  const GoalModel({
    required this.id,
    required this.type,
    required this.name,
    required this.icon,
    required this.color,
    required this.amountFunded,
    required this.targetAmount,
    this.initialDate,
    this.contributionPeriod,
    this.firstDayOfSemiMonthly,
    this.secondDayOfSemiMonthly,
    this.goalTermInMonths,
    this.achievedAt,
  });

  final Uint8List id;
  final String type;
  final String name;
  final String icon;
  final int color;
  final int amountFunded;
  final int targetAmount;
  final String? initialDate;
  final String? contributionPeriod;
  final int? firstDayOfSemiMonthly;
  final int? secondDayOfSemiMonthly;
  final int? goalTermInMonths;

  /// Local date (`YYYY-MM-DD`).
  final String? achievedAt;

  factory GoalModel.fromMap(Map<String, Object?> map) => GoalModel(
    id: map['id'] as Uint8List,
    type: map['type'] as String,
    name: map['name'] as String,
    icon: map['icon'] as String,
    color: map['color'] as int,
    amountFunded: map['amount_funded'] as int,
    targetAmount: map['target_amount'] as int,
    initialDate: map['initial_date'] as String?,
    contributionPeriod: map['contribution_period'] as String?,
    firstDayOfSemiMonthly: map['first_day_of_semi_monthly'] as int?,
    secondDayOfSemiMonthly: map['second_day_of_semi_monthly'] as int?,
    goalTermInMonths: map['goal_term_in_months'] as int?,
    achievedAt: map['achieved_at'] as String?,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'type': type,
    'name': name,
    'icon': icon,
    'color': color,
    'amount_funded': amountFunded,
    'target_amount': targetAmount,
    'initial_date': initialDate,
    'contribution_period': contributionPeriod,
    'first_day_of_semi_monthly': firstDayOfSemiMonthly,
    'second_day_of_semi_monthly': secondDayOfSemiMonthly,
    'goal_term_in_months': goalTermInMonths,
    'achieved_at': achievedAt,
  };

  factory GoalModel.fromEntity(Goal goal) {
    final schedule = goal.schedule;
    return GoalModel(
      id: DbCodecs.encodeId(goal.id),
      type: goal.type.name,
      name: goal.name,
      icon: goal.icon,
      color: DbCodecs.encodeColor(goal.color),
      amountFunded: DbCodecs.encodeMoney(goal.amountFunded),
      targetAmount: DbCodecs.encodeMoney(goal.targetAmount),
      initialDate: DbCodecs.encodeDateOrNull(schedule?.initialDate),
      contributionPeriod: DbCodecs.encodeFrequencyOrNull(schedule?.contributionPeriod),
      firstDayOfSemiMonthly: schedule?.semiMonthlyDays?.first,
      secondDayOfSemiMonthly: schedule?.semiMonthlyDays?.second,
      goalTermInMonths: schedule?.termInMonths,
      achievedAt: DbCodecs.encodeDateOrNull(goal.achievedAt),
    );
  }

  Goal toEntity(Currency currency) => Goal(
    id: DbCodecs.decodeId(id),
    name: name,
    icon: icon,
    color: DbCodecs.decodeColor(color),
    targetAmount: DbCodecs.decodeMoney(targetAmount, currency),
    amountFunded: DbCodecs.decodeMoney(amountFunded, currency),
    achievedAt: DbCodecs.decodeDateOrNull(achievedAt),
    schedule: type == 'fixed'
        ? GoalSchedule(
            initialDate: DbCodecs.decodeDate(initialDate),
            contributionPeriod: DbCodecs.decodeFrequency(contributionPeriod),
            termInMonths: goalTermInMonths!,
            semiMonthlyDays: firstDayOfSemiMonthly != null && secondDayOfSemiMonthly != null
                ? SemiMonthlyDays(firstDayOfSemiMonthly!, secondDayOfSemiMonthly!)
                : null,
          )
        : null,
  );
}
