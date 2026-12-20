import 'dart:io';

import 'package:open_filex/open_filex.dart';

import '../core/media/goods_document_store.dart';
import 'app_strings.dart';

enum DocumentOpenOutcome { opened, missing, failed }

/// Opens a local document with the viewer chosen by Android (external
/// viewer; the internal reader belongs to a later step).
Future<DocumentOpenOutcome> openDocumentFile(File? file, String mimeType) async {
  try {
    if (file == null || !await file.exists()) {
      return DocumentOpenOutcome.missing;
    }
    final result = await OpenFilex.open(file.path, type: mimeType);
    return result.type == ResultType.done
        ? DocumentOpenOutcome.opened
        : DocumentOpenOutcome.failed;
  } on Exception {
    return DocumentOpenOutcome.failed;
  }
}

/// Opens a promoted document of the active profile from its relative path.
Future<DocumentOpenOutcome> openStoredDocument(
  String relPath,
  String mimeType, {
  GoodsDocumentStore? store,
}) async {
  try {
    final file = await (store ?? GoodsDocumentStore()).resolve(relPath);
    return openDocumentFile(file, mimeType);
  } on Exception {
    return DocumentOpenOutcome.failed;
  }
}

/// Message for a failed opening; null when the document opened.
String? documentOpenMessage(DocumentOpenOutcome outcome) => switch (outcome) {
  DocumentOpenOutcome.opened => null,
  DocumentOpenOutcome.missing => AppStrings.documentMissing,
  DocumentOpenOutcome.failed => AppStrings.documentOpenError,
};
