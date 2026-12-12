import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fundsy/core/network/connection_monitor.dart';
import 'package:fundsy/core/providers/api_providers.dart';
import 'package:fundsy/core/providers/core_providers.dart';
import 'package:fundsy/features/receipts/data/datasources/receipt_remote_datasource.dart';
import 'package:fundsy/features/receipts/data/datasources/receipt_text_recognizer.dart';
import 'package:fundsy/features/receipts/data/repositories/receipt_repository_impl.dart';
import 'package:fundsy/features/receipts/domain/repositories/receipt_repository.dart';
import 'package:fundsy/features/receipts/domain/usecases/scan_receipt.dart';

final receiptRepositoryProvider = FutureProvider<ReceiptRepository>((ref) async {
  final currency = await ref.watch(currencyProvider.future);
  return ReceiptRepositoryImpl(
    const MlKitReceiptTextRecognizer(),
    ApiReceiptRemoteDatasource(ref.watch(apiClientProvider)),
    currency,
    ref.read(connectionMonitorProvider.notifier).isOnline,
  );
});

final scanReceiptProvider = FutureProvider<ScanReceipt>(
  (ref) async => ScanReceipt(await ref.watch(receiptRepositoryProvider.future)),
);

/// Receipt scanning needs the server, so it's only offered while the device
/// is online (the connection monitor confirms real internet access).
final receiptScanAvailableProvider = Provider<bool>(
  (ref) => ref.watch(connectionMonitorProvider) == ConnectionStatus.online,
);
