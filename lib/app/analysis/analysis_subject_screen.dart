import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/domain/analysis/acquisition_aggregator.dart';
import '../../core/domain/analysis/analysis_records.dart';
import '../../core/domain/analysis/analysis_view.dart';
import '../../core/domain/inventory_engine.dart';
import '../app_strings.dart';
import '../app_theme.dart';
import '../inventory_ui.dart';
import '../tree/tree.dart';
import 'acquisition_consultation.dart';
import 'acquisition_editor_screen.dart';
import 'analysis_document_actions.dart';
import 'analysis_format.dart';
import 'analysis_live_view.dart';

/// Acquisitions and documents of one good or Analyse element (V5-DEV-04
/// §3.2): opened from the « Analyse » command of Biens or from the Analyse
/// consultation. Opening writes nothing; every write goes through a sheet or
/// a confirmed action. The position is shown, never edited here.
class AnalysisSubjectScreen extends StatefulWidget {
  const AnalysisSubjectScreen({
    super.key,
    required this.engine,
    required this.nodeId,
    this.initialView,
    this.onOpenGoodSheet,
  });

  final InventoryEngine engine;
  final String nodeId;
  final AnalysisView? initialView;

  /// Opens the Bien sheet of a good (name, position, documents).
  final Future<void> Function(String nodeId)? onOpenGoodSheet;

  static Future<void> open(
    BuildContext context, {
    required InventoryEngine engine,
    required String nodeId,
    AnalysisView? view,
    Future<void> Function(String nodeId)? onOpenGoodSheet,
  }) => Navigator.of(context, rootNavigator: true).push<void>(
    MaterialPageRoute(
      builder: (_) => AnalysisSubjectScreen(
        engine: engine,
        nodeId: nodeId,
        initialView: view,
        onOpenGoodSheet: onOpenGoodSheet,
      ),
    ),
  );

  @override
  State<AnalysisSubjectScreen> createState() => _AnalysisSubjectScreenState();
}

class _AnalysisSubjectScreenState extends State<AnalysisSubjectScreen> {
  late final _live = AnalysisLiveView(
    widget.engine,
    initial: widget.initialView,
  );

  @override
  void dispose() {
    _live.dispose();
    super.dispose();
  }

  String get _id => widget.nodeId;

  Future<void> _newAcquisition(
    AnalysisView view, [
    List<DocumentRecord> documents = const [],
  ]) async {
    final id = await AcquisitionEditorScreen.open(
      context,
      engine: widget.engine,
      view: view,
      subjectNodeId: _id,
      documents: documents,
    );
    if (id == null || !mounted) return;
    await _openAcquisition(view, id);
  }

  Future<void> _openAcquisition(AnalysisView view, String id) =>
      AcquisitionConsultationScreen.open(
        context,
        engine: widget.engine,
        view: _live.view ?? view,
        acquisitionId: id,
        focusNodeId: _id,
      );

  void _documentActions(AnalysisView view, DocumentRecord document) {
    String? linkId;
    for (final link in view.snapshot.links) {
      if (link.documentId == document.id && link.nodeId == _id) {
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
        onPrepareAcquisition: (document) => _newAcquisition(view, [document]),
      ),
    );
  }

  List<String> _path(AnalysisView view) {
    final names = <String>[];
    var parent = view.snapshot.nodes[_id]?.parentId;
    while (parent != null) {
      names.insert(0, inventoryDisplayName(view.names[parent] ?? ''));
      parent = view.snapshot.nodes[parent]?.parentId;
    }
    return names;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _live,
      builder: (context, _) {
        final view = _live.view;
        final node = view?.snapshot.nodes[_id];
        final name = view == null
            ? ''
            : inventoryDisplayName(view.names[_id] ?? '');
        final Widget body;
        if (view == null) {
          body = _live.hasError
              ? TreeEmptyMessage(
                  message: AppStrings.analysisReadError,
                  action: TextButton(
                    onPressed: () => unawaited(_live.reload()),
                    child: const Text(AppStrings.retry),
                  ),
                )
              : const Center(child: CircularProgressIndicator());
        } else if (node == null || !node.isActive) {
          body = const TreeEmptyMessage(
            message: AppStrings.analysisSubjectUnavailable,
          );
        } else {
          body = _content(view, node);
        }
        final sheet = widget.onOpenGoodSheet;
        return Scaffold(
          appBar: AppBar(
            title: Text(name.isEmpty ? AppStrings.analysisOpenSubject : name),
            actions: [
              if (sheet != null && node?.space == AnalysisNodeSpace.goods)
                TextButton(
                  onPressed: () => unawaited(sheet(_id)),
                  child: const Text(AppStrings.analysisOpenGoodSheet),
                ),
            ],
          ),
          body: SafeArea(child: body),
        );
      },
    );
  }

  Widget _content(AnalysisView view, AnalysisNodeRecord node) {
    final acquisitions = view.acquisitionsOf(_id);
    final documents = view.documentsOfNode(_id);
    final member =
        node.space == AnalysisNodeSpace.analysis ||
        view.projection.isMember(_id);
    final own = view.aggregator.ownCost(_id);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        _Line(AppStrings.analysisPosition, _path(view).join(' › ')),
        if (member)
          _Line(AppStrings.analysisOwnCost, _totals(own))
        else
          _Muted(AppStrings.analysisNotMember),
        _Heading('${AppStrings.analysisAcquisitions} (${acquisitions.length})'),
        for (final acquisition in acquisitions)
          AnalysisAcquisitionTile(
            view: view,
            acquisition: acquisition,
            nodeId: _id,
            onTap: () => unawaited(_openAcquisition(view, acquisition.id)),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => unawaited(_newAcquisition(view)),
            icon: const Icon(Icons.add),
            label: const Text(AppStrings.analysisNewAcquisition),
          ),
        ),
        _Heading('${AppStrings.analysisDocuments} (${documents.length})'),
        if (documents.isEmpty) const _Muted(AppStrings.analysisNoDocument),
        for (final document in documents)
          AnalysisDocumentTile(
            document: document,
            onOpen: (d) => unawaited(openAnalysisDocument(context, d)),
            onActions: (d) => _documentActions(view, d),
          ),
        Wrap(
          spacing: 8,
          children: [
            AnalysisAddDocumentButton(
              onAdd: (q) => unawaited(
                addAnalysisDocument(
                  context,
                  engine: widget.engine,
                  qualification: q,
                  nodeId: _id,
                ),
              ),
            ),
            if (view.pendingDocuments.isNotEmpty)
              TextButton.icon(
                onPressed: () => unawaited(
                  linkPendingDocument(
                    context,
                    engine: widget.engine,
                    view: view,
                    nodeId: _id,
                  ),
                ),
                icon: const Icon(Icons.link, size: 18),
                label: const Text(AppStrings.documentLinkPending),
              ),
          ],
        ),
      ],
    );
  }
}

String _totals(CurrencyTotals totals) => totals.isEmpty
    ? AppStrings.analysisNoAmount
    : describeAnalysisTotals(totals).join(' ; ');

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$label : ',
            style: TextStyle(color: InventoryColors.mutedText),
          ),
          TextSpan(text: value),
        ],
      ),
    ),
  );
}

class _Muted extends StatelessWidget {
  const _Muted(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontStyle: FontStyle.italic,
        color: InventoryColors.mutedText,
      ),
    ),
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 4),
    child: Text(
      text,
      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
    ),
  );
}
