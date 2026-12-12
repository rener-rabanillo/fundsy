import 'package:flutter_test/flutter_test.dart';
import 'package:fundsy/core/domain/frequency.dart';
import 'package:fundsy/features/goals/domain/entities/goal.dart';

import '../../../../helpers/fixtures.dart';
import '../../../../helpers/test_database.dart';

const _laptopId = '01936f4e-0000-7000-8000-0000000000b1';
const _tripId = '01936f4e-0000-7000-8000-0000000000b2';

Goal _laptop({int funded = 0, String name = 'Laptop'}) => Goal(
  id: _laptopId,
  name: name,
  icon: 'ic_savings',
  color: color,
  targetAmount: php(6000000),
  amountFunded: php(funded),
);

Goal _trip() => Goal(
  id: _tripId,
  name: 'Trip',
  icon: 'ic_travel',
  color: color,
  targetAmount: php(10000000),
  amountFunded: php(0),
  schedule: GoalSchedule(
    initialDate: DateTime(2026, 1, 1),
    contributionPeriod: Frequency.semiMonthly,
    termInMonths: 12,
    semiMonthlyDays: const SemiMonthlyDays(15, 30),
  ),
);

void main() {
  late TestStore store;

  setUp(() => store = TestStore());
  tearDown(() => store.close());

  test('a new goal starts unfunded even if the entity says otherwise', () async {
    await store.goals.add(_laptop(funded: 999));
    await store.goals.add(_trip());

    expect((await store.goals.getById(_laptopId))!.amountFunded, php(0));
    final trip = (await store.goals.getById(_tripId))!;
    expect(trip.type, GoalType.fixed);
    expect(trip.schedule!.semiMonthlyDays, const SemiMonthlyDays(15, 30));
    expect(await store.pendingOperation('goal', _tripId), 'insert');
  });

  test('update leaves funding and achievement alone', () async {
    await store.goals.add(_laptop());
    await store.goals.setAchievedAt(_laptopId, DateTime(2026, 12, 1));
    await store.goals.update(_laptop(funded: 500, name: 'New laptop'));

    final goal = (await store.goals.getById(_laptopId))!;
    expect(goal.name, 'New laptop');
    expect(goal.amountFunded, php(0));
    expect(goal.achievedAt, DateTime(2026, 12, 1));
  });

  test('getAll lists unachieved goals first; setAchievedAt(null) clears it', () async {
    await store.goals.add(_laptop());
    await store.goals.add(_trip());
    await store.goals.setAchievedAt(_laptopId, DateTime(2026, 12, 1));
    expect((await store.goals.getAll()).map((goal) => goal.name), ['Trip', 'Laptop']);

    await store.goals.setAchievedAt(_laptopId, null);
    expect((await store.goals.getById(_laptopId))!.isAchieved, isFalse);
  });

  test('delete, and missing goals throw StateError', () async {
    await store.goals.add(_laptop());
    await store.goals.delete(_laptopId);

    expect(await store.goals.getById(_laptopId), isNull);
    await expectLater(() => store.goals.delete(_laptopId), throwsStateError);
    await expectLater(() => store.goals.update(_laptop()), throwsStateError);
    await expectLater(() => store.goals.setAchievedAt(_laptopId, null), throwsStateError);
  });
}
