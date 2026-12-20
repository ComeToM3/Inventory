import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/domain/analysis/analysis_records.dart';
import '../../core/domain/analysis/analysis_view.dart';
import '../../core/domain/inventory_engine.dart';
import '../../core/domain/inventory_models.dart';
import '../../core/media/goods_document_store.dart';
import '../app_strings.dart';
import '../document_picking.dart';
import '../inventory_dialog.dart';
import '../inventory_messages.dart';
import '../inventory_ui.dart';
import 'acquisition_consultation.dart';
import 'analysis_subject_picker.dart';

/// Names of [ids] as shown in Analyse.
List<String> analysisNames(AnalysisView view, Iterable<String> ids) => [
  for (final id in ids) inventoryDisplayName(view.names[id] ?? ''),
];

/// What a document is associated with, in words.
List<String> documentTargets(AnalysisView view, String documentId) => [
  for (final link in view.snapshot.links)
    if (link.documentId == documentId)
      if (link.nodeId case final node?)
        '« ${inventoryDisplayName(view.names[node] ?? '')} »'
      else if (view.snapshot.acquisitionsById[link.acquisitionId]
          case final acquisition?)
        AppStrings.documentAcquisitionTarget(
          analysisAcquisitionSummary(view, acquisition),
        ),
];

/// Asks to confirm that [leaving] goods will leave Analyse; true when there
/// are none.
Future<bool> confirmAnalysisLeaving(
  BuildContext context,
  AnalysisView view,
  Set<String> leaving,
) async {
  if (leaving.isEmpty) return true;
  return confirmInventoryAction(
    context,
    title: AppStrings.analysisLeavingTitle,
    message: AppStrings.analysisLeavingSentence(analysisNames(view, leaving)),
    confirmLabel: AppStrings.analysisContinue,
  );
}

enum _DocumentAction {
  open,
  proof,
  other,
  dissociate,
  associateSubject,
  associateAcquisition,
  prepareAcquisition,
  delete,
}

