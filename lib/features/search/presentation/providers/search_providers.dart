import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:fundsy/features/accounts/presentation/providers/account_provider.dart';
import 'package:fundsy/features/categories/presentation/providers/category_providers.dart';
import 'package:fundsy/features/goals/presentation/providers/goal_providers.dart';
import 'package:fundsy/features/search/domain/services/search_index.dart';
import 'package:fundsy/features/search/domain/usecases/build_search_index.dart';
import 'package:fundsy/features/transactions/presentation/providers/transaction_providers.dart';
import 'package:fundsy/core/providers/local_data.dart';

/// Everything searchable, loaded when the search screen opens (and dropped
/// when it closes, so the next search sees the latest data).
final searchIndexProvider = FutureProvider.autoDispose<SearchIndex>((ref) async {
  reloadOnChanges(ref, LocalTables.finance);
  final build = BuildSearchIndex(
    await ref.watch(accountRepositoryProvider.future),
    ref.watch(categoryRepositoryProvider),
    await ref.watch(goalRepositoryProvider.future),
    await ref.watch(transactionRepositoryProvider.future),
  );
  return build();
});

/// The device's speech recognizer (the plugin keeps one instance).
final speechToTextProvider = Provider<SpeechToText>((ref) => SpeechToText());
