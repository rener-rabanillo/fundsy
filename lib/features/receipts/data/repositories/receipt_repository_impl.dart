import 'package:money2/money2.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/receipts/data/datasources/receipt_remote_datasource.dart';
import 'package:fundsy/features/receipts/data/datasources/receipt_text_recognizer.dart';
import 'package:fundsy/features/receipts/data/models/receipt_interpretation_model.dart';
import 'package:fundsy/features/receipts/domain/entities/receipt_interpretation.dart';
import 'package:fundsy/features/receipts/domain/repositories/receipt_repository.dart';

/// Text recognition runs on the device; interpretation checks the connection
/// first, so offline fails at once instead of waiting on a request.
class ReceiptRepositoryImpl implements ReceiptRepository {
  const ReceiptRepositoryImpl(this._recognizer, this._remote, this._currency, this._isOnline);

  final ReceiptTextRecognizer _recognizer;
  final ReceiptRemoteDatasource _remote;
  final Currency _currency;
  final Future<bool> Function() _isOnline;

  @override
  Future<String> recognizeText(String imagePath) => _recognizer.recognize(imagePath);

  @override
  Future<ReceiptInterpretation> interpret(
    String text, {
    required List<Account> accounts,
    required List<Category> categories,
    required DateTime now,
    required String languageCode,
  }) async {
    if (!await _isOnline()) throw const ServiceUnavailableException('You’re offline.', offline: true);
    final json = await _remote.interpret(
      ReceiptInterpretationModel.request(
        text: text,
        accounts: accounts,
        categories: categories,
        now: now,
        currencyCode: _currency.isoCode,
        languageCode: languageCode,
      ),
    );
    return ReceiptInterpretationModel.fromJson(json, _currency);
  }
}
