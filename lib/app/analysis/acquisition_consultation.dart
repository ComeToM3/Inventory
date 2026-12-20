import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/domain/analysis/analysis_records.dart';
import '../../core/domain/analysis/analysis_view.dart';
import '../../core/domain/analysis/decimal_amount.dart';
import '../../core/domain/inventory_engine.dart';
import '../app_strings.dart';
import '../app_theme.dart';
import '../document_opening.dart';
import '../inventory_action_bar.dart';
import '../inventory_dialog.dart';
import '../inventory_messages.dart';
import 'acquisition_editor_screen.dart';
import 'analysis_document_actions.dart';
import 'analysis_format.dart';
import 'analysis_live_view.dart';

/// Read-only content of one acquisition (V5-DEV-03 §3.6). Kept apart from
/// its screen so the future acquisition sheet (E4) can show it as its
/// consultation mode.
///
/// [focusNodeId] is the element the consultation comes from: its lines are
/// marked, so what belongs to the element stays distinct from what belongs
/// to a shared acquisition.
class AcquisitionConsultationBody extends StatelessWidget {
  const AcquisitionConsultationBody({
    super.key,
    required this.view,
    required this.acquisitionId,
    required this.onOpenAcquisition,
    required this.onOpenDocument,
    this.focusNodeId,
    this.onDocumentActions,
    this.duplicateActions,
  });

  final AnalysisView view;
  final String acquisitionId;
  final String? focusNodeId;
  final ValueChanged<String> onOpenAcquisition;
  final ValueChanged<DocumentRecord> onOpenDocument;
  final ValueChanged<DocumentRecord>? onDocumentActions;

  /// Explicit resolution of a possible duplicate, under its note.
  final Widget? duplicateActions;

  @override
  Widget build(BuildContext context) {
    final acquisition = view.snapshot.acquisitionsById[acquisitionId];
    if (acquisition == null) {
      return const Text(AppStrings.analysisAcquisitionMissing);
    }
    final aggregator = view.aggregator;
    final breakdown = aggregator.breakdown(acquisition);
    final lines =
        view.snapshot.linesByAcquisition[acquisitionId] ??
        const <AcquisitionLineRecord>[];
    final duplicates = view.duplicatesOf(acquisitionId);
    final documents = view.documentsOfAcquisition(acquisitionId);
    final currency = acquisition.currency;

    FieldStateRecord? state(String field, [String? lineId]) =>
        view.snapshot.stateOf(acquisitionId, lineId, field);

    String? amount(int? units) {
      final value = acquisition.amount(units);
      return value == null ? null : formatAnalysisAmount(value, currency);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Field(
          label: AppStrings.analysisDate,
          value: acquisition.acquiredOn == null
              ? null
              : formatAnalysisDate(acquisition.acquiredOn!),
          state: state(AcquisitionField.acquiredOn),
          currency: currency,
        ),
        _Field(
          label: AppStrings.analysisSupplier,
          value: acquisition.supplier,
          state: state(AcquisitionField.supplier),
          currency: currency,
        ),
        _Field(
          label: AppStrings.analysisReference,
          value: acquisition.reference,
          state: state(AcquisitionField.reference),
          currency: currency,
        ),
        _Field(label: AppStrings.analysisCurrency, value: currency),
        _Field(
          label: AppStrings.analysisProvenance,
          value: analysisOriginLabel(acquisition.origin),
        ),
        _Field(
          label: AppStrings.analysisReviewState,
          value: analysisReviewLabel(acquisition.reviewState),
        ),
        if (duplicates.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            AppStrings.analysisDuplicateNote,
            style: TextStyle(color: InventoryColors.alert),
          ),
          for (final other in duplicates)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => onOpenAcquisition(other.id),
                child: Text(
                  '${AppStrings.analysisDuplicateWith} · '
                  '${_acquisitionSummary(view, other)}',
                ),
              ),
            ),
          ?duplicateActions,
        ],
        _Section(title: '${AppStrings.analysisLines} (${lines.length})'),
        for (final line in lines)
          _LineCard(
            view: view,
            line: line,
            currency: currency,
            focused: focusNodeId != null && line.subjectNodeId == focusNodeId,
            state: (field) => state(field, line.id),
          ),
        _Section(title: AppStrings.analysisTotals),
        _Field(
          label: AppStrings.analysisSubtotal,
          value: amount(acquisition.subtotal),
          state: state(AcquisitionField.subtotalAmount),
          currency: currency,
        ),
        _Field(
          label: AppStrings.analysisTax,
          value: amount(acquisition.tax),
          state: state(AcquisitionField.taxAmount),
          currency: currency,
        ),
        _Field(
          label: AppStrings.analysisFees,
          value: amount(acquisition.fees),
          state: state(AcquisitionField.feesAmount),
          currency: currency,
        ),
        _Field(
          label: AppStrings.analysisTotal,
          value: describeAnalysisAmount(breakdown.total, currency),
          state: state(AcquisitionField.totalAmount),
          currency: currency,
        ),
        if (breakdown.nonVentilated case final rest?)
          _Field(
            label: AppStrings.analysisNonVentilated,
            value: describeAnalysisAmount(rest, currency),
          ),
        if (documents.isNotEmpty) ...[
          _Section(
            title: '${AppStrings.analysisDocuments} (${documents.length})',
          ),
          for (final document in documents)
            AnalysisDocumentTile(
              document: document,
              onOpen: onOpenDocument,
              onActions: onDocumentActions,
            ),
        ],
      ],
    );
  }
}

