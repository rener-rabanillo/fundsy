import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:fundsy/features/receipts/data/datasources/receipt_text_layout.dart';

/// Reads the text in a photo, on the device.
abstract interface class ReceiptTextRecognizer {
  /// The receipt's text, one printed row per line.
  Future<String> recognize(String imagePath);
}

/// ML Kit's on-device Latin-script text recognizer (works offline). Its lines
/// are put back into the receipt's rows ([ReceiptTextLayout]).
class MlKitReceiptTextRecognizer implements ReceiptTextRecognizer {
  const MlKitReceiptTextRecognizer();

  @override
  Future<String> recognize(String imagePath) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final result = await recognizer.processImage(InputImage.fromFilePath(imagePath));
      final lines = [
        for (final block in result.blocks)
          for (final line in block.lines)
            ReceiptTextLine(
              line.text,
              left: line.boundingBox.left,
              top: line.boundingBox.top,
              right: line.boundingBox.right,
              bottom: line.boundingBox.bottom,
            ),
      ];
      return lines.isEmpty ? result.text : ReceiptTextLayout.rows(lines);
    } finally {
      await recognizer.close();
    }
  }
}