/// Actions on one original (V5-REF-06-C1 §3.5–§3.6). [linkId] is the
/// association it is shown through, which « Dissocier » removes; none for
/// « À traiter ». [onPrepareAcquisition] opens an acquisition sheet with
/// the document attached, without reading its content.
Future<void> showAnalysisDocumentActions(
  BuildContext context, {
  required InventoryEngine engine,
  required AnalysisView view,
  required DocumentRecord document,
  String? linkId,
  Future<void> Function(DocumentRecord document)? onPrepareAcquisition,
}) async {
  final targets = documentTargets(view, document.id);
  final action = await showModalBottomSheet<_DocumentAction>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              title: Text(
                document.displayName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                [
                  '${AppStrings.documentSizeLabel(document.byteSize)} · '
                      '${AppStrings.documentQualificationLabel(document.qualification)}',
                  targets.isEmpty
                      ? AppStrings.analysisPending
                      : '${AppStrings.documentAssociations} : '
                            '${targets.join(', ')}',
                ].join('\n'),
              ),
            ),
            const Divider(height: 1),
            _tile(
              context,
              _DocumentAction.open,
              Icons.open_in_new,
              AppStrings.documentOpen,
            ),
            _check(
              context,
              _DocumentAction.proof,
              AppStrings.documentPurchaseProof,
              document.qualification == DocumentQualification.purchaseProof,
            ),
            _check(
              context,
              _DocumentAction.other,
              AppStrings.documentOther,
              document.qualification == DocumentQualification.other,
            ),
            if (linkId != null)
              _tile(
                context,
                _DocumentAction.dissociate,
                Icons.link_off,
                AppStrings.documentDissociate,
              ),
            _tile(
              context,
              _DocumentAction.associateSubject,
              Icons.link,
              AppStrings.documentAssociateGood,
            ),
            _tile(
              context,
              _DocumentAction.associateAcquisition,
              Icons.receipt_long_outlined,
              AppStrings.documentAssociateAcquisition,
            ),
            if (onPrepareAcquisition != null)
              _tile(
                context,
                _DocumentAction.prepareAcquisition,
                Icons.add_shopping_cart,
                AppStrings.documentPrepareAcquisition,
              ),
            _tile(
              context,
              _DocumentAction.delete,
              Icons.delete_outline,
              AppStrings.documentDelete,
            ),
          ],
        ),
      ),
    ),
  );
  if (action == null || !context.mounted) return;
  try {
    switch (action) {
      case _DocumentAction.open:
        await openAnalysisDocument(context, document);
      case _DocumentAction.proof || _DocumentAction.other:
        final q = action == _DocumentAction.proof
            ? DocumentQualification.purchaseProof
            : DocumentQualification.other;
        if (q == document.qualification) return;
        final leaving = view.projection.goodsLeavingWith(
          requalified: {document.id: q},
        );
        if (!await confirmAnalysisLeaving(context, view, leaving)) return;
        await engine.qualifyDocument(document.id, q);
      case _DocumentAction.dissociate:
        final leaving = view.projection.goodsLeavingWith(
          removedLinkIds: {linkId!},
        );
        if (!context.mounted) return;
        final confirmed = await confirmInventoryAction(
          context,
          title: AppStrings.documentDissociateTitle,
          message: [
            AppStrings.documentDissociateBody,
            if (leaving.isNotEmpty)
              AppStrings.analysisLeavingSentence(analysisNames(view, leaving)),
          ].join('\n\n'),
          confirmLabel: AppStrings.documentDissociate,
        );
        if (!confirmed) return;
        await engine.unlinkDocument(linkId);
      case _DocumentAction.associateSubject:
        final subject = await showAnalysisSubjectPicker(
          context,
          view: view,
          title: AppStrings.documentAssociateGood,
        );
        if (subject == null) return;
        await engine.linkDocument(document.id, nodeId: subject);
      case _DocumentAction.associateAcquisition:
        final acquisition = await _pickAcquisition(context, view);
        if (acquisition == null) return;
        await engine.linkDocument(document.id, acquisitionId: acquisition);
      case _DocumentAction.prepareAcquisition:
        await onPrepareAcquisition!(document);
      case _DocumentAction.delete:
        final leaving = view.projection.goodsLeavingWith(
          removedDocumentIds: {document.id},
        );
        final confirmed = await confirmInventoryAction(
          context,
          title: AppStrings.documentDeleteTitle,
          message: AppStrings.documentDeleteBody(
            targets: targets,
            leaving: analysisNames(view, leaving),
          ),
          confirmLabel: AppStrings.delete,
          destructive: true,
        );
        if (!confirmed) return;
        final relPath = await engine.deleteDocument(document.id);
        // Committed: the original's file can go now, never before.
        await GoodsDocumentStore().deleteRel(relPath);
        if (context.mounted) {
          showInventoryMessage(context, AppStrings.documentDeleted);
        }
    }
  } on Exception {
    if (context.mounted) {
      showInventoryMessage(context, AppStrings.documentActionError);
    }
  }
}

Widget _tile(
  BuildContext context,
  _DocumentAction action,
  IconData icon,
  String label,
) => ListTile(
  leading: Icon(icon),
  title: Text(label),
  onTap: () => Navigator.pop(context, action),
);

Widget _check(
  BuildContext context,
  _DocumentAction action,
  String label,
  bool checked,
) => ListTile(
  leading: Icon(checked ? Icons.check_circle : Icons.radio_button_unchecked),
  title: Text('${AppStrings.documentQualifyAs} : $label'),
  onTap: () => Navigator.pop(context, action),
);

