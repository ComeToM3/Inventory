import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/domain/analysis/analysis_records.dart';
import '../core/domain/analysis/analysis_view.dart';
import '../core/domain/inventory_engine.dart';
import '../core/domain/inventory_exception.dart';
import '../core/domain/inventory_models.dart';
import '../core/domain/inventory_name.dart';
import '../core/domain/permanent_roots.dart';
import '../core/domain/stock_quantity.dart';
import '../core/domain/system_locations.dart';
import '../core/media/goods_document_store.dart';
import '../core/media/goods_photo_store.dart';
import 'app_strings.dart';
import 'discard_changes_dialog.dart';
import 'document_opening.dart';
import 'document_picking.dart';
import 'goods_documents_field.dart';
import 'goods_main_photo_field.dart';
import 'inventory_action_bar.dart';
import 'inventory_icon_picker_sheet.dart';
import 'inventory_parent_field.dart';
import 'inventory_thumb_layout.dart';
import 'inventory_tree_controller.dart';
import 'inventory_ui.dart';
import 'inventory_valuation_field.dart';
import 'purchase_acquire_screen.dart';
import 'stock_history_screen.dart';
import 'inventory_dialog.dart';

/// Creation and modification sheet (DEV-19 / DEV-25).
///
/// Pass [existing] to open the same UI in edit mode.
class InventoryCreationScreen extends StatefulWidget {
  const InventoryCreationScreen({
    super.key,
    required this.controller,
    required this.type,
    this.initialParent,
    this.assistPosition = false,
    this.existing,
    this.goodsController,
    this.stockController,
  });

  final InventoryTreeController controller;
  final NodeType type;
  final InventoryNode? initialParent;

  /// [initialParent] is only a default (no contextual parent chosen): the
  /// name typed may preselect a fitting position (ENV-04).
  final bool assistPosition;
  final InventoryNode? existing;
  final InventoryTreeController? goodsController;
  final InventoryTreeController? stockController;

  @override
  State<InventoryCreationScreen> createState() =>
      _InventoryCreationScreenState();
}