/// `02/03/2024 · Magasin · 1 250,00 $`, with « Non renseigné » for absent
/// parts.
String _acquisitionSummary(AnalysisView view, AcquisitionRecord acquisition) {
  final total = view.aggregator.acquisitionTotal(acquisition);
  return [
    acquisition.acquiredOn == null
        ? AppStrings.analysisUndated
        : formatAnalysisDate(acquisition.acquiredOn!),
    ?acquisition.supplier,
    describeAnalysisAmount(total, acquisition.currency),
  ].join(' · ');
}

/// Public for the tree consultation, which lists the same acquisitions.
String analysisAcquisitionSummary(
  AnalysisView view,
  AcquisitionRecord acquisition,
) => _acquisitionSummary(view, acquisition);

String _quantity(DecimalAmount value) =>
    value.normalized().toString().replaceFirst('.', ',');

class _LineCard extends StatelessWidget {
  const _LineCard({
    required this.view,
    required this.line,
    required this.currency,
    required this.focused,
    required this.state,
  });

  final AnalysisView view;
  final AcquisitionLineRecord line;
  final String currency;
  final bool focused;
  final FieldStateRecord? Function(String field) state;

  @override
  Widget build(BuildContext context) {
    final subject = line.subjectNodeId;
    final subjectNode = subject == null ? null : view.snapshot.nodes[subject];
    final subjectName = subject == null
        ? AppStrings.analysisUnattributed
        : view.names[subject] ?? AppStrings.analysisNotProvided;
    final historicalTag = subjectNode == null || subjectNode.isActive
        ? null
        : subjectNode.ended
        ? AppStrings.analysisSubjectEnded
        : AppStrings.analysisSubjectWithdrawn;
    final acquisition = view.snapshot.acquisitionsById[line.acquisitionId]!;
    String? amount(int? units) {
      final value = acquisition.amount(units);
      return value == null ? null : formatAnalysisAmount(value, currency);
    }

    final quantity = line.quantity;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: focused
              ? InventoryColors.accent
              : InventoryColors.mutedText.withValues(alpha: 0.35),
          width: focused ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              [subjectName, ?historicalTag].join(' · '),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (line.description case final description?)
              Text(description),
            if (line.reference case final reference?)
              _Field(label: AppStrings.analysisReference, value: reference),
            _Field(
              label: AppStrings.analysisQuantity,
              value: quantity == null
                  ? null
                  : [_quantity(quantity), ?line.quantityUnit].join(' '),
              state: state(AcquisitionField.quantity),
              currency: currency,
            ),
            if (line.unitAmount != null)
              _Field(
                label: AppStrings.analysisUnitAmount,
                value: amount(line.unitAmount),
                state: state(AcquisitionField.unitAmount),
                currency: currency,
              ),
            _Field(
              label: AppStrings.analysisLineAmount,
              value: amount(line.lineAmount),
              state: state(AcquisitionField.lineAmount),
              currency: currency,
            ),
            if (line.lineTax != null)
              _Field(
                label: AppStrings.analysisLineTax,
                value: amount(line.lineTax),
                state: state(AcquisitionField.lineTax),
                currency: currency,
              ),
            _Field(
              label: AppStrings.analysisLineCost,
              value: describeAnalysisAmount(
                view.aggregator.lineCost(line),
                currency,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// `Label : valeur (à vérifier)` with the reason of the state below.
/// An absent value reads « Non renseigné », never 0.
class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.value,
    this.state,
    this.currency = '',
  });

  final String label;
  final String? value;
  final FieldStateRecord? state;

  /// Currency of the acquisition, for a corrected amount's original value.
  final String currency;

  @override
  Widget build(BuildContext context) {
    final kind = state?.state;
    final reason =
        analysisStateReason(state) ?? analysisCorrectionNote(state, currency);
    final absent = value == null || value!.isEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$label : ',
                  style: TextStyle(color: InventoryColors.mutedText),
                ),
                TextSpan(
                  text: absent ? AppStrings.analysisNotProvided : value,
                  style: absent
                      ? TextStyle(
                          color: InventoryColors.mutedText,
                          fontStyle: FontStyle.italic,
                        )
                      : null,
                ),
                if (kind != null)
                  TextSpan(
                    text: ' (${analysisFieldStateLabel(kind)})',
                    style: TextStyle(
                      color: InventoryColors.alert,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          if (reason != null)
            Text(
              reason,
              style: TextStyle(
                fontSize: 12,
                color: InventoryColors.mutedText,
              ),
            ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 4),
      child: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    );
  }
}

/// One acquisition of an element, with what makes it particular there.
class AnalysisAcquisitionTile extends StatelessWidget {
  const AnalysisAcquisitionTile({
    super.key,
    required this.view,
    required this.acquisition,
    required this.nodeId,
    required this.onTap,
  });

