import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/domain/analysis/analysis_records.dart';
import '../../core/domain/analysis/analysis_view.dart';
import '../../core/domain/analysis/decimal_amount.dart';
import '../../core/domain/inventory_engine.dart';
import '../../core/domain/inventory_exception.dart';
import '../../core/domain/inventory_models.dart';
import '../../core/media/goods_document_store.dart';
import '../app_strings.dart';
import '../app_theme.dart';
import '../discard_changes_dialog.dart';
import '../document_picking.dart';
import '../inventory_action_bar.dart';
import '../inventory_thumb_layout.dart';
import '../inventory_ui.dart';
import 'acquisition_consultation.dart';
import 'analysis_document_actions.dart';
import 'analysis_format.dart';
import 'analysis_subject_picker.dart';

/// Acquisition sheet (V5-REF-06-C1 §4.4, FIC-01): creates, modifies or
/// corrects one acquisition and its documents. Nothing is written before
/// « Enregistrer », which validates everything in one transaction; « Annuler »
/// and Back write nothing. Pops with the acquisition id once saved.
class AcquisitionEditorScreen extends StatefulWidget {
  const AcquisitionEditorScreen({
    super.key,
    required this.engine,
    required this.view,
    this.acquisitionId,
    this.subjectNodeId,
    this.documents = const [],
    this.documentStore,
  });

  final InventoryEngine engine;
  final AnalysisView view;

  /// Acquisition to modify; null creates one.
  final String? acquisitionId;

  /// New acquisition: its first line concerns this good or element.
  final String? subjectNodeId;

  /// New acquisition: documents attached from the start (prepared from a
  /// document of « À traiter »).
  final List<DocumentRecord> documents;
  final GoodsDocumentStore? documentStore;

  static Future<String?> open(
    BuildContext context, {
    required InventoryEngine engine,
    required AnalysisView view,
    String? acquisitionId,
    String? subjectNodeId,
    List<DocumentRecord> documents = const [],
  }) => Navigator.of(context, rootNavigator: true).push<String>(
    MaterialPageRoute(
      builder: (_) => AcquisitionEditorScreen(
        engine: engine,
        view: view,
        acquisitionId: acquisitionId,
        subjectNodeId: subjectNodeId,
        documents: documents,
      ),
    ),
  );

  @override
  State<AcquisitionEditorScreen> createState() =>
      _AcquisitionEditorScreenState();
}

class _LineEntry {
  _LineEntry({this.existingId, this.subjectId});

  final String? existingId;
  String? subjectId;
  final description = TextEditingController();
  final reference = TextEditingController();
  final quantity = TextEditingController();
  final unit = TextEditingController();
  final unitAmount = TextEditingController();
  final lineAmount = TextEditingController();
  final lineTax = TextEditingController();

  List<TextEditingController> get controllers => [
    description,
    reference,
    quantity,
    unit,
    unitAmount,
    lineAmount,
    lineTax,
  ];

  void dispose() {
    for (final c in controllers) {
      c.dispose();
    }
  }
}

class _DocumentEntry {
  _DocumentEntry.existing(DocumentRecord this.record)
    : pending = null,
      qualification = record.qualification;

  _DocumentEntry.pending(PendingDocumentCopy this.pending, this.qualification)
    : record = null;

  final DocumentRecord? record;
  final PendingDocumentCopy? pending;
  DocumentQualification qualification;

  String get name => record?.displayName ?? pending!.displayName;
  int get size => record?.byteSize ?? pending!.byteSize;
}

class _InvalidInput implements Exception {
  const _InvalidInput(this.message);
  final String message;
}

class _AcquisitionEditorScreenState extends State<AcquisitionEditorScreen> {
  late final GoodsDocumentStore _store =
      widget.documentStore ?? GoodsDocumentStore();
  String? _date;
  final _supplier = TextEditingController();
  final _reference = TextEditingController();
  final _currency = TextEditingController(text: 'CAD');
  final _subtotal = TextEditingController();
  final _tax = TextEditingController();
  final _fees = TextEditingController();
  final _total = TextEditingController();
  final _lines = <_LineEntry>[];

  /// Disposed with the sheet: their fields may still be on screen.
  final _removedLines = <_LineEntry>[];
  final _documents = <_DocumentEntry>[];
  late String _initialSignature;
  var _saving = false;
  String? _error;

