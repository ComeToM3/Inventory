import 'package:flutter/material.dart';

import '../core/domain/analysis/analysis_records.dart';
import '../core/domain/inventory_models.dart';
import 'app_strings.dart';

/// Compact list of supporting documents in the goods advanced section
/// (M4.2-B / UX-CORR-03). Add action lives on the shared media row. Each
/// document shows its qualification, which its menu changes (R1).
class GoodsDocumentsField extends StatelessWidget {
  const GoodsDocumentsField({
    super.key,
    required this.documents,
    required this.enabled,
    required this.busy,
    required this.onOpen,
    required this.onRemove,
    required this.onQualify,
  });

  final List<GoodsDocumentListItem> documents;
  final bool enabled;
  final bool busy;
  final ValueChanged<GoodsDocumentListItem> onOpen;

  /// Dissociation of a saved document, withdrawal of a pending copy.
  final ValueChanged<GoodsDocumentListItem> onRemove;
  final void Function(GoodsDocumentListItem, DocumentQualification) onQualify;

  @override
  Widget build(BuildContext context) {
    // Title lives beside « Photo principale » on the shared media row (UX-CORR-06).
    // No empty-state caption — list appears only when documents exist.
    if (documents.isEmpty && !busy) {
      return const SizedBox.shrink();
    }
    final canAct = enabled && !busy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final doc in documents)
          ListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            leading: Icon(
              doc.mimeType == 'application/pdf'
                  ? Icons.picture_as_pdf_outlined
                  : Icons.insert_drive_file_outlined,
            ),
            title: Text(doc.displayName, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(
              '${AppStrings.documentSizeLabel(doc.byteSize)} · '
              '${AppStrings.documentQualificationLabel(doc.qualification)}',
            ),
            trailing: PopupMenuButton<_DocumentMenu>(
              enabled: canAct,
              tooltip: AppStrings.documentQualifyAs,
              onSelected: (choice) => switch (choice) {
                _DocumentMenu.proof => onQualify(
                  doc,
                  DocumentQualification.purchaseProof,
                ),
                _DocumentMenu.other => onQualify(
                  doc,
                  DocumentQualification.other,
                ),
                _DocumentMenu.remove => onRemove(doc),
              },
              itemBuilder: (context) => [
                CheckedPopupMenuItem(
                  value: _DocumentMenu.proof,
                  checked:
                      doc.qualification == DocumentQualification.purchaseProof,
                  child: const Text(AppStrings.documentPurchaseProof),
                ),
                CheckedPopupMenuItem(
                  value: _DocumentMenu.other,
                  checked: doc.qualification == DocumentQualification.other,
                  child: const Text(AppStrings.documentOther),
                ),
                const PopupMenuDivider(),
                PopupMenuItem(
                  value: _DocumentMenu.remove,
                  child: Text(
                    doc.isPending
                        ? AppStrings.removeDocument
                        : AppStrings.documentDissociate,
                  ),
                ),
              ],
            ),
            onTap: canAct ? () => onOpen(doc) : null,
          ),
        if (busy) ...[
          const SizedBox(height: 8),
          const Row(
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 10),
              Expanded(child: Text(AppStrings.documentProcessing)),
            ],
          ),
        ],
      ],
    );
  }
}

enum _DocumentMenu { proof, other, remove }

/// UI row for either a saved [NodeDocument] or a pending local copy.
class GoodsDocumentListItem {
  const GoodsDocumentListItem({
    required this.key,
    required this.displayName,
    required this.mimeType,
    required this.byteSize,
    this.qualification = DocumentQualification.unqualified,
    this.saved,
    this.pendingRelPath,
    this.pendingTempPath,
  });

  factory GoodsDocumentListItem.saved(
    NodeDocument doc, {
    DocumentQualification? qualification,
  }) {
    return GoodsDocumentListItem(
      key: 'saved-${doc.id}',
      displayName: doc.displayName,
      mimeType: doc.mimeType,
      byteSize: doc.byteSize,
      qualification: qualification ?? doc.qualification,
      saved: doc,
    );
  }

  final String key;
  final String displayName;
  final String mimeType;
  final int byteSize;

  /// As shown in the sheet, requalification included.
  final DocumentQualification qualification;
  final NodeDocument? saved;
  final String? pendingRelPath;
  final String? pendingTempPath;

  bool get isPending => saved == null;
}
