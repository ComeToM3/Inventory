import 'package:file_picker/file_picker.dart';

import '../core/media/goods_document_store.dart';
import 'app_strings.dart';

/// Lets the user choose one supporting document and copies it, byte for
/// byte, into the pending area of [store]. Null when the choice is
/// cancelled. Shared by the Bien and acquisition sheets.
Future<PendingDocumentCopy?> pickPendingDocument(
  GoodsDocumentStore store,
) async {
  final file = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: GoodsDocumentStore.allowedExtensions.toList(),
  );
  if (file == null) return null;
  final displayName = file.name.trim().isEmpty ? 'document' : file.name.trim();
  final ext =
      GoodsDocumentStore.normalizeExtension(file.extension) ??
      GoodsDocumentStore.normalizeExtension(displayName);
  if (ext == null) throw const GoodsDocumentException.unsupportedType();
  final knownSize = file.lengthSync() ?? await file.length();
  final path = file.path;
  if (path != null && path.isNotEmpty) {
    return store.copyToTemp(
      sourcePath: path,
      displayName: displayName,
      extension: ext,
    );
  }
  return store.copyStreamToTemp(
    bytes: file.readAsByteStream(),
    displayName: displayName,
    extension: ext,
    knownSize: knownSize,
  );
}

/// Message for a failed [pickPendingDocument].
String documentPickErrorMessage(Object error) => switch (error) {
  GoodsDocumentException(code: GoodsDocumentError.tooLarge) =>
    AppStrings.documentTooLarge,
  GoodsDocumentException(code: GoodsDocumentError.unsupportedType) =>
    AppStrings.documentUnsupportedType,
  _ => AppStrings.documentError,
};
