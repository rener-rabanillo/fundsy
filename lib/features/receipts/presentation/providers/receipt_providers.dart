import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fundsy/core/network/connection_monitor.dart';
import 'package:fundsy/core/providers/api_providers.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/features/receipts/data/datasources/receipt_remote_datasource.dart';
import 'package:fundsy/features/receipts/data/datasources/receipt_text_recognizer.dart';
import 'package:fundsy/features/receipts/data/repositories/receipt_repository_impl.dart';
import 'package:fundsy/features/receipts/domain/repositories/receipt_repository.dart';
import 'package:fundsy/features/receipts/domain/services/receipt_text_reader.dart';
import 'package:fundsy/features/receipts/domain/usecases/scan_receipt.dart';
import 'package:fundsy/features/transactions/presentation/providers/transaction_providers.dart';

final receiptRepositoryProvider = FutureProvider<ReceiptRepository>((ref) async {
  final currency = await ref.watch(currencyProvider.future);
  return ReceiptRepositoryImpl(
    const MlKitReceiptTextRecognizer(),
    ApiReceiptRemoteDatasource(ref.watch(apiClientProvider)),
    currency,
    ref.read(connectionMonitorProvider.notifier).isOnline,
  );
});

/// Receipts are read on the device first, so scanning works offline; the
/// server's AI is only asked for what the device couldn't read.
final scanReceiptProvider = FutureProvider<ScanReceipt>(
  (ref) async => ScanReceipt(
    await ref.watch(receiptRepositoryProvider.future),
    await ref.watch(transactionRepositoryProvider.future),
    ReceiptTextReader(await ref.watch(currencyProvider.future)),
  ),
);
