import 'dart:typed_data';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:fundsy/core/database/app_database.dart';
import 'package:fundsy/core/database/db_codecs.dart';
import 'package:fundsy/features/accounts/data/datasources/account_local_datasource.dart';
import 'package:fundsy/features/accounts/data/repositories/account_repository_impl.dart';
import 'package:fundsy/features/budgets/data/datasources/budget_local_datasource.dart';
import 'package:fundsy/features/budgets/data/repositories/budget_repository_impl.dart';
import 'package:fundsy/features/categories/data/datasources/category_local_datasource.dart';
import 'package:fundsy/features/categories/data/repositories/category_repository_impl.dart';
import 'package:fundsy/features/goals/data/datasources/goal_local_datasource.dart';
import 'package:fundsy/features/goals/data/repositories/goal_repository_impl.dart';
import 'package:fundsy/features/plan/data/datasources/plan_local_datasource.dart';
import 'package:fundsy/features/plan/data/repositories/plan_repository_impl.dart';
import 'package:fundsy/features/reminders/data/datasources/reminder_local_datasource.dart';
import 'package:fundsy/features/reminders/data/repositories/reminder_repository_impl.dart';
import 'package:fundsy/features/scheduled_transactions/data/datasources/scheduled_transaction_local_datasource.dart';
import 'package:fundsy/features/scheduled_transactions/data/repositories/scheduled_transaction_repository_impl.dart';
import 'package:fundsy/features/transactions/data/datasources/transaction_local_datasource.dart';
import 'package:fundsy/features/transactions/data/repositories/transaction_repository_impl.dart';

import 'fixtures.dart';

/// A fresh in-memory [AppDatabase] built from `DatabaseSchema.statements`,
/// with foreign keys on, so CHECK and FK constraints are exercised.
/// Close it in `tearDown`; the next open starts empty. In-memory databases
/// share one connection, so a second device in the same test needs a file
/// [path].
AppDatabase openTestDatabase({String? path}) {
  sqfliteFfiInit();
  return AppDatabase(databaseFactory: databaseFactoryFfi, path: path ?? inMemoryDatabasePath);
}

/// The real repositories over one in-memory database, plus raw access for
/// checking rows the repositories don't expose (legs, outbox, views).
class TestStore {
  TestStore({String? path}) : appDatabase = openTestDatabase(path: path);

  final AppDatabase appDatabase;

  late final accounts = AccountRepositoryImpl(AccountLocalDatasource(appDatabase), currency);
  late final categories = CategoryRepositoryImpl(CategoryLocalDatasource(appDatabase));
  late final transactions = TransactionRepositoryImpl(TransactionLocalDatasource(appDatabase), currency);
  late final goals = GoalRepositoryImpl(GoalLocalDatasource(appDatabase), currency);
  late final plan = PlanRepositoryImpl(PlanLocalDatasource(appDatabase), currency);
  late final budgets = BudgetRepositoryImpl(BudgetLocalDatasource(appDatabase), currency);
  late final schedules = ScheduledTransactionRepositoryImpl(ScheduledTransactionLocalDatasource(appDatabase), currency);
  late final reminders = ReminderRepositoryImpl(ReminderLocalDatasource(appDatabase));

  Future<Database> get db => appDatabase.database;

  Future<void> close() => appDatabase.close();

  Future<List<Map<String, Object?>>> rows(String table, {String? where, List<Object?>? whereArgs}) async =>
      (await db).query(table, where: where, whereArgs: whereArgs);

  Future<int> count(String table, {String? where, List<Object?>? whereArgs}) async =>
      (await rows(table, where: where, whereArgs: whereArgs)).length;

  /// The pending outbox operation for an entity, e.g. `insert`, or null.
  Future<String?> pendingOperation(String entityType, String id) async {
    final found = await rows(
      'sync_outbox',
      where: "entity_type = ? AND entity_id = ? AND operation_status = 'pending'",
      whereArgs: [entityType, DbCodecs.encodeId(id)],
    );
    return found.isEmpty ? null : found.single['operation_type'] as String;
  }

  /// A row's `category_id` decoded to a UUID string.
  static String? categoryOf(Map<String, Object?> row) => DbCodecs.decodeIdOrNull(row['category_id'] as Uint8List?);
}