  final AnalysisView view;
  final AcquisitionRecord acquisition;
  final String nodeId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shared = view.otherSubjectsOf(acquisition.id, nodeId).isNotEmpty;
    final tags = [
      if (shared) ...[
        AppStrings.analysisShared,
        AppStrings.analysisShare(
          describeAnalysisAmount(
            view.contributionOf(acquisition.id, nodeId),
            acquisition.currency,
          ),
        ),
      ],
      if (view.duplicatesOf(acquisition.id).isNotEmpty)
        AppStrings.analysisPossibleDuplicate,
      if (acquisition.reviewState != ReviewState.confirmed)
        analysisReviewLabel(acquisition.reviewState).toLowerCase(),
    ];
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(analysisAcquisitionSummary(view, acquisition)),
                  if (tags.isNotEmpty)
                    Text(
                      tags.join(' · '),
                      style: TextStyle(
                        fontSize: 12,
                        color: InventoryColors.mutedText,
                      ),
                    ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              size: 18,
              color: InventoryColors.accent,
            ),
          ],
        ),
      ),
    );
  }
}

/// Document of Analyse, opened with the existing external viewer.
class AnalysisDocumentTile extends StatelessWidget {
  const AnalysisDocumentTile({
    super.key,
    required this.document,
    required this.onOpen,
    this.onActions,
  });

  final DocumentRecord document;
  final ValueChanged<DocumentRecord> onOpen;

  /// Qualify, associate, dissociate, delete (V5-DEV-04); none in a pure
  /// consultation.
  final ValueChanged<DocumentRecord>? onActions;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      visualDensity: VisualDensity.compact,
      leading: Icon(
        document.mimeType == 'application/pdf'
            ? Icons.picture_as_pdf_outlined
            : Icons.insert_drive_file_outlined,
      ),
      title: Text(
        document.displayName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        [
          AppStrings.documentSizeLabel(document.byteSize),
          if (document.qualification == DocumentQualification.purchaseProof)
            AppStrings.analysisPurchaseProof,
        ].join(' · '),
      ),
      trailing: onActions == null
          ? null
          : IconButton(
              tooltip: AppStrings.moreActions,
              icon: const Icon(Icons.more_vert),
              onPressed: () => onActions!(document),
            ),
      onTap: () => onOpen(document),
    );
  }
}

/// Opens [document] and reports a failure without leaving the screen.
Future<void> openAnalysisDocument(
  BuildContext context,
  DocumentRecord document,
) async {
  final outcome = await openStoredDocument(document.relPath, document.mimeType);
  final message = documentOpenMessage(outcome);
  if (message == null || !context.mounted) return;
  showInventoryMessage(context, message);
}

/// Acquisition screen: its consultation, then « Modifier » (the acquisition
/// sheet) and « Supprimer ». It follows every committed change while open;
/// a deleted acquisition closes it.
class AcquisitionConsultationScreen extends StatefulWidget {
  const AcquisitionConsultationScreen({
    super.key,
    required this.engine,
    required this.view,
    required this.acquisitionId,
    this.focusNodeId,
  });

  final InventoryEngine engine;
  final AnalysisView view;
  final String acquisitionId;
  final String? focusNodeId;