class _InventoryCreationScreenState extends State<InventoryCreationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _nameFocus = FocusNode();
  final _valueController = TextEditingController();
  late InventoryNode? _parent;
  late InventoryNode? _baselineParent;
  late InventoryNode? _initialParent;
  var _quantity = InventoryEngineDefaults.quantity;
  var _initialQuantity = InventoryEngineDefaults.quantity;
  var _valuationMode = InventoryValuationMode.none;
  var _initialValuationMode = InventoryValuationMode.none;
  var _initialName = '';
  var _initialValue = '';
  final _stockReferenceController = TextEditingController();
  var _initialStockReference = '';
  var _stockLevel = StockLevel.full;
  var _initialStockLevel = StockLevel.full;
  final _targetPriceController = TextEditingController();
  var _initialTargetPrice = '';
  /// Present only when a reminder already exists (V4-05-C5 fiche frequency).
  /// Hidden legacy field (UX-CORR-03): kept in memory so saves do not wipe
  /// it. The V4 purchase fields are never written by an edit (V5-DEV-04).
  String? _preservedBarcodeRef;
  var _objective = ItemObjective.none;
  var _initialObjective = ItemObjective.none;
  final _photoStore = GoodsPhotoStore();
  final _documentStore = GoodsDocumentStore();
  final _imagePicker = ImagePicker();
  String? _savedPhotoRelPath;
  String? _initialPhotoRelPath;
  File? _savedPhotoFile;
  File? _pendingTempPhoto;
  var _removeSavedPhoto = false;
  var _photoBusy = false;
  final _savedDocuments = <NodeDocument>[];
  final _pendingDocuments = <PendingDocumentCopy>[];
  final _removedDocumentIds = <String>{};

  /// Qualification chosen on add, by pending temp path (R1).
  final _pendingQualifications = <String, DocumentQualification>{};

  /// Requalified saved documents, applied at validation.
  final _requalified = <String, DocumentQualification>{};

  /// Read lazily to tell which goods a document change takes out of
  /// Analyse; never written from here.
  AnalysisView? _analysisView;
  var _documentsBusy = false;
  String? _manualIconKey;
  String? _initialIconKey;
  var _saving = false;
  var _createdOnce = false;
  var _ready = true;
  late NodeType _itemKind;
  late NodeType _initialItemKind;
  String? _errorMessage;

  bool get _isEdit => widget.existing != null;

  bool get _isPermanentRoot =>
      _isEdit && PermanentRoots.isPermanentId(widget.existing!.id);

  bool get _isSystemLocation =>
      _isEdit && SystemLocations.isSystemId(widget.existing!.id);

  /// Structural identity locked (Inventaire or « À classer »).
  bool get _isProtectedLocation => _isPermanentRoot || _isSystemLocation;

  bool get _isStock => widget.controller.space == InventorySpace.stock;

  bool get _isToBuy => widget.controller.space == InventorySpace.toBuy;

  bool get _isItem => widget.type.isItem;

  bool get _isStockProduct =>
      _isStock &&
      (_isEdit ? widget.existing!.type == NodeType.item : widget.type == NodeType.item);

  bool get _isToBuyNeed =>
      _isToBuy &&
      (_isEdit ? widget.existing!.type == NodeType.item : widget.type == NodeType.item);

  bool get _supportsItemKind => _isItem && !_isStock && !_isToBuy;

  bool get _supportsQuickLocation => _isItem;

  /// ENV-04: position preselected from the name, Biens and Stock creation.
  bool get _assistsPosition =>
      widget.assistPosition && !_isEdit && !_isToBuy;

  bool get _supportsContinue => _isItem && !_isEdit;


  /// M4.1-B advanced fields are goods-only (no Stock / À acheter changes).
  bool get _supportsGoodsAdvancedFields =>
      !_isStock && !_isToBuy && _effectiveType.isItem;

  File? get _photoPreviewFile {
    if (_pendingTempPhoto != null) return _pendingTempPhoto;
    if (_removeSavedPhoto) return null;
    return _savedPhotoFile;
  }

  bool get _photoHasChanges =>
      _pendingTempPhoto != null ||
      _removeSavedPhoto ||
      _savedPhotoRelPath != _initialPhotoRelPath;

  bool get _documentsHasChanges =>
      _pendingDocuments.isNotEmpty ||
      _removedDocumentIds.isNotEmpty ||
      _savedDocuments.any(
        (doc) => (_requalified[doc.id] ?? doc.qualification) != doc.qualification,
      );

  List<GoodsDocumentListItem> get _documentItems {
    final items = <GoodsDocumentListItem>[
      for (final doc in _savedDocuments)
        if (!_removedDocumentIds.contains(doc.id))
          GoodsDocumentListItem.saved(
            doc,
            qualification: _requalified[doc.id] ?? doc.qualification,
          ),
    ];
    for (var i = 0; i < _pendingDocuments.length; i++) {
      final pending = _pendingDocuments[i];
      items.add(
        GoodsDocumentListItem(
          key: 'pending-$i-${pending.tempFile.path}',
          displayName: pending.displayName,
          mimeType: pending.mimeType,
          byteSize: pending.byteSize,
          qualification:
              _pendingQualifications[pending.tempFile.path] ??
              DocumentQualification.unqualified,
          pendingTempPath: pending.tempFile.path,
        ),
      );
    }
    return items;
  }

  /// Goods item/container form (not Stock / À acheter / location).
  bool get _isGoodsItemForm => _supportsGoodsAdvancedFields;

  Widget _buildGoodsNameField() {
    return SizedBox(
      height: valuationControlHeight,
      child: TextFormField(
        key: const ValueKey('creation-name'),
        controller: _nameController,
        focusNode: _nameFocus,
        autofocus: !_isEdit,
        enabled: !_saving && !_isSystemLocation,
        keyboardType: TextInputType.text,
        textInputAction: TextInputAction.done,
        textCapitalization: TextCapitalization.sentences,
        maxLength: _isEdit &&
                _initialName.trim().length > InventoryName.maxLength
            ? _initialName.trim().length
            : InventoryName.maxLength,
        style: Theme.of(context).textTheme.bodyLarge,
        decoration: InputDecoration(
          // Title sits above the field (UX-CORR-06) — same pattern as Position.
          counterText: '',
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          prefixIconConstraints: const BoxConstraints(
            minWidth: valuationControlHeight,
            minHeight: valuationControlHeight,
            maxWidth: valuationControlHeight,
            maxHeight: valuationControlHeight,
          ),
          prefixIcon: IconButton(
            tooltip: _manualIconKey == null
                ? AppStrings.chooseIcon
                : AppStrings.iconManual,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(
              width: valuationControlHeight,
              height: valuationControlHeight,
            ),
            onPressed: _saving ? null : () => unawaited(_pickIcon()),
            icon: Icon(
              inventoryIconForName(
                name: _nameController.text,
                type: _effectiveType,
                manualKey: _manualIconKey,
              ),
            ),
          ),
        ),
        validator: (value) {
          final raw = value?.trim() ?? '';
          if (raw.isEmpty) return AppStrings.nameRequired;
          if (raw.length > InventoryName.maxLength &&
              raw != _initialName.trim()) {
            return AppStrings.nameTooLong(InventoryName.maxLength);
          }
          return null;
        },
        onChanged: (_) {
          setState(() {
            if (_errorMessage != null) {
              _errorMessage = null;
            }
          });
        },
      ),
    );
  }

  /// Trailing column width shared by Contenant and position `+` (UX-CORR-06).
  static const _goodsTrailingWidth = 88.0;

  static const _goodsLabelControlGap = 6.0;

  Widget _buildContainerToggle() {
    return SizedBox(
      width: _goodsTrailingWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppStrings.isContainerLabel,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: _goodsLabelControlGap),
          SizedBox(
            height: valuationControlHeight,
            width: _goodsTrailingWidth,
            child: Center(
              child: Switch(
                value: _itemKind == NodeType.itemContainer,
                onChanged: _saving
                    ? null
                    : (value) {
                        if (!value &&
                            _parent != null &&
                            PermanentRoots.isPermanentId(_parent!.id)) {
                          setState(() {
                            _errorMessage =
                                AppStrings.permanentRootRejectsSimpleItem;
                          });
                          return;
                        }
                        setState(() {
                          _itemKind =
                              value ? NodeType.itemContainer : NodeType.item;
                          _errorMessage = null;
                        });
                      },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildObjectiveControl() {
    // Explicit exclusive choices — default remains [ItemObjective.none].
    return SizedBox(
      height: valuationControlHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final objective in ItemObjective.values) ...[
            if (objective != ItemObjective.values.first) const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                style: inventoryGoodsOutlinedStyle(
                  selected: _objective == objective,
                ),
                onPressed: _saving
                    ? null
                    : () => setState(() {
                          _objective = objective;
                          _errorMessage = null;
                        }),
                child: Text(
                  AppStrings.labelForObjective(objective),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> get _goodsMediaChildren => [
        GoodsMainPhotoField(
          previewFile: _photoPreviewFile,
          enabled: !_saving,
          busy: _photoBusy || _documentsBusy,
          onPickGallery: () => unawaited(_pickPhoto(ImageSource.gallery)),
          onPickCamera: () => unawaited(_pickPhoto(ImageSource.camera)),
          onPickDocument: (qualification) =>
              unawaited(_pickDocument(qualification)),
          onRemove: () => unawaited(_confirmRemovePhoto()),
        ),
        if (_documentItems.isNotEmpty || _documentsBusy) ...[
          const SizedBox(height: 12),
          GoodsDocumentsField(
            documents: _documentItems,
            enabled: !_saving,
            busy: _documentsBusy,
            onOpen: (item) => unawaited(_openDocument(item)),
            onRemove: (item) => unawaited(_confirmRemoveDocument(item)),
            onQualify: (item, qualification) =>
                unawaited(_requalifyDocument(item, qualification)),
          ),
        ],
      ];

  /// Resolved type for goods item/container toggle (UX-01).
  NodeType get _effectiveType =>
      _supportsItemKind ? _itemKind : widget.type;

  bool get _advancedHasChanges =>
      _supportsGoodsAdvancedFields &&
      (_objective != _initialObjective ||
          _photoHasChanges ||
          _documentsHasChanges);

  bool get _iconHasChanges => _manualIconKey != _initialIconKey;

  /// Compares a text field by its interpreted value, so formatting-only
  /// edits ("5,0" for "5,00", surrounding spaces) are not changes; input
  /// that cannot be interpreted always counts as a change.
  static bool _valueChanged(
    String current,
    String initial,
    Object? Function(String) parse,
  ) {
    final now = current.trim();
    final before = initial.trim();
    if (now == before) return false;
    final parsed = now.isEmpty ? null : parse(now);
    return parsed == null || parsed != parse(before);
  }

  bool get _valuationValueChanged => _valueChanged(
    _valueController.text,
    _initialValue,
    _valuationMode == InventoryValuationMode.financial
        ? parseCadCents
        : int.tryParse,
  );

  /// In edit mode, whether saving would change stored values. Drives both
  /// the discard confirmation and the no-write close of an unchanged fiche.
  bool get _hasChanges {
    if (_isEdit) {
      return _nameController.text.trim() != _initialName.trim() ||
          _parent?.id != _initialParent?.id ||
          (_supportsItemKind && _itemKind != _initialItemKind) ||
          (_isStockProduct &&
              (_valueChanged(
                    _stockReferenceController.text,
                    _initialStockReference,
                    int.tryParse,
                  ) ||
                  _stockLevel != _initialStockLevel)) ||
          (_isToBuyNeed &&
              (_quantity != _initialQuantity ||
                  _valueChanged(
                    _targetPriceController.text,
                    _initialTargetPrice,
                    parseCadCents,
                  ))) ||
          (_isItem &&
              !_isStockProduct &&
              !_isToBuyNeed &&
              (_quantity != _initialQuantity ||
                  _valuationMode != _initialValuationMode ||
                  _valuationValueChanged)) ||
          _advancedHasChanges ||
          _iconHasChanges;
    }
    return _nameController.text.isNotEmpty ||
        _parent?.id != _baselineParent?.id ||
        (_supportsItemKind && _itemKind != _initialItemKind) ||
        (_isStockProduct &&
            (_stockReferenceController.text.isNotEmpty ||
                _stockLevel != StockLevel.full)) ||
        (_isToBuyNeed &&
            (_quantity != InventoryEngineDefaults.quantity ||
                _targetPriceController.text.isNotEmpty)) ||
        _iconHasChanges ||
        (_isItem &&
            !_isStockProduct &&
            !_isToBuyNeed &&
            (_quantity != InventoryEngineDefaults.quantity ||
                _valuationMode != _initialValuationMode ||
                _valueController.text != _initialValue)) ||
        _advancedHasChanges;
  }

  String get _title {
    if (_isEdit) {
      if (_isStockProduct) {
        return '${AppStrings.edit} ${AppStrings.stockProductType}';
      }
      if (_isToBuyNeed) {
        return '${AppStrings.edit} ${AppStrings.needType}';
      }
      return '${AppStrings.edit} ${AppStrings.labelForNodeType(_effectiveType)}';
    }
    if (_isStockProduct) return AppStrings.newStockProductTitle;
    if (_isToBuyNeed) return AppStrings.newNeedTitle;
    return switch (widget.type) {
      NodeType.location => AppStrings.newLocationTitle,
      NodeType.item || NodeType.itemContainer => AppStrings.newItemTitle,
    };
  }

  @override
  void initState() {
    super.initState();
    _parent = widget.initialParent;
    _baselineParent = widget.initialParent;
    _initialParent = widget.initialParent;
    _itemKind = widget.type.isItem ? widget.type : NodeType.item;
    if (_supportsItemKind &&
        _parent != null &&
        PermanentRoots.isPermanentId(_parent!.id) &&
        _itemKind == NodeType.item) {
      _itemKind = NodeType.itemContainer;
    }
    _initialItemKind = _itemKind;
    if (_isEdit) {
      _ready = false;
      // §3.8 / ACT-07: first full-sheet open clears the indicator (even if cancelled).
      unawaited(_clearAwaitingSheetConsultation());
      unawaited(_loadExisting());
    } else {
      if (_supportsItemKind) {
        // UX-01: financial mode with 0 $ by default for new goods.
        _valuationMode = InventoryValuationMode.financial;
        _initialValuationMode = InventoryValuationMode.financial;
        _valueController.text = '0';
        _initialValue = '0';
      }
      _scheduleNameFocus();
    }
  }

  void _scheduleNameFocus() {
    if (_isEdit) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _isEdit || !_ready) return;
      _nameFocus.requestFocus();
    });
  }


  Future<void> _clearAwaitingSheetConsultation() async {
    final existing = widget.existing;
    if (existing == null || !existing.awaitingSheetConsultation) return;
    try {
      await widget.controller.markSheetConsulted(existing.id);
    } catch (_) {
      // Non-blocking: consultation UI must still open.
    }
  }

  Future<void> _loadExisting() async {
    final existing = widget.existing!;
    try {
      final details = await widget.controller.readNodeDetails(existing.id);
      if (!mounted) return;
      final node = details.node;
      final path = details.path;
      _initialName = node.name;
      _nameController.text = _initialName;
      _initialIconKey = node.iconKey;
      _manualIconKey = node.iconKey;
      if (node.type.isItem) {
        _itemKind = node.type;
        _initialItemKind = node.type;
      }
      _initialParent = path.length > 1 ? path[path.length - 2] : null;
      _parent = _initialParent;
      _baselineParent = _initialParent;
      if (_supportsGoodsAdvancedFields) {
        _preservedBarcodeRef = node.barcodeRef;
        _initialObjective = node.objective;
        _objective = _initialObjective;
        _initialPhotoRelPath = node.photoRelPath;
        _savedPhotoRelPath = node.photoRelPath;
        _removeSavedPhoto = false;
        _pendingTempPhoto = null;
        _savedPhotoFile = await _photoStore.resolve(node.photoRelPath);
        final docs = await widget.controller.listNodeDocuments(node.id);
        if (!mounted) return;
        _savedDocuments
          ..clear()
          ..addAll(docs);
        _pendingDocuments.clear();
        _pendingQualifications.clear();
        _removedDocumentIds.clear();
        _requalified.clear();
        _analysisView = null;
      }
      if (node.isStockProduct) {
        _initialStockReference =
            node.stockReference == null ? '' : '${node.stockReference}';
        _stockReferenceController.text = _initialStockReference;
        _stockLevel = node.stockLevel ?? StockLevel.full;
        _initialStockLevel = _stockLevel;
      } else if (node.isToBuyNeed) {
        _initialQuantity = node.quantity ?? InventoryEngineDefaults.quantity;
        _quantity = _initialQuantity;
        final target = node.targetPriceCents;
        if (target == null) {
          _initialTargetPrice = '';
        } else {
          _initialTargetPrice =
              '${target ~/ 100},${(target % 100).toString().padLeft(2, '0')}';
        }
        _targetPriceController.text = _initialTargetPrice;
      } else {
        _initialQuantity = node.quantity ?? InventoryEngineDefaults.quantity;
        _quantity = _initialQuantity;
        switch (node.valuation) {
          case FinancialValuation(:final unitCents):
            _initialValuationMode = InventoryValuationMode.financial;
            _initialValue =
                '${unitCents ~/ 100},${(unitCents % 100).toString().padLeft(2, '0')}';
          case SentimentalValuation(:final rating):
            _initialValuationMode = InventoryValuationMode.sentimental;
            _initialValue = '$rating';
          case null:
            _initialValuationMode = InventoryValuationMode.none;
            _initialValue = '';
        }
        _valuationMode = _initialValuationMode;
        _valueController.text = _initialValue;
      }
      setState(() => _ready = true);
    } on Exception {
      if (!mounted) return;
      setState(() {
        _ready = true;
        _errorMessage = AppStrings.detailsReadError;
      });
    }
  }

  @override
  void dispose() {
    unawaited(_photoStore.deleteTemp(_pendingTempPhoto));
    for (final pending in _pendingDocuments) {
      unawaited(_documentStore.deleteTemp(pending.tempFile));
    }
    _nameController.dispose();
    _nameFocus.dispose();
    _valueController.dispose();
    _stockReferenceController.dispose();
    _targetPriceController.dispose();
    super.dispose();
  }

  void _onStockLevelChanged(StockLevel next) {
    if (_saving) return;
    setState(() {
      _stockLevel = next;
      _errorMessage = null;
    });
  }

  Future<void> _pickIcon() async {
    if (_saving) return;
    final selected = await showInventoryIconPickerSheet(
      context: context,
      name: _nameController.text,
      type: _effectiveType,
      currentManualKey: _manualIconKey,
    );
    if (!mounted || selected == null) return;
    setState(() {
      _manualIconKey = selected.isEmpty ? null : selected;
      _errorMessage = null;
    });
  }

  /// The add choice is the qualification (V5-REF-06-C1 §3.5, R1).
  Future<void> _pickDocument(DocumentQualification qualification) async {
    if (_saving || _documentsBusy || !_supportsGoodsAdvancedFields) return;
    setState(() {
      _documentsBusy = true;
      _errorMessage = null;
    });
    try {
      final pending = await pickPendingDocument(_documentStore);
      if (!mounted) {
        if (pending != null) await _documentStore.deleteTemp(pending.tempFile);
        return;
      }
      setState(() {
        if (pending != null) {
          _pendingDocuments.add(pending);
          _pendingQualifications[pending.tempFile.path] = qualification;
        }
        _documentsBusy = false;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _documentsBusy = false;
        _errorMessage = documentPickErrorMessage(error);
      });
    }
  }

  /// Goods of Analyse that the sheet's document state would take out,
  /// beyond those it already takes out (confirmed earlier).
  Future<List<String>> _newlyLeavingAnalysis({
    Set<String> removing = const {},
    Map<String, DocumentQualification> requalifying = const {},
    bool droppingPendingProof = false,
  }) async {
    final existing = widget.existing;
    if (existing == null || !_supportsGoodsAdvancedFields) return const [];
    final AnalysisView view;
    try {
      view = _analysisView ??= await widget.controller.engine.loadAnalysisView();
    } on Object {
      // Analyse unreadable: the change itself stays possible.
      return const [];
    }
    final pendingProofs = _pendingDocuments
        .where(
          (p) =>
              _pendingQualifications[p.tempFile.path] ==
              DocumentQualification.purchaseProof,
        )
        .length;
    Set<String> leaving(
      Set<String> removed,
      Map<String, DocumentQualification> requalified,
      int proofs,
    ) => view.projection.goodsLeavingWith(
      removedLinkIds: {
        for (final link in view.snapshot.links)
          if (link.nodeId == existing.id && removed.contains(link.documentId))
            link.id,
      },
      requalified: requalified,
      newProofGoodIds: proofs > 0 ? {existing.id} : const {},
    );
    final before = leaving(_removedDocumentIds, _requalified, pendingProofs);
    final after = leaving(
      {..._removedDocumentIds, ...removing},
      {..._requalified, ...requalifying},
      pendingProofs - (droppingPendingProof ? 1 : 0),
    );
    return [
      for (final id in after.difference(before))
        inventoryDisplayName(view.names[id] ?? ''),
    ];
  }

  Future<bool> _confirmLeaving(List<String> names) async {
    if (names.isEmpty) return true;
    return confirmInventoryAction(
      context,
      title: AppStrings.analysisLeavingTitle,
      message: AppStrings.analysisLeavingSentence(names),
      confirmLabel: AppStrings.analysisContinue,
    );
  }

  Future<void> _requalifyDocument(
    GoodsDocumentListItem item,
    DocumentQualification qualification,
  ) async {
    if (_saving || _documentsBusy || item.qualification == qualification) {
      return;
    }
    final saved = item.saved;
    final pendingPath = item.pendingTempPath;
    if (saved != null) {
      final leaving = await _newlyLeavingAnalysis(
        requalifying: {saved.id: qualification},
      );
      if (!mounted || !await _confirmLeaving(leaving) || !mounted) return;
    }
    setState(() {
      if (saved != null) {
        _requalified[saved.id] = qualification;
      } else if (pendingPath != null) {
        _pendingQualifications[pendingPath] = qualification;
      }
      _errorMessage = null;
    });
  }

  Future<void> _openDocument(GoodsDocumentListItem item) async {
    final DocumentOpenOutcome outcome;
    if (item.saved != null) {
      outcome = await openStoredDocument(
        item.saved!.relPath,
        item.mimeType,
        store: _documentStore,
      );
    } else {
      final temp = item.pendingTempPath;
      outcome = await openDocumentFile(
        temp == null ? null : File(temp),
        item.mimeType,
      );
    }
    final message = documentOpenMessage(outcome);
    if (!mounted || message == null) return;
    setState(() => _errorMessage = message);
  }

  /// A saved document is dissociated, never deleted (I7); a pending copy
  /// is simply withdrawn from the sheet.
  Future<void> _confirmRemoveDocument(GoodsDocumentListItem item) async {
    if (_saving || _documentsBusy) return;
    final saved = item.saved;
    final leaving = await _newlyLeavingAnalysis(
      removing: {?saved?.id},
      droppingPendingProof:
          saved == null &&
          item.qualification == DocumentQualification.purchaseProof,
    );
    if (!mounted) return;
    final confirmed = await confirmInventoryAction(
      context,
      title: saved != null
          ? AppStrings.documentDissociateTitle
          : AppStrings.removeDocumentConfirmTitle,
      message: [
        saved != null
            ? AppStrings.documentDissociateSheetBody
            : AppStrings.removeDocumentConfirmBody,
        if (leaving.isNotEmpty) AppStrings.analysisLeavingSentence(leaving),
      ].join('\n\n'),
      confirmLabel: saved != null
          ? AppStrings.documentDissociate
          : AppStrings.removeDocument,
    );
    if (!mounted || !confirmed) return;
    if (saved != null) {
      setState(() {
        _removedDocumentIds.add(saved.id);
        _errorMessage = null;
      });
      return;
    }
    PendingDocumentCopy? removed;
    setState(() {
      final index = _pendingDocuments.indexWhere(
        (pending) => pending.tempFile.path == item.pendingTempPath,
      );
      if (index >= 0) {
        removed = _pendingDocuments.removeAt(index);
        _pendingQualifications.remove(item.pendingTempPath);
      }
      _errorMessage = null;
    });
    final discarded = removed;
    if (discarded != null) {
      await _documentStore.deleteTemp(discarded.tempFile);
    }
  }

  /// Builds the document set to save, copying pending documents into the
  /// permanent directory. New permanent paths are added to [promoted] so a
  /// failed save can delete them; pending temps stay until commit.
  Future<List<NodeDocumentWrite>> _commitDocumentsForSave(
    List<String> promoted,
  ) async {
    final writes = <NodeDocumentWrite>[];
    for (final doc in _savedDocuments) {
      if (_removedDocumentIds.contains(doc.id)) continue;
      writes.add(
        NodeDocumentWrite(
          existingId: doc.id,
          displayName: doc.displayName,
          relPath: doc.relPath,
          mimeType: doc.mimeType,
          byteSize: doc.byteSize,
          qualification: _requalified[doc.id],
        ),
      );
    }
    for (final pending in _pendingDocuments) {
      final relPath = await _documentStore.promoteTemp(pending);
      promoted.add(relPath);
      writes.add(
        NodeDocumentWrite(
          displayName: pending.displayName,
          relPath: relPath,
          mimeType: pending.mimeType,
          byteSize: pending.byteSize,
          contentSha256: pending.contentSha256,
          qualification: _pendingQualifications[pending.tempFile.path],
        ),
      );
    }
    return writes;
  }

  Future<void> _pickPhoto(ImageSource source) async {
    if (_saving || _photoBusy || !_supportsGoodsAdvancedFields) return;
    setState(() {
      _photoBusy = true;
      _errorMessage = null;
    });
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        // Bound early so we never decode a multi-megapixel original ourselves.
        maxWidth: GoodsPhotoStore.maxLongSide.toDouble(),
        maxHeight: GoodsPhotoStore.maxLongSide.toDouble(),
        imageQuality: 95,
        requestFullMetadata: false,
      );
      if (!mounted || picked == null) {
        if (mounted) setState(() => _photoBusy = false);
        return;
      }
      final optimized = await _photoStore.optimizeToTemp(picked.path);
      if (!mounted) {
        await _photoStore.deleteTemp(optimized);
        return;
      }
      final previousPending = _pendingTempPhoto;
      setState(() {
        _pendingTempPhoto = optimized;
        _removeSavedPhoto = false;
        _photoBusy = false;
      });
      await _photoStore.deleteTemp(previousPending);
    } on Exception catch (error) {
      if (!mounted) return;
      final denied = error.toString().toLowerCase().contains('permission');
      setState(() {
        _photoBusy = false;
        _errorMessage =
            denied ? AppStrings.photoPermissionDenied : AppStrings.photoError;
      });
    }
  }

  Future<void> _confirmRemovePhoto() async {
    if (_saving || _photoBusy) return;
    final confirmed = await confirmInventoryAction(
      context,
      title: AppStrings.removePhotoConfirmTitle,
      message: AppStrings.removePhotoConfirmBody,
      confirmLabel: AppStrings.removePhoto,
    );
    if (!mounted || !confirmed) return;
    final pending = _pendingTempPhoto;
    setState(() {
      _pendingTempPhoto = null;
      _removeSavedPhoto = true;
      _errorMessage = null;
    });
    await _photoStore.deleteTemp(pending);
  }

  Future<String?> _commitPhotoForSave({required String? previousRelPath}) async {
    if (!_supportsGoodsAdvancedFields) return null;
    if (_pendingTempPhoto != null) {
      return _photoStore.promoteTemp(_pendingTempPhoto!);
    }
    if (_removeSavedPhoto) return null;
    return previousRelPath ?? _savedPhotoRelPath;
  }

  int? get _parsedStockReference {
    final raw = _stockReferenceController.text.trim();
    if (raw.isEmpty) return null;
    return int.tryParse(raw);
  }

  int? get _parsedTargetPriceCents {
    final raw = _targetPriceController.text.trim();
    if (raw.isEmpty) return null;
    return parseCadCents(raw);
  }

  Future<void> _discardPendingMedia() async {
    final photo = _pendingTempPhoto;
    _pendingTempPhoto = null;
    await _photoStore.deleteTemp(photo);
    final docs = List<PendingDocumentCopy>.from(_pendingDocuments);
    _pendingDocuments.clear();
    for (final pending in docs) {
      await _documentStore.deleteTemp(pending.tempFile);
    }
  }

  /// After a committed save the pending temps are no longer needed.
  Future<void> _releaseCommittedTemps() => _discardPendingMedia();

  /// After a failed save, deletes the permanent copies made for it (never
  /// referenced) and keeps the pending temps so the fiche can retry.
  Future<void> _deleteUncommittedCopies({
    required String? promotedPhoto,
    required String? previousPhoto,
    required List<String> promotedDocPaths,
  }) async {
    if (promotedPhoto != null && promotedPhoto != previousPhoto) {
      await _photoStore.deleteRel(promotedPhoto);
    }
    for (final path in promotedDocPaths) {
      await _documentStore.deleteRel(path);
    }
  }

  Future<void> _cancel() async {
    if (_saving) return;
    if (_hasChanges) {
      final discard = await confirmDiscardChanges(
        context,
        title: _isEdit ? AppStrings.editDiscardTitle : AppStrings.discardTitle,
      );
      if (!mounted || !discard) return;
    }
    await _discardPendingMedia();
    if (mounted) Navigator.pop(context, _isEdit ? false : _createdOnce);
  }

  Future<void> _quickCreateLocation() async {
    if (_saving) return;
    final created = await Navigator.of(context).push<Object?>(
      MaterialPageRoute(
        builder: (_) => InventoryCreationScreen(
          controller: widget.controller,
          type: NodeType.location,
          initialParent: _parent,
          goodsController: widget.goodsController,
        ),
      ),
    );
    if (!mounted || created is! InventoryNode) return;
    setState(() {
      _parent = created;
      _errorMessage = null;
    });
  }

  void _toggleValuation(InventoryValuationMode mode) {
    setState(() {
      if (_valuationMode == mode) {
        _valuationMode = InventoryValuationMode.none;
        _valueController.clear();
      } else {
        _valuationMode = mode;
        if (mode == InventoryValuationMode.financial) {
          if (_valueController.text.trim().isEmpty) {
            _valueController.text = '0';
          }
        } else {
          _valueController.clear();
        }
      }
      _errorMessage = null;
    });
  }

  NodeValuation? get _valuation {
    if (!_isItem || _valuationMode == InventoryValuationMode.none) return null;
    final raw = _valueController.text.trim();
    switch (_valuationMode) {
      case InventoryValuationMode.none:
        return null;
      case InventoryValuationMode.financial:
        // UX-01: empty amount stores 0 $.
        if (raw.isEmpty) return const FinancialValuation(0);
        final cents = parseCadCents(raw);
        if (cents != null) return FinancialValuation(cents);
        final normalized = raw.replaceAll(',', '.');
        final parts = normalized.split('.');
        final whole = int.tryParse(parts[0]);
        if (whole == null || whole < 0) return null;
        var parsedCents = whole * 100;
        if (parts.length > 1) {
          final frac = parts[1].padRight(2, '0').substring(0, 2);
          final parsed = int.tryParse(frac);
          if (parsed == null) return null;
          parsedCents += parsed;
        }
        return FinancialValuation(parsedCents);
      case InventoryValuationMode.sentimental:
        if (raw.isEmpty) return null;
        final rating = int.tryParse(raw);
        if (rating == null ||
            rating < SentimentalValuation.minRating ||
            rating > SentimentalValuation.maxRating) {
          return null;
        }
        return SentimentalValuation(rating);
    }
  }

  String? _validateBeforeSave() {
    if (!_formKey.currentState!.validate()) {
      final raw = _nameController.text.trim();
      if (raw.isEmpty) return AppStrings.nameRequired;
      if (raw.length > InventoryName.maxLength && raw != _initialName.trim()) {
        return AppStrings.nameTooLong(InventoryName.maxLength);
      }
      return AppStrings.nameRequired;
    }
    if (_parent == null && !_isPermanentRoot) {
      return AppStrings.parentRequired;
    }
    if (_isStockProduct) {
      final raw = _stockReferenceController.text.trim();
      if (raw.isNotEmpty &&
          (_parsedStockReference == null || _parsedStockReference! < 1)) {
        return AppStrings.stockReferenceInvalid;
      }
      return null;
    }
    if (_isToBuyNeed) {
      final raw = _targetPriceController.text.trim();
      if (raw.isNotEmpty && _parsedTargetPriceCents == null) {
        return AppStrings.amountInvalid;
      }
      return null;
    }
    if (!_isItem) return null;
    switch (_valuationMode) {
      case InventoryValuationMode.none:
        return null;
      case InventoryValuationMode.financial:
        if (_valuation == null) {
          return AppStrings.amountInvalid;
        }
        return null;
      case InventoryValuationMode.sentimental:
        if (_valueController.text.trim().isEmpty || _valuation == null) {
          return AppStrings.sentimentalRequired;
        }
        return null;
    }
  }

  Future<InventoryNode?> _persistCreate() async {
    final validationError = _validateBeforeSave();
    if (validationError != null) {
      setState(() => _errorMessage = validationError);
      return null;
    }
    setState(() {
      _saving = true;
      _errorMessage = null;
    });
    String? promotedPhoto;
    final promotedDocPaths = <String>[];
    final InventoryNode node;
    try {
      promotedPhoto = await _commitPhotoForSave(previousRelPath: null);
      final documents = _supportsGoodsAdvancedFields
          ? await _commitDocumentsForSave(promotedDocPaths)
          : const <NodeDocumentWrite>[];
      node = await widget.controller.createNodeAt(
        name: _nameController.text,
        type: _effectiveType,
        parentId: _parent?.id,
        quantity: _isItem && !_isStock ? _quantity : null,
        valuation: _isStock || _isToBuy ? null : _valuation,
        stockReference: _isStockProduct ? _parsedStockReference : null,
        targetPriceCents: _isToBuyNeed ? _parsedTargetPriceCents : null,
        barcodeRef: null,
        purchaseDate: null,
        purchasePriceCents: null,
        purchasePlace: null,
        objective: _supportsGoodsAdvancedFields
            ? _objective
            : ItemObjective.none,
        photoRelPath: promotedPhoto,
        iconKey: _manualIconKey,
        stockLevel: _isStockProduct && _stockLevel != StockLevel.full
            ? _stockLevel
            : null,
        documents: documents,
      );
    } catch (error) {
      await _deleteUncommittedCopies(
        promotedPhoto: promotedPhoto,
        previousPhoto: null,
        promotedDocPaths: promotedDocPaths,
      );
      if (!mounted) return null;
      setState(() {
        _saving = false;
        _errorMessage = error is InventoryException
            ? _mapError(error, create: true)
            : AppStrings.creationError;
      });
      return null;
    }
    if (_isStock) {
      // First content of a base place may establish it in Biens (ENV-03).
      unawaited(
        widget.goodsController?.refreshChildren(PermanentRoots.goodsId),
      );
    }
    await _releaseCommittedTemps();
    if (mounted) {
      setState(() {
        _saving = false;
        _createdOnce = true;
        _savedPhotoRelPath = promotedPhoto;
        _initialPhotoRelPath = promotedPhoto;
        _removeSavedPhoto = false;
        _initialIconKey = _manualIconKey;
      });
    }
    return node;
  }

  Future<bool> _persistEdit() async {
    final validationError = _validateBeforeSave();
    if (validationError != null) {
      setState(() => _errorMessage = validationError);
      return false;
    }
    setState(() {
      _saving = true;
      _errorMessage = null;
    });
    final existing = widget.existing!;
    String? promotedPhoto;
    final previousPhoto = _initialPhotoRelPath;
    final promotedDocPaths = <String>[];
    var replacesPhoto = false;
    try {
      final parentChanged = _parent?.id != _initialParent?.id;
      if (_isStockProduct) {
        await widget.controller.updateStockProduct(
          existing.id,
          name: _nameController.text,
          parentId: _parent?.id,
          stockReference: _parsedStockReference,
          iconKey: _manualIconKey,
          stockLevel:
              _stockLevel != _initialStockLevel ? _stockLevel : null,
        );
      } else if (_isToBuyNeed) {
        await widget.controller.updateToBuyNeed(
          existing.id,
          name: _nameController.text,
          parentId: _parent?.id,
          remainingQuantity: _quantity,
          targetPriceCents: _parsedTargetPriceCents,
          iconKey: _manualIconKey,
        );
      } else {
        final kindChanged =
            _supportsItemKind && _itemKind != _initialItemKind;
        promotedPhoto = await _commitPhotoForSave(
          previousRelPath: previousPhoto,
        );
        final documents = _supportsGoodsAdvancedFields
            ? await _commitDocumentsForSave(promotedDocPaths)
            : null;
        await widget.controller.saveEditedNode(
          nodeId: existing.id,
          name: _nameController.text,
          condition: existing.condition,
          quantity: _isItem ? _quantity : null,
          valuation: !_isItem || _valuationMode == InventoryValuationMode.none
              ? null
              : _valuation,
          isItem: _isItem,
          itemKind: kindChanged ? _itemKind : null,
          newParentId: _parent?.id,
          move: parentChanged,
          barcodeRef: _supportsGoodsAdvancedFields
              ? _preservedBarcodeRef
              : null,
          objective: _supportsGoodsAdvancedFields
              ? _objective
              : ItemObjective.none,
          photoRelPath: promotedPhoto,
          iconKey: _manualIconKey,
          documents: documents,
        );
        replacesPhoto = previousPhoto != null && previousPhoto != promotedPhoto;
      }
    } catch (error) {
      await _deleteUncommittedCopies(
        promotedPhoto: promotedPhoto,
        previousPhoto: previousPhoto,
        promotedDocPaths: promotedDocPaths,
      );
      if (!mounted) return false;
      setState(() {
        _saving = false;
        _errorMessage = error is InventoryException
            ? _mapError(error, create: false)
            : AppStrings.saveError;
      });
      return false;
    }
    // Committed: a replaced photo can go now, never before. Dissociated
    // documents keep their original (I7).
    if (replacesPhoto) await _photoStore.deleteRel(previousPhoto);
    await _releaseCommittedTemps();
    if (mounted) {
      setState(() {
        _saving = false;
        _savedPhotoRelPath = promotedPhoto;
        _initialPhotoRelPath = promotedPhoto;
        _removeSavedPhoto = false;
        _initialIconKey = _manualIconKey;
      });
    }
    return true;
  }

  String _mapError(InventoryException error, {required bool create}) {
    return switch (error.code) {
      InventoryErrorCode.emptyName => AppStrings.nameRequired,
      InventoryErrorCode.nameTooLong =>
        AppStrings.nameTooLong(InventoryName.maxLength),
      InventoryErrorCode.parentRequired => AppStrings.parentRequired,
      InventoryErrorCode.invalidQuantity => AppStrings.quantityInvalid,
      InventoryErrorCode.invalidStockUnit => AppStrings.stockReferenceInvalid,
      InventoryErrorCode.permanentRootRejectsSimpleItem =>
        AppStrings.permanentRootRejectsSimpleItem,
      InventoryErrorCode.duplicateGoodsName => AppStrings.duplicateGoodsName(
          locationLabel: error.conflictLocationLabel,
        ),
      InventoryErrorCode.systemLocationProtected =>
        AppStrings.systemLocationProtected,
      InventoryErrorCode.permanentRootProtected =>
        AppStrings.permanentRootProtected,
      InventoryErrorCode.parentNotFound ||
      InventoryErrorCode.parentInactive ||
      InventoryErrorCode.parentCannotContain ||
      InventoryErrorCode.inventoryMismatch ||
      InventoryErrorCode.invalidHierarchy ||
      InventoryErrorCode.cycleDetected => AppStrings.parentUnavailable,
      InventoryErrorCode.nodeHasChildren =>
        AppStrings.cannotConvertWithChildren,
      InventoryErrorCode.invalidFinancialValue => AppStrings.amountInvalid,
      InventoryErrorCode.invalidSentimentalValue =>
        AppStrings.sentimentalRequired,
      _ => create ? AppStrings.creationError : AppStrings.saveError,
    };
  }

  Future<void> _createAndClose() async {
    if (_saving) return;
    final node = await _persistCreate();
    if (!mounted || node == null) return;
    Navigator.pop(context, node);
  }

  Future<void> _saveEdit() async {
    if (_saving) return;
    if (_ready && !_hasChanges) {
      // No effective change: close without writing anything.
      Navigator.pop(context, false);
      return;
    }
    final ok = await _persistEdit();
    if (!mounted || !ok) return;
    Navigator.pop(context, true);
  }

  Future<void> _createAndContinue() async {
    if (_saving || !_supportsContinue) return;
    final node = await _persistCreate();
    if (!mounted || node == null) return;
    final leftoverPending = _pendingTempPhoto;
    final leftoverDocs = List<PendingDocumentCopy>.from(_pendingDocuments);
    setState(() {
      _nameController.clear();
      _stockReferenceController.clear();
      _targetPriceController.clear();
      _preservedBarcodeRef = null;
      _objective = ItemObjective.none;
      _initialObjective = ItemObjective.none;
      _pendingTempPhoto = null;
      _savedPhotoRelPath = null;
      _initialPhotoRelPath = null;
      _savedPhotoFile = null;
      _removeSavedPhoto = false;
      _pendingDocuments.clear();
      _pendingQualifications.clear();
      _savedDocuments.clear();
      _removedDocumentIds.clear();
      _requalified.clear();
      _analysisView = null;
      _manualIconKey = null;
      _initialIconKey = null;
      _quantity = InventoryEngineDefaults.quantity;
      if (_supportsItemKind) {
        _valuationMode = InventoryValuationMode.financial;
        _valueController.text = '0';
      } else {
        _valuationMode = InventoryValuationMode.none;
        _valueController.clear();
      }
      _baselineParent = _parent;
      _errorMessage = null;
    });
    await _photoStore.deleteTemp(leftoverPending);
    for (final pending in leftoverDocs) {
      await _documentStore.deleteTemp(pending.tempFile);
    }
    _formKey.currentState?.reset();
  }

  Future<void> _openStockHistory() async {
    final existing = widget.existing;
    if (existing == null) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text(AppStrings.stockMovements)),
          body: StockHistoryScreen(
            controller: widget.controller,
            nodeId: existing.id,
          ),
        ),
      ),
    );
  }

  Future<void> _openAcquire(InventorySpace destination) async {
    final existing = widget.existing;
    final goods = widget.goodsController;
    final stock = widget.stockController;
    if (existing == null || goods == null || stock == null || _saving) return;
    final need = await widget.controller.engine.getNode(existing.id);
    if (!mounted) return;
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => PurchaseAcquireScreen(
          toBuyController: widget.controller,
          goodsController: goods,
          stockController: stock,
          need: need,
          initialDestination: destination,
        ),
      ),
    );
    if (!mounted || ok != true) return;
    Navigator.pop(context, 'acquired');
  }

  Future<void> _abandon() async {
    final existing = widget.existing;
    if (existing == null || _saving) return;
    final confirmed = await confirmInventoryAction(
      context,
      title: AppStrings.abandonNeedConfirmTitle,
      message: AppStrings.abandonNeedConfirmBody,
      confirmLabel: AppStrings.abandonNeed,
    );
    if (!mounted || !confirmed) return;
    setState(() {
      _saving = true;
      _errorMessage = null;
    });
    try {
      await widget.controller.abandonNeed(existing.id);
      if (!mounted) return;
      Navigator.pop(context, 'abandoned');
    } on InventoryException {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _errorMessage = AppStrings.saveError;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _errorMessage = AppStrings.saveError;
      });
    }
  }

  Future<void> _convertLocationToContainer() async {
    final existing = widget.existing;
    if (existing == null ||
        _saving ||
        _isProtectedLocation ||
        existing.space != InventorySpace.goods ||
        existing.type != NodeType.location) {
      return;
    }
    final confirmed = await confirmInventoryAction(
      context,
      title: AppStrings.convertToContainer,
      message: '${AppStrings.convertToContainerConfirm}\n\n'
          '« ${inventoryDisplayName(existing.name)} »',
      confirmLabel: AppStrings.convertToContainer,
    );
    if (!mounted || !confirmed) return;
    setState(() {
      _saving = true;
      _errorMessage = null;
    });
    try {
      final converted =
          await widget.controller.convertLocationToItemContainer(existing.id);
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<Object?>(
          builder: (_) => InventoryCreationScreen(
            controller: widget.controller,
            type: NodeType.itemContainer,
            existing: converted,
            goodsController: widget.goodsController,
            stockController: widget.stockController,
          ),
        ),
      );
    } on InventoryException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _errorMessage = switch (error.code) {
          InventoryErrorCode.permanentRootProtected =>
            AppStrings.permanentRootProtected,
          InventoryErrorCode.systemLocationProtected =>
            AppStrings.systemLocationProtected,
          InventoryErrorCode.duplicateGoodsName => AppStrings.duplicateGoodsName(
              locationLabel: error.conflictLocationLabel,
            ),
          InventoryErrorCode.spaceMismatch ||
          InventoryErrorCode.invalidHierarchy =>
            AppStrings.convertToContainerError,
          _ => AppStrings.convertToContainerError,
        };
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _errorMessage = AppStrings.convertToContainerError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      // UX-01: create flow returns to the type picker on Back without a
      // discard prompt; Annuler still confirms. Edit keeps discard guard.
      canPop: !_saving &&
          (!_isEdit || (!_hasChanges && !_createdOnce)),
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || _saving) return;
        if (!_isEdit && _createdOnce) {
          Navigator.pop(context, true);
          return;
        }
        unawaited(_cancel());
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(title: Text(_title)),
        body: SafeArea(
          child: !_ready
              ? const Center(child: CircularProgressIndicator())
              : Form(
                  key: _formKey,
                  child: InventoryThumbBody(
                    footer: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        InventoryActionBar(
                          errorMessage: _errorMessage,
                          actions: [
                            InventoryBarAction(
                              label: AppStrings.cancel,
                              style: InventoryActionStyle.text,
                              expanded: true,
                              onPressed: _saving
                                  ? null
                                  : () => unawaited(_cancel()),
                            ),
                            if (_supportsContinue)
                              InventoryBarAction(
                                icon: Icons.add,
                                tooltip: AppStrings.createAndContinue,
                                style: InventoryActionStyle.tonalIcon,
                                expanded: false,
                                onPressed: _saving
                                    ? null
                                    : () => unawaited(_createAndContinue()),
                              ),
                            InventoryBarAction(
                              label: _isEdit
                                  ? (_saving
                                        ? AppStrings.saving
                                        : AppStrings.save)
                                  : (_saving
                                        ? AppStrings.creating
                                        : AppStrings.create),
                              style: InventoryActionStyle.filled,
                              onPressed: _saving
                                  ? null
                                  : () => unawaited(
                                      _isEdit
                                          ? _saveEdit()
                                          : _createAndClose(),
                                    ),
                            ),
                          ],
                        ),
                        // V4-15: delete / withdraw live on tree LTR swipe only.
                        if (_isEdit && !_isProtectedLocation) ...[
                          if (_isStockProduct) ...[
                            const SizedBox(height: 10),
                            InventoryActionBar(
                              actions: [
                                InventoryBarAction(
                                  label: AppStrings.stockMovements,
                                  style: InventoryActionStyle.outlined,
                                  onPressed: _saving
                                      ? null
                                      : () => unawaited(_openStockHistory()),
                                ),
                              ],
                            ),
                          ] else if (_isToBuyNeed) ...[
                            const SizedBox(height: 10),
                            // Same two destinations as the tree's RTL swipe
                            // (ACH-03): the fiche never presumes Biens.
                            InventoryActionBar(
                              actions: [
                                InventoryBarAction(
                                  label: AppStrings.acquireToGoods,
                                  icon: Icons.home_outlined,
                                  style: InventoryActionStyle.filled,
                                  onPressed: _saving
                                      ? null
                                      : () => unawaited(
                                            _openAcquire(InventorySpace.goods),
                                          ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            InventoryActionBar(
                              actions: [
                                InventoryBarAction(
                                  label: AppStrings.acquireToStock,
                                  icon: Icons.inventory_2_outlined,
                                  style: InventoryActionStyle.filled,
                                  onPressed: _saving
                                      ? null
                                      : () => unawaited(
                                            _openAcquire(InventorySpace.stock),
                                          ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            InventoryActionBar(
                              actions: [
                                InventoryBarAction(
                                  label: AppStrings.abandonNeed,
                                  style: InventoryActionStyle.outlined,
                                  onPressed: _saving
                                      ? null
                                      : () => unawaited(_abandon()),
                                ),
                              ],
                            ),
                          ] else if (!_isStock &&
                              !_isToBuy &&
                              widget.existing?.type == NodeType.location) ...[
                            const SizedBox(height: 10),
                            InventoryActionBar(
                              actions: [
                                InventoryBarAction(
                                  label: AppStrings.convertToContainer,
                                  style: InventoryActionStyle.outlined,
                                  onPressed: _saving
                                      ? null
                                      : () => unawaited(
                                            _convertLocationToContainer(),
                                          ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ],
                    ),
                    children: [
                      if (_isGoodsItemForm) ...[
                        // L1 — Nom | Contenant (titres alignés)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    AppStrings.itemNameLabel,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge,
                                  ),
                                  const SizedBox(height: _goodsLabelControlGap),
                                  _buildGoodsNameField(),
                                ],
                              ),
                            ),
                            if (_supportsItemKind) ...[
                              const SizedBox(width: 12),
                              _buildContainerToggle(),
                            ],
                          ],
                        ),
                        if (!_isProtectedLocation) ...[
                          const SizedBox(height: 12),
                          // L2 — Position (roulette) + ajout aligné
                          Text(
                            AppStrings.hierarchyPosition,
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          const SizedBox(height: _goodsLabelControlGap),
                          InventoryParentField(
                            controller: widget.controller,
                            allowRoot: false,
                            selected: _parent,
                            excludingSubtreeRootId: widget.existing?.id,
                            forChildType: _effectiveType,
                            enabled: !_saving,
                            showQuickAdd: _supportsQuickLocation,
                            onQuickAdd: _quickCreateLocation,
                            trailingWidth: _supportsItemKind
                                ? _goodsTrailingWidth
                                : null,
                            assistName:
                                _isEdit ? null : _nameController.text,
                            assistType: _effectiveType,
                            preselectFromName: _assistsPosition,
                            onChanged: (next) => setState(() {
                              _parent = next;
                              if (next != null &&
                                  PermanentRoots.isPermanentId(next.id) &&
                                  _itemKind == NodeType.item) {
                                _itemKind = NodeType.itemContainer;
                              }
                              _errorMessage = null;
                            }),
                          ),
                        ],
                        const SizedBox(height: 12),
                        // L3 — Quantité (séparée de l’objectif pour éviter un tap « Vendre »)
                        Text(
                          AppStrings.nodeQuantity,
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: _goodsLabelControlGap),
                        SizedBox(
                          height: valuationControlHeight,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: InventoryQuantityStepper(
                              value: _quantity,
                              enabled: !_saving,
                              onChanged: (value) =>
                                  setState(() => _quantity = value),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // L3b — Objectif (rangée pleine largeur ; défaut = Aucun)
                        Text(
                          AppStrings.itemObjective,
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: _goodsLabelControlGap),
                        _buildObjectiveControl(),
                        const SizedBox(height: 12),
                        // L4 — Valorisation
                        Text(
                          AppStrings.valuationMode,
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: _goodsLabelControlGap),
                        InventoryValuationField(
                          mode: _valuationMode,
                          controller: _valueController,
                          enabled: !_saving,
                          onModeChanged: _toggleValuation,
                          onChanged: () {
                            if (_errorMessage != null) {
                              setState(() => _errorMessage = null);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        // L5 — Photo / documents
                        ..._goodsMediaChildren,
                      ] else ...[
                        // Nom — même coquille que Biens (titre + h=48)
                        Text(
                          _isStockProduct
                              ? AppStrings.stockProductType
                              : (_isToBuyNeed
                                    ? AppStrings.needType
                                    : AppStrings.nodeName),
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: _goodsLabelControlGap),
                        _buildGoodsNameField(),
                        if (!_isProtectedLocation) ...[
                          const SizedBox(height: 12),
                          // Position — roulette Biens
                          Text(
                            AppStrings.hierarchyPosition,
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          const SizedBox(height: _goodsLabelControlGap),
                          InventoryParentField(
                            controller: widget.controller,
                            allowRoot: false,
                            selected: _parent,
                            excludingSubtreeRootId: widget.existing?.id,
                            forChildType: _effectiveType,
                            enabled: !_saving,
                            showQuickAdd: _supportsQuickLocation,
                            onQuickAdd: _quickCreateLocation,
                            assistName: _isEdit || _isToBuy
                                ? null
                                : _nameController.text,
                            assistType: _effectiveType,
                            preselectFromName: _assistsPosition,
                            onChanged: (next) => setState(() {
                              _parent = next;
                              _errorMessage = null;
                            }),
                          ),
                        ],
                        if (_isStockProduct) ...[
                          const SizedBox(height: 12),
                          Text(
                            AppStrings.stockRemainingLevel,
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          const SizedBox(height: _goodsLabelControlGap),
                          SizedBox(
                            height: valuationControlHeight,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: InventoryStockLevelStepper(
                                level: _stockLevel,
                                enabled: !_saving,
                                onChanged: _onStockLevelChanged,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            AppStrings.stockQuantity,
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          const SizedBox(height: _goodsLabelControlGap),
                          SizedBox(
                            height: valuationControlHeight,
                            child: TextField(
                              controller: _stockReferenceController,
                              enabled: !_saving,
                              keyboardType: TextInputType.number,
                              style: Theme.of(context).textTheme.bodyLarge,
                              decoration: const InputDecoration(
                                contentPadding:
                                    EdgeInsets.symmetric(horizontal: 12),
                              ),
                              onChanged: (_) {
                                if (_errorMessage != null) {
                                  setState(() => _errorMessage = null);
                                }
                              },
                            ),
                          ),
                        ] else if (_isToBuyNeed) ...[
                          const SizedBox(height: 12),
                          Text(
                            _isEdit
                                ? AppStrings.remainingQuantity
                                : AppStrings.desiredQuantity,
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          const SizedBox(height: _goodsLabelControlGap),
                          SizedBox(
                            height: valuationControlHeight,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: InventoryQuantityStepper(
                                value: _quantity,
                                enabled: !_saving,
                                onChanged: (value) =>
                                    setState(() => _quantity = value),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            AppStrings.targetPrice,
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          const SizedBox(height: _goodsLabelControlGap),
                          SizedBox(
                            height: valuationControlHeight,
                            child: TextField(
                              controller: _targetPriceController,
                              enabled: !_saving,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              style: Theme.of(context).textTheme.bodyLarge,
                              decoration: const InputDecoration(
                                contentPadding:
                                    EdgeInsets.symmetric(horizontal: 12),
                              ),
                              onChanged: (_) {
                                if (_errorMessage != null) {
                                  setState(() => _errorMessage = null);
                                }
                              },
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

abstract final class InventoryEngineDefaults {
  static const quantity = 1;
}
