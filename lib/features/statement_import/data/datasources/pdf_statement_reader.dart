import 'dart:typed_data';

import 'package:pdfrx/pdfrx.dart';
import 'package:fundsy/core/exceptions/app_exception.dart';
import 'package:fundsy/features/statement_import/data/datasources/pdf_statement_table.dart';
import 'package:fundsy/features/statement_import/domain/entities/statement_table.dart';

/// Reads a text-based PDF statement on the device with `pdfrx` (PDFium):
/// every character's box goes to [PdfStatementTableBuilder]. Scanned PDFs
/// have no text and are rejected.
abstract final class PdfStatementReader {
  static Future<StatementTable> read(Uint8List bytes, {String? password}) async {
    await pdfrxFlutterInitialize();

    final PdfDocument document;
    try {
      document = await PdfDocument.openData(
        bytes,
        passwordProvider: createSimplePasswordProvider(password),
        sourceName: 'statement-${identityHashCode(bytes)}',
      );
    } on PdfPasswordException {
      throw RuleViolationException(
        password == null ? 'The PDF is protected by a password.' : 'The password is wrong.',
        code: password == null ? AppErrorCode.statementPdfPasswordRequired : AppErrorCode.statementPdfPasswordWrong,
      );
    } catch (_) {
      throw const RuleViolationException('The file isn’t a readable PDF.', code: AppErrorCode.statementUnreadable);
    }

    try {
      final words = <PdfWord>[];
      for (final page in document.pages) {
        final text = await page.loadText();
        if (text == null) continue;
        final height = page.height;
        final count = text.charRects.length < text.fullText.length ? text.charRects.length : text.fullText.length;
        words.addAll(
          pdfWordsOf(page.pageNumber, [
            for (var index = 0; index < count; index++)
              (
                char: text.fullText[index],
                left: text.charRects[index].left,
                // PDF y grows upwards from the bottom edge: flip it.
                top: height - text.charRects[index].top,
                right: text.charRects[index].right,
                bottom: height - text.charRects[index].bottom,
              ),
          ]),
        );
      }
      return PdfStatementTableBuilder.build(words);
    } finally {
      await document.dispose();
    }
  }
}