Future<String?> _pickAcquisition(BuildContext context, AnalysisView view) {
  final acquisitions = AnalysisView.sortAcquisitions(
    view.snapshot.acquisitions,
  );
  return showInventoryDialog<String>(
    context: context,
    builder: (context) => InventoryDialog(
      title: AppStrings.documentAssociateAcquisition,
      body: acquisitions.isEmpty
          ? const Text(AppStrings.documentNoAcquisition)
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final acquisition in acquisitions)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(analysisAcquisitionSummary(view, acquisition)),
                    onTap: () => Navigator.pop(context, acquisition.id),
                  ),
              ],
            ),
      primary: InventoryDialogAction(
        label: AppStrings.cancel,
        onPressed: () => Navigator.pop(context),
      ),
    ),
  );
}

/// Adds a new original, qualified by the add choice, to one target: picks
/// the file, promotes it, then writes the document and its association in
/// one transaction. A failed write leaves no file behind.
Future<void> addAnalysisDocument(
  BuildContext context, {
  required InventoryEngine engine,
  required DocumentQualification qualification,
  String? nodeId,
  String? acquisitionId,
}) async {
  final store = GoodsDocumentStore();
  PendingDocumentCopy? pending;
  String? promoted;
  try {
    pending = await pickPendingDocument(store);
    if (pending == null) return;
    promoted = await store.promoteTemp(pending);
    await engine.addDocument(
      NodeDocumentWrite(
        displayName: pending.displayName,
        relPath: promoted,
        mimeType: pending.mimeType,
        byteSize: pending.byteSize,
        contentSha256: pending.contentSha256,
        qualification: qualification,
      ),
      nodeId: nodeId,
      acquisitionId: acquisitionId,
    );
    promoted = null;
  } on Exception catch (error) {
    if (context.mounted) {
      showInventoryMessage(context, documentPickErrorMessage(error));
    }
  } finally {
    if (promoted != null) await store.deleteRel(promoted);
    if (pending != null) await store.deleteTemp(pending.tempFile);
  }
}

/// Add entry of a target: the choice is the qualification (R1).
class AnalysisAddDocumentButton extends StatelessWidget {
  const AnalysisAddDocumentButton({super.key, required this.onAdd});

  final ValueChanged<DocumentQualification> onAdd;

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      menuChildren: [
        for (final q in const [
          DocumentQualification.purchaseProof,
          DocumentQualification.other,
        ])
          MenuItemButton(
            onPressed: () => onAdd(q),
            child: Text(AppStrings.documentQualificationLabel(q)),
          ),
      ],
      builder: (context, menu, _) => TextButton.icon(
        onPressed: () => menu.isOpen ? menu.close() : menu.open(),
        icon: const Icon(Icons.attach_file, size: 18),
        label: const Text(AppStrings.documentAdd),
      ),
    );
  }
}

/// Links an original from « À traiter » to one target.
Future<void> linkPendingDocument(
  BuildContext context, {
  required InventoryEngine engine,
  required AnalysisView view,
  String? nodeId,
  String? acquisitionId,
}) async {
  final pending = view.pendingDocuments;
  final chosen = await showInventoryDialog<String>(
    context: context,
    builder: (context) => InventoryDialog(
      title: AppStrings.documentLinkPending,
      body: pending.isEmpty
          ? const Text(AppStrings.analysisNoDocument)
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final document in pending)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(document.displayName),
                    subtitle: Text(
                      AppStrings.documentQualificationLabel(
                        document.qualification,
                      ),
                    ),
                    onTap: () => Navigator.pop(context, document.id),
                  ),
              ],
            ),
      primary: InventoryDialogAction(
        label: AppStrings.cancel,
        onPressed: () => Navigator.pop(context),
      ),
    ),
  );
  if (chosen == null) return;
  try {
    await engine.linkDocument(
      chosen,
      nodeId: nodeId,
      acquisitionId: acquisitionId,
    );
  } on Exception {
    if (context.mounted) {
      showInventoryMessage(context, AppStrings.documentActionError);
    }
  }
}
