import 'package:fundsy/features/accounts/domain/entities/entities.dart';
import 'package:fundsy/features/categories/domain/entities/category.dart';
import 'package:fundsy/features/receipts/domain/entities/receipt_interpretation.dart';

abstract interface class ReceiptRepository {
  /// Reads the text printed on the receipt photo at [imagePath], on the
  /// device. Empty when no text was found.
  Future<String> recognizeText(String imagePath);

  /// Sends the receipt [text] to the Fundsy server, whose AI turns it into
  /// transaction details. [accounts] and [categories] are the choices it can
  /// pick from. Needs a connection: throws `ServiceUnavailableException` when
  /// offline or when the server can't be reached.
  Future<ReceiptInterpretation> interpret(
    String text, {
    required List<Account> accounts,
    required List<Category> categories,
    required DateTime now,
    required String languageCode,
  });
}