  bool get _isEdit => widget.acquisitionId != null;
  AcquisitionRecord? get _acquisition =>
      widget.view.snapshot.acquisitionsById[widget.acquisitionId];

  @override
  void initState() {
    super.initState();
    final acquisition = _acquisition;
    if (acquisition != null) {
      String money(int? units) => units == null
          ? ''
          : _editable(DecimalAmount.fromInt(units, acquisition.amountScale));
      _date = acquisition.acquiredOn;
      _supplier.text = acquisition.supplier ?? '';
      _reference.text = acquisition.reference ?? '';
      _currency.text = acquisition.currency;
      _subtotal.text = money(acquisition.subtotal);
      _tax.text = money(acquisition.tax);
      _fees.text = money(acquisition.fees);
      _total.text = money(acquisition.total);
      for (final line
          in widget.view.snapshot.linesByAcquisition[acquisition.id] ??
              const <AcquisitionLineRecord>[]) {
        final entry = _LineEntry(
          existingId: line.id,
          subjectId: line.subjectNodeId,
        );
        entry.description.text = line.description ?? '';
        entry.reference.text = line.reference ?? '';
        entry.quantity.text = line.quantity == null
            ? ''
            : _editable(line.quantity!);
        entry.unit.text = line.quantityUnit ?? '';
        entry.unitAmount.text = money(line.unitAmount);
        entry.lineAmount.text = money(line.lineAmount);
        entry.lineTax.text = money(line.lineTax);
        _lines.add(entry);
      }
      _documents.addAll([
        for (final document in widget.view.documentsOfAcquisition(
          acquisition.id,
        ))
          _DocumentEntry.existing(document),
      ]);
    } else {
      _lines.add(_LineEntry(subjectId: widget.subjectNodeId));
      _documents.addAll(widget.documents.map(_DocumentEntry.existing));
    }
    _initialSignature = _signature();
  }

  @override
  void dispose() {
    for (final c in [
      _supplier,
      _reference,
      _currency,
      _subtotal,
      _tax,
      _fees,
      _total,
    ]) {
      c.dispose();
    }
    for (final line in [..._lines, ..._removedLines]) {
      line.dispose();
    }
    super.dispose();
  }

  static String _editable(DecimalAmount value) =>
      value.normalized().toString().replaceFirst('.', ',');

  String _signature() => [
    _date,
    for (final c in [
      _supplier,
      _reference,
      _currency,
      _subtotal,
      _tax,
      _fees,
      _total,
    ])
      c.text,
    for (final line in _lines) ...[
      line.existingId,
      line.subjectId,
      for (final c in line.controllers) c.text,
    ],
    for (final document in _documents)
      '${document.record?.id ?? document.pending!.tempFile.path}:'
          '${document.qualification.name}',
  ].join('\u0001');

  bool get _hasChanges => _signature() != _initialSignature;

  static String? _text(TextEditingController c) {
    final text = c.text.trim();
    return text.isEmpty ? null : text;
  }

  static DecimalAmount? _amount(TextEditingController c) {
    final text = c.text.replaceAll(RegExp(r'[\s\u00a0\u202f$]'), '');
    if (text.isEmpty) return null;
    final value = DecimalAmount.tryParse(text.replaceFirst(',', '.'));
    if (value == null) {
      throw const _InvalidInput(AppStrings.analysisAmountInvalid);
    }
    return value;
  }

  AcquisitionDraft _draft() {
    final currency = _currency.text.trim().toUpperCase();
    if (!RegExp(r'^[A-Z]{3}$').hasMatch(currency)) {
      throw const _InvalidInput(AppStrings.analysisCurrencyInvalid);
    }
    final lines = <AcquisitionLineDraft>[];
    for (final line in _lines) {
      final quantity = _amount(line.quantity);
      if (quantity != null && quantity.compareTo(DecimalAmount.zero) <= 0) {
        throw const _InvalidInput(AppStrings.analysisQuantityInvalid);
      }
      final unit = _text(line.unit);
      if (unit != null && quantity == null) {
        throw const _InvalidInput(AppStrings.analysisUnitWithoutQuantity);
      }
      lines.add(
        AcquisitionLineDraft(
          existingLineId: line.existingId,
          subjectNodeId: line.subjectId,
          description: _text(line.description),
          reference: _text(line.reference),
          quantity: quantity,
          quantityUnit: unit,
          unitAmount: _amount(line.unitAmount),
          lineAmount: _amount(line.lineAmount),
          lineTax: _amount(line.lineTax),
        ),
      );
    }
    return AcquisitionDraft(
      acquiredOn: _date,
      supplier: _text(_supplier),
      reference: _text(_reference),
      currency: currency,
      subtotal: _amount(_subtotal),
      tax: _amount(_tax),
      fees: _amount(_fees),
      total: _amount(_total),
      lines: lines,
    );
  }

