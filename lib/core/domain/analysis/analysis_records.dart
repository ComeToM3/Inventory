import 'decimal_amount.dart';

/// Pure read model of Analyse (V5-REF-07 §3): independent of Flutter and of
/// the storage engine, so that its rules can be shared by other platforms.

enum AcquisitionOrigin {
  manual('manual'),
  document('document'),
  toBuy('to_buy'),
  legacyFields('legacy_fields'),
  engine('engine');

  const AcquisitionOrigin(this.storageValue);
  final String storageValue;

  static AcquisitionOrigin parse(String raw) =>
      values.firstWhere((v) => v.storageValue == raw);
}

enum ReviewState {
  confirmed('confirmed'),
  toReview('to_review'),

  /// Reserved for the interpretation engine; nothing writes it yet.
  proposed('proposed');

  const ReviewState(this.storageValue);
  final String storageValue;

  static ReviewState parse(String raw) =>
      values.firstWhere((v) => v.storageValue == raw);
}

/// State of one information when it differs from "established" (V5-REF-07
/// §3.2). Absent is a null value; computed is never stored.
enum FieldStateKind {
  uncertain('uncertain'),
  userCorrected('user_corrected'),
  proposed('proposed');

  const FieldStateKind(this.storageValue);
  final String storageValue;

  static FieldStateKind parse(String raw) =>
      values.firstWhere((v) => v.storageValue == raw);
}

enum DocumentQualification {
  purchaseProof('purchase_proof'),
  other('other'),
  unqualified('unqualified');

  const DocumentQualification(this.storageValue);
  final String storageValue;

  static DocumentQualification parse(String raw) =>
      values.firstWhere((v) => v.storageValue == raw);
}

/// Field names used by [FieldStateRecord.field].
abstract final class AcquisitionField {
  static const acquiredOn = 'acquired_on';
  static const supplier = 'supplier';
  static const reference = 'reference';
  static const subtotalAmount = 'subtotal_amount';
  static const taxAmount = 'tax_amount';
  static const feesAmount = 'fees_amount';
  static const totalAmount = 'total_amount';
  static const description = 'description';
  static const quantity = 'quantity';
  static const unitAmount = 'unit_amount';
  static const lineAmount = 'line_amount';
  static const lineTax = 'line_tax';
}

enum AnalysisNodeSpace { goods, stock, toBuy, analysis }

/// Minimal node view: what membership, projection and aggregation need.
class AnalysisNodeRecord {
  const AnalysisNodeRecord({
    required this.id,
    required this.space,
    required this.isLocation,
    required this.canContain,
    required this.parentId,
    required this.hostNodeId,
    required this.isActive,
    required this.withdrawnAt,
    this.ended = false,
  });

  final String id;
  final AnalysisNodeSpace space;
  final bool isLocation;
  final bool canContain;
  final String? parentId;
  final String? hostNodeId;
  final bool isActive;

  /// Withdrawn good or ended Analyse element.
  final DateTime? withdrawnAt;
  final bool ended;

  bool get isGood => space == AnalysisNodeSpace.goods && !isLocation;
  bool get isAnalysisItem => space == AnalysisNodeSpace.analysis && !isLocation;

  /// Element that can carry acquisition lines.
  bool get isAcquisitionSubject => isGood || isAnalysisItem;
}

class AcquisitionRecord {
  const AcquisitionRecord({
    required this.id,
    required this.acquiredOn,
    required this.supplier,
    required this.reference,
    required this.currency,
    required this.amountScale,
    required this.subtotal,
    required this.tax,
    required this.fees,
    required this.total,
    required this.origin,
    required this.sourceRef,
    required this.reviewState,
    required this.duplicateOfId,
  });

  final String id;

  /// Local date `yyyy-MM-dd`.
  final String? acquiredOn;
  final String? supplier;
  final String? reference;
  final String currency;
  final int amountScale;
  final int? subtotal;
  final int? tax;
  final int? fees;
  final int? total;
  final AcquisitionOrigin origin;
  final String? sourceRef;
  final ReviewState reviewState;
  final String? duplicateOfId;

  DecimalAmount? amount(int? units) =>
      units == null ? null : DecimalAmount.fromInt(units, amountScale);
}

class AcquisitionLineRecord {
  const AcquisitionLineRecord({
    required this.id,
    required this.acquisitionId,
    required this.subjectNodeId,
    required this.description,
    required this.reference,
    required this.quantityValue,
    required this.quantityScale,
    required this.quantityUnit,
    required this.unitAmount,
    required this.lineAmount,
    required this.lineTax,
    required this.sortIndex,
  });

  final String id;
  final String acquisitionId;
  final String? subjectNodeId;
  final String? description;
  final String? reference;
  final int? quantityValue;
  final int? quantityScale;
  final String? quantityUnit;
  final int? unitAmount;
  final int? lineAmount;
  final int? lineTax;
  final int sortIndex;

  DecimalAmount? get quantity => quantityValue == null
      ? null
      : DecimalAmount.fromInt(quantityValue!, quantityScale ?? 0);
}

class FieldStateRecord {
  const FieldStateRecord({
    required this.acquisitionId,
    required this.lineId,
    required this.field,
    required this.state,
    required this.provenance,
    required this.detail,
  });

  final String acquisitionId;
  final String? lineId;
  final String field;
  final FieldStateKind state;
  final AcquisitionOrigin provenance;

  /// Decoded JSON object, or null.
  final Map<String, Object?>? detail;
}

class DocumentRecord {
  const DocumentRecord({
    required this.id,
    required this.relPath,
    required this.qualification,
    required this.contentSha256,
    this.displayName = '',
    this.mimeType = '',
    this.byteSize = 0,
  });

  final String id;
  final String relPath;
  final DocumentQualification qualification;
  final String? contentSha256;
  final String displayName;
  final String mimeType;
  final int byteSize;
}

class DocumentLinkRecord {
  const DocumentLinkRecord({
    required this.id,
    required this.documentId,
    required this.nodeId,
    required this.acquisitionId,
  });

  final String id;
  final String documentId;
  final String? nodeId;
  final String? acquisitionId;
}

/// Everything Analyse reads, taken in one transaction.
class AnalysisSnapshot {
  AnalysisSnapshot({
    required List<AnalysisNodeRecord> nodes,
    required this.acquisitions,
    required this.lines,
    required this.fieldStates,
    required this.documents,
    required this.links,
  }) : nodes = {for (final node in nodes) node.id: node};

  final Map<String, AnalysisNodeRecord> nodes;
  final List<AcquisitionRecord> acquisitions;
  final List<AcquisitionLineRecord> lines;
  final List<FieldStateRecord> fieldStates;
  final List<DocumentRecord> documents;
  final List<DocumentLinkRecord> links;

  late final Map<String, AcquisitionRecord> acquisitionsById = {
    for (final acquisition in acquisitions) acquisition.id: acquisition,
  };

  late final Map<String, List<AcquisitionLineRecord>> linesByAcquisition = () {
    final map = <String, List<AcquisitionLineRecord>>{};
    for (final line in lines) {
      (map[line.acquisitionId] ??= []).add(line);
    }
    for (final list in map.values) {
      list.sort((a, b) => a.sortIndex.compareTo(b.sortIndex));
    }
    return map;
  }();

  late final Map<(String, String?, String), FieldStateRecord> _states = {
    for (final state in fieldStates)
      (state.acquisitionId, state.lineId, state.field): state,
  };

  FieldStateRecord? stateOf(String acquisitionId, String? lineId, String field) =>
      _states[(acquisitionId, lineId, field)];
}