  static Future<void> open(
    BuildContext context, {
    required InventoryEngine engine,
    required AnalysisView view,
    required String acquisitionId,
    String? focusNodeId,
  }) => Navigator.of(context, rootNavigator: true).push<void>(
    MaterialPageRoute(
      builder: (_) => AcquisitionConsultationScreen(
        engine: engine,
        view: view,
        acquisitionId: acquisitionId,
        focusNodeId: focusNodeId,
      ),
    ),
  );

  @override
  State<AcquisitionConsultationScreen> createState() =>
      _AcquisitionConsultationScreenState();
}

class _AcquisitionConsultationScreenState
    extends State<AcquisitionConsultationScreen> {
  late final _live = AnalysisLiveView(widget.engine, initial: widget.view);
  var _busy = false;

  @override
  void dispose() {
    _live.dispose();
    super.dispose();
  }

  AnalysisView get _view => _live.view ?? widget.view;

  Future<void> _edit() => AcquisitionEditorScreen.open(
    context,
    engine: widget.engine,
    view: _view,
    acquisitionId: widget.acquisitionId,
  );

  Future<void> _delete() async {
    final view = _view;
    final id = widget.acquisitionId;
    final subjects = {
      for (final line
          in view.snapshot.linesByAcquisition[id] ??
              const <AcquisitionLineRecord>[])
        ?line.subjectNodeId,
    };
    final leaving = view.projection.goodsLeavingWith(
      removedAcquisitionIds: {id},
    );
    final confirmed = await confirmInventoryAction(
      context,
      title: AppStrings.analysisDeleteAcquisitionTitle,
      message: AppStrings.analysisDeleteAcquisitionBody(
        elements: subjects.length,
        documents: view.documentsOfAcquisition(id).length,
        leaving: analysisNames(view, leaving),
      ),
      confirmLabel: AppStrings.delete,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await _run(() => widget.engine.deleteAcquisition(id), closes: true);
  }

  Future<void> _confirmDistinct() async {
    final ok = await _run(
      () => widget.engine.confirmDistinctAcquisition(widget.acquisitionId),
    );
    if (ok && mounted) {
      showInventoryMessage(context, AppStrings.analysisDistinctConfirmed);
    }
  }

  Future<bool> _run(Future<void> Function() write, {bool closes = false}) async {
    if (_busy) return false;
    setState(() => _busy = true);
    try {
      await write();
      if (closes && mounted) Navigator.pop(context);
      return true;
    } catch (_) {
      if (mounted) showInventoryMessage(context, AppStrings.analysisDeleteError);
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _documentActions(DocumentRecord document) {
    final view = _view;
    String? linkId;
    for (final link in view.snapshot.links) {
      if (link.documentId == document.id &&
          link.acquisitionId == widget.acquisitionId) {
        linkId = link.id;
      }
    }
    unawaited(
      showAnalysisDocumentActions(
        context,
        engine: widget.engine,
        view: view,
        document: document,
        linkId: linkId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _live,
      builder: (context, _) {
        final view = _view;
        final exists =
            view.snapshot.acquisitionsById[widget.acquisitionId] != null;
        return Scaffold(
          appBar: AppBar(title: const Text(AppStrings.analysisAcquisition)),
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    children: [
                      AcquisitionConsultationBody(
                        view: view,
                        acquisitionId: widget.acquisitionId,
                        focusNodeId: widget.focusNodeId,
                        onOpenAcquisition: (id) => AcquisitionConsultationScreen.open(
                          context,
                          engine: widget.engine,
                          view: view,
                          acquisitionId: id,
                          focusNodeId: widget.focusNodeId,
                        ),
                        onOpenDocument: (document) =>
                            openAnalysisDocument(context, document),
                        onDocumentActions: _documentActions,
                        duplicateActions: Wrap(
                          spacing: 8,
                          children: [
                            OutlinedButton(
                              onPressed: _busy
                                  ? null
                                  : () => unawaited(_confirmDistinct()),
                              child: const Text(AppStrings.analysisConfirmDistinct),
                            ),
                            TextButton(
                              onPressed: _busy ? null : () => unawaited(_delete()),
                              child: const Text(AppStrings.analysisKeepThisOne),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (exists)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: InventoryActionBar(
                      actions: [
                        InventoryBarAction(
                          label: AppStrings.delete,
                          style: InventoryActionStyle.destructive,
                          onPressed: _busy ? null : () => unawaited(_delete()),
                        ),
                        InventoryBarAction(
                          label: AppStrings.analysisEditAcquisition,
                          style: InventoryActionStyle.filled,
                          onPressed: _busy ? null : () => unawaited(_edit()),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