  /// Goods that would no longer belong to Analyse once this acquisition no
  /// longer concerns them (its document links never make a good a member).
  Set<String> _leaving() {
    final acquisition = _acquisition;
    if (acquisition == null ||
        acquisition.reviewState == ReviewState.proposed) {
      return const {};
    }
    return widget.view.projection.goodsLeavingWith(
      removedAcquisitionIds: {acquisition.id},
      newProofGoodIds: {for (final line in _lines) ?line.subjectId},
    );
  }

  Future<void> _save() async {
    if (_saving) return;
    final AcquisitionDraft draft;
    try {
      draft = _draft();
    } on _InvalidInput catch (invalid) {
      setState(() => _error = invalid.message);
      return;
    }
    if (!await confirmAnalysisLeaving(context, widget.view, _leaving())) {
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final promoted = <String>[];
    try {
      final writes = <NodeDocumentWrite>[];
      for (final document in _documents) {
        final record = document.record;
        if (record != null) {
          writes.add(
            NodeDocumentWrite(
              existingId: record.id,
              displayName: record.displayName,
              relPath: record.relPath,
              mimeType: record.mimeType,
              byteSize: record.byteSize,
              qualification: document.qualification,
            ),
          );
          continue;
        }
        final pending = document.pending!;
        final relPath = await _store.promoteTemp(pending);
        promoted.add(relPath);
        writes.add(
          NodeDocumentWrite(
            displayName: pending.displayName,
            relPath: relPath,
            mimeType: pending.mimeType,
            byteSize: pending.byteSize,
            contentSha256: pending.contentSha256,
            qualification: document.qualification,
          ),
        );
      }
      final id = await widget.engine.saveAcquisition(
        acquisitionId: widget.acquisitionId,
        draft: draft,
        documents: writes,
      );
      promoted.clear();
      await _releaseTemps();
      if (mounted) Navigator.pop(context, id);
    } on InventoryException catch (error) {
      _failed(switch (error.code) {
        InventoryErrorCode.invalidAcquisitionSubject ||
        InventoryErrorCode.requiresItem ||
        InventoryErrorCode.nodeNotFound =>
          AppStrings.analysisSubjectUnavailable,
        _ => AppStrings.analysisSaveError,
      });
    } catch (_) {
      _failed(AppStrings.analysisSaveError);
    } finally {
      for (final relPath in promoted) {
        await _store.deleteRel(relPath);
      }
    }
  }

  void _failed(String message) {
    if (!mounted) return;
    setState(() {
      _saving = false;
      _error = message;
    });
  }

  Future<void> _releaseTemps() async {
    for (final document in _documents) {
      if (document.pending case final pending?) {
        await _store.deleteTemp(pending.tempFile);
      }
    }
  }

  Future<void> _cancel() async {
    if (_saving) return;
    if (_hasChanges) {
      final discard = await confirmDiscardChanges(
        context,
        title: _isEdit
            ? AppStrings.analysisEditDiscardTitle
            : AppStrings.analysisDiscardTitle,
      );
      if (!discard) return;
    }
    await _releaseTemps();
    if (mounted) Navigator.pop(context);
  }

  Future<void> _pickDate() async {
    final current = _date == null ? null : DateTime.tryParse(_date!);
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    String two(int n) => n.toString().padLeft(2, '0');
    setState(
      () => _date = '${picked.year}-${two(picked.month)}-${two(picked.day)}',
    );
  }

  Future<void> _chooseSubject(_LineEntry line) async {
    final id = await showAnalysisSubjectPicker(
      context,
      view: widget.view,
      title: AppStrings.analysisChooseSubject,
      initialId: line.subjectId,
    );
    if (id != null && mounted) setState(() => line.subjectId = id);
  }

  Future<void> _addDocument(DocumentQualification qualification) async {
    try {
      final pending = await pickPendingDocument(_store);
      if (pending == null || !mounted) return;
      setState(
        () => _documents.add(_DocumentEntry.pending(pending, qualification)),
      );
    } on Exception catch (error) {
      if (mounted) setState(() => _error = documentPickErrorMessage(error));
    }
  }

  Future<void> _linkPending() async {
    final chosen = {for (final d in _documents) d.record?.id};
    final candidates = [
      for (final d in widget.view.pendingDocuments)
        if (!chosen.contains(d.id)) d,
    ];
    final picked = await showModalBottomSheet<DocumentRecord>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(title: const Text(AppStrings.documentLinkPending)),
            if (candidates.isEmpty)
              const ListTile(title: Text(AppStrings.analysisNoDocument)),
            for (final d in candidates)
              ListTile(
                title: Text(d.displayName),
                subtitle: Text(
                  AppStrings.documentQualificationLabel(d.qualification),
                ),
                onTap: () => Navigator.pop(context, d),
              ),
          ],
        ),
      ),
    );
    if (picked != null && mounted) {
      setState(() => _documents.add(_DocumentEntry.existing(picked)));
    }
  }

  Future<void> _removeDocument(_DocumentEntry document) async {
    if (document.pending case final pending?) {
      await _store.deleteTemp(pending.tempFile);
    }
    if (mounted) setState(() => _documents.remove(document));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: !_saving && !_hasChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_cancel());
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          title: Text(
            _isEdit
                ? AppStrings.analysisEditAcquisition
                : AppStrings.analysisNewAcquisition,
          ),
        ),
        body: SafeArea(
          child: InventoryThumbBody(
            footer: InventoryActionBar(
              errorMessage: _error,
              actions: [
                InventoryBarAction(
                  label: AppStrings.cancel,
                  style: InventoryActionStyle.text,
                  onPressed: _saving ? null : () => unawaited(_cancel()),
                ),
                InventoryBarAction(
                  label: _saving ? AppStrings.saving : AppStrings.save,
                  style: InventoryActionStyle.filled,
                  onPressed: _saving ? null : () => unawaited(_save()),
                ),
              ],
            ),
            children: [
              if (_acquisition case final acquisition?)
                _Note(
                  '${AppStrings.analysisProvenance} : '
                  '${analysisOriginLabel(acquisition.origin)} · '
                  '${analysisReviewLabel(acquisition.reviewState)}',
                ),
              Row(
                children: [
                  Expanded(
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: AppStrings.analysisDate,
                      ),
                      child: InkWell(
                        onTap: _saving ? null : _pickDate,
                        child: Text(
                          _date == null
                              ? AppStrings.analysisUndated
                              : formatAnalysisDate(_date!),
                        ),
                      ),
                    ),
                  ),
                  if (_date != null)
                    IconButton(
                      tooltip: AppStrings.analysisDateClear,
                      icon: const Icon(Icons.clear),
                      onPressed: () => setState(() => _date = null),
                    ),
                ],
              ),
              _field(_supplier, AppStrings.analysisSupplier),
              _field(_reference, AppStrings.analysisReference),
              _field(_currency, AppStrings.analysisCurrency),
              _Section('${AppStrings.analysisLines} (${_lines.length})'),
              for (final line in _lines) _lineCard(line),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _saving
                      ? null
                      : () => setState(() => _lines.add(_LineEntry())),
                  icon: const Icon(Icons.add),
                  label: const Text(AppStrings.analysisAddLine),
                ),
              ),
              const _Section(AppStrings.analysisTotals),
              _field(_subtotal, AppStrings.analysisSubtotal, amount: true),
              _field(_tax, AppStrings.analysisTax, amount: true),
              _field(_fees, AppStrings.analysisFees, amount: true),
              _field(_total, AppStrings.analysisTotal, amount: true),
              _Section(
                '${AppStrings.analysisDocuments} (${_documents.length})',
              ),
              for (final document in _documents)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  leading: const Icon(Icons.insert_drive_file_outlined),
                  title: Text(
                    document.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${AppStrings.documentSizeLabel(document.size)} · '
                    '${AppStrings.documentQualificationLabel(document.qualification)}',
                  ),
                  onTap: document.record == null
                      ? null
                      : () => openAnalysisDocument(context, document.record!),
                  trailing: PopupMenuButton<Object>(
                    onSelected: (choice) {
                      if (choice is DocumentQualification) {
                        setState(() => document.qualification = choice);
                      } else {
                        unawaited(_removeDocument(document));
                      }
                    },
                    itemBuilder: (_) => [
                      for (final q in const [
                        DocumentQualification.purchaseProof,
                        DocumentQualification.other,
                      ])
                        CheckedPopupMenuItem<Object>(
                          value: q,
                          checked: document.qualification == q,
                          child: Text(AppStrings.documentQualificationLabel(q)),
                        ),
                      const PopupMenuDivider(),
                      PopupMenuItem<Object>(
                        value: false,
                        child: Text(
                          document.record == null
                              ? AppStrings.removeDocument
                              : AppStrings.documentDissociate,
                        ),
                      ),
                    ],
                  ),
                ),
              Wrap(
                spacing: 8,
                children: [
                  AnalysisAddDocumentButton(
                    onAdd: (q) => unawaited(_addDocument(q)),
                  ),
                  TextButton.icon(
                    onPressed: _saving ? null : () => unawaited(_linkPending()),
                    icon: const Icon(Icons.link, size: 18),
                    label: const Text(AppStrings.documentLinkPending),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool amount = false,
  }) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: TextField(
      controller: controller,
      enabled: !_saving,
      keyboardType: amount
          ? const TextInputType.numberWithOptions(decimal: true, signed: true)
          : TextInputType.text,
      decoration: InputDecoration(labelText: label),
      onChanged: (_) => setState(() {}),
    ),
  );

  Widget _lineCard(_LineEntry line) {
    final subject = line.subjectId;
    final node = subject == null ? null : widget.view.snapshot.nodes[subject];
    final name = subject == null
        ? AppStrings.analysisUnattributed
        : [
            inventoryDisplayName(widget.view.names[subject] ?? ''),
            if (node != null && !node.isActive)
              node.ended
                  ? AppStrings.analysisSubjectEnded
                  : AppStrings.analysisSubjectWithdrawn,
          ].join(' · ');
    final focused = subject != null && subject == widget.subjectNodeId;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: focused
              ? InventoryColors.accent
              : InventoryColors.mutedText.withValues(alpha: 0.35),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      alignment: Alignment.centerLeft,
                      padding: EdgeInsets.zero,
                    ),
                    onPressed: _saving
                        ? null
                        : () => unawaited(_chooseSubject(line)),
                    child: Text(
                      '${AppStrings.analysisLineSubject} : $name',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                if (subject != null)
                  IconButton(
                    tooltip: AppStrings.analysisUnattributed,
                    icon: const Icon(Icons.link_off, size: 20),
                    onPressed: () => setState(() => line.subjectId = null),
                  ),
                IconButton(
                  tooltip: AppStrings.analysisRemoveLine,
                  icon: const Icon(Icons.delete_outline, size: 20),
                  onPressed: () => setState(() {
                    _lines.remove(line);
                    _removedLines.add(line);
                  }),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _field(line.description, AppStrings.analysisDescription),
                  _field(line.reference, AppStrings.analysisReference),
                  Row(
                    children: [
                      Expanded(
                        child: _field(
                          line.quantity,
                          AppStrings.analysisQuantity,
                          amount: true,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _field(line.unit, AppStrings.analysisUnit),
                      ),
                    ],
                  ),
                  _field(
                    line.unitAmount,
                    AppStrings.analysisUnitAmount,
                    amount: true,
                  ),
                  _field(
                    line.lineAmount,
                    AppStrings.analysisLineAmount,
                    amount: true,
                  ),
                  _field(
                    line.lineTax,
                    AppStrings.analysisLineTax,
                    amount: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 4),
    child: Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
    ),
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(
      text,
      style: TextStyle(fontSize: 12, color: InventoryColors.mutedText),
    ),
  );
}
