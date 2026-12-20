import 'analysis/analysis_records.dart' show DocumentQualification;
import 'inventory_exception.dart';
import 'stock_quantity.dart';

/// Inventory navigation space (V2). V1 data maps to [goods].
enum InventorySpace {
  goods('goods'),
  stock('stock'),
  toBuy('to_buy'),

  /// Analyse (V5): own structure and immaterial elements. Not exposed in the
  /// interface before its mandate; never part of environment propagation.
  analysis('analysis');

  const InventorySpace(this.storageValue);

  final String storageValue;

  /// Spaces that share environment structures (ENV-*): Analyse is excluded.
  static const environmentSpaces = [goods, stock, toBuy];

  static InventorySpace parse(String raw) {
    for (final value in InventorySpace.values) {
      if (value.storageValue == raw) return value;
    }
    throw const InventoryException(InventoryErrorCode.invalidStoredData);
  }
}

enum NodeType {
  location('location', canContain: true, isItem: false),
  item('item', canContain: false, isItem: true),
  itemContainer('item_container', canContain: true, isItem: true);

  const NodeType(
    this.storageValue, {
    required this.canContain,
    required this.isItem,
  });

  final String storageValue;
  final bool canContain;
  final bool isItem;

  bool get canBeRoot => this == NodeType.location;
}

enum NodeStatus {
  active('active'),
  withdrawn('withdrawn'),
  acquired('acquired'),
  abandoned('abandoned');

  const NodeStatus(this.storageValue);

  final String storageValue;
}

enum WithdrawalReason {
  loss('loss'),
  donation('donation'),
  breakage('breakage'),
  sale('sale');

  const WithdrawalReason(this.storageValue);

  final String storageValue;
}

/// Active objective on a goods item (not a withdrawal state or task).
enum ItemObjective {
  none('none'),
  sell('sell'),
  donate('donate'),
  repair('repair');

  const ItemObjective(this.storageValue);

  final String storageValue;

  static ItemObjective parse(String raw) {
    final normalized = raw.trim();
    // Absent / blank must never become sell or repair.
    if (normalized.isEmpty) return ItemObjective.none;
    for (final value in ItemObjective.values) {
      if (value.storageValue == normalized) return value;
    }
    throw const InventoryException(InventoryErrorCode.invalidStoredData);
  }
}

sealed class NodeValuation {
  const NodeValuation();
}

/// Unit amount in CAD cents; the lot total is derived from the quantity.
final class FinancialValuation extends NodeValuation {
  const FinancialValuation(this.unitCents);

  final int unitCents;

  int totalForQuantity(int quantity) {
    if (unitCents != 0 && quantity > _maxInt64 ~/ unitCents) {
      throw const InventoryException(InventoryErrorCode.financialTotalOverflow);
    }
    return unitCents * quantity;
  }

  @override
  bool operator ==(Object other) =>
      other is FinancialValuation && other.unitCents == unitCents;

  @override
  int get hashCode => Object.hash(FinancialValuation, unitCents);
}

final class SentimentalValuation extends NodeValuation {
  const SentimentalValuation(this.rating);

  static const minRating = 1;
  static const maxRating = 5;

  final int rating;

  /// Next rating in the direct-edit cycle (1→2→…→5→1), same idea as Stock levels.
  SentimentalValuation get cycled {
    final next = rating >= maxRating ? minRating : rating + 1;
    return SentimentalValuation(next);
  }

  @override
  bool operator ==(Object other) =>
      other is SentimentalValuation && other.rating == rating;

  @override
  int get hashCode => Object.hash(SentimentalValuation, rating);
}

const _maxInt64 = 0x7FFFFFFFFFFFFFFF;

class InventoryNode {
  const InventoryNode({
    required this.id,
    required this.parentId,
    required this.space,
    required this.name,
    required this.type,
    required this.condition,
    required this.quantity,
    required this.valuation,
    this.stockUnit,
    this.stockReference,
    this.desiredQuantity,
    this.targetPriceCents,
    this.siblingOrder = 0,
    this.barcodeRef,
    this.purchaseDate,
    this.purchasePriceCents,
    this.purchasePlace,
    this.objective = ItemObjective.none,
    this.photoRelPath,
    this.iconKey,
    required this.status,
    required this.withdrawalReason,
    required this.withdrawnAt,
    required this.createdAt,
    required this.updatedAt,
    this.awaitingSheetConsultation = false,
    this.awaitingConfirmation = false,
  });

  final String id;
  final String? parentId;
  final InventorySpace space;
  final String name;
  final NodeType type;
  final String? condition;

  /// Goods: piece count (≥ 1). Stock: level 0/1/2/4. To-buy: remaining qty.
  final int? quantity;

  /// Goods valuation only; always null for Stock / to-buy products.
  final NodeValuation? valuation;

  /// Internal Stock sentinel / legacy unit label; not shown in M2.1-C UI.
  final String? stockUnit;


  /// Optional conceptual total (e.g. 10); not shown in the tree.
  final int? stockReference;

  /// To-buy: original / wished quantity (≥ remaining while active).
  final int? desiredQuantity;

  /// To-buy: optional target unit price in CAD cents.
  final int? targetPriceCents;

  /// Manual order among active siblings (same parent).
  final int siblingOrder;

  /// Optional barcode / reference (goods items only).
  final String? barcodeRef;

  /// Optional purchase date `yyyy-MM-dd` (goods items only).
  final String? purchaseDate;

  /// Optional amount paid in CAD cents (independent of valuation).
  final int? purchasePriceCents;

  /// Optional seller / place of purchase.
  final String? purchasePlace;

  /// Goods objective; always [ItemObjective.none] outside goods items.
  final ItemObjective objective;

  /// Relative path to optimized main photo WebP; null when absent.
  final String? photoRelPath;

  /// Manual icon catalog key; null means automatic resolution from [name].
  final String? iconKey;
  final NodeStatus status;
  final WithdrawalReason? withdrawalReason;
  final DateTime? withdrawnAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// V4-ACT-05 §3.8 — pending first full-sheet consultation.
  final bool awaitingSheetConsultation;

  /// ENV-06 — generated by a base structure, not yet confirmed by an
  /// intervention of the user (rename, move, content, characteristics).
  /// Independent of [awaitingSheetConsultation]: consulting confirms
  /// nothing.
  final bool awaitingConfirmation;

  bool get isActive => status == NodeStatus.active;

  bool get isStockProduct =>
      space == InventorySpace.stock && type == NodeType.item;

  bool get isToBuyNeed =>
      space == InventorySpace.toBuy && type == NodeType.item;

  StockLevel? get stockLevel =>
      isStockProduct && quantity != null
          ? StockLevel.fromStoredQuarters(quantity!)
          : null;

  bool get isPartiallyAcquired =>
      isToBuyNeed &&
      status == NodeStatus.active &&
      desiredQuantity != null &&
      quantity != null &&
      quantity! < desiredQuantity!;

  /// Informative lot total (`quantity × unit amount`); null when the node is
  /// not financially valued as a Biens item.
  int? get financialTotalCents {
    if (space != InventorySpace.goods) return null;
    final value = valuation;
    final count = quantity;
    if (value is! FinancialValuation || count == null) return null;
    return value.totalForQuantity(count);
  }

  /// True when the sheet carries user-entered complementary information
  /// beyond automatic, initial or technical defaults (MSG-02).
  /// Supporting documents are stored separately and checked by the caller.
  bool get hasUserSheetDetails {
    if (condition != null && condition!.trim().isNotEmpty) return true;
    if (valuation != null) return true;
    if (objective != ItemObjective.none) return true;
    if (photoRelPath != null && photoRelPath!.trim().isNotEmpty) return true;
    if (iconKey != null && iconKey!.trim().isNotEmpty) return true;
    if (barcodeRef != null && barcodeRef!.trim().isNotEmpty) return true;
    if (purchaseDate != null && purchaseDate!.trim().isNotEmpty) return true;
    if (purchasePriceCents != null) return true;
    if (purchasePlace != null && purchasePlace!.trim().isNotEmpty) return true;
    if (stockReference != null) return true;
    if (targetPriceCents != null) return true;
    if (space == InventorySpace.goods && quantity != null && quantity! > 1) {
      return true;
    }
    if (isToBuyNeed &&
        ((quantity != null && quantity! > 1) ||
            (desiredQuantity != null && desiredQuantity! > 1) ||
            isPartiallyAcquired)) {
      return true;
    }
    return false;
  }
}

class InventoryNodeDetails {
  const InventoryNodeDetails({
    required this.node,
    required this.path,
  });

  final InventoryNode node;
  final List<InventoryNode> path;
}

/// Document linked to a goods item (file on disk, metadata in DB). [id] is
/// the shared document's id; [sortIndex] is the order of this link.
class NodeDocument {
  const NodeDocument({
    required this.id,
    required this.nodeId,
    required this.displayName,
    required this.relPath,
    required this.mimeType,
    required this.byteSize,
    required this.sortIndex,
    required this.createdAt,
    this.qualification = DocumentQualification.unqualified,
  });

  final String id;
  final String nodeId;
  final String displayName;
  final String relPath;
  final String mimeType;
  final int byteSize;
  final int sortIndex;
  final DateTime createdAt;
  final DocumentQualification qualification;
}

/// What an error deletion of a node removes or moves (V5-REF-07 §5.3),
/// shown before the user confirms it.
class NodeDeletionImpact {
  const NodeDeletionImpact({
    this.removedAcquisitions = 0,
    this.sharedAcquisitions = 0,
    this.keptDocuments = 0,
    this.documentsToPending = 0,
    this.rehostedElements = 0,
  });

  /// Acquisitions whose lines all concern the node: deleted.
  final int removedAcquisitions;

  /// Acquisitions shared with other elements: only the node's lines go.
  final int sharedAcquisitions;

  /// Documents dissociated by the deletion; every one is kept.
  final int keptDocuments;

  /// Among [keptDocuments], those left without association (« À traiter »).
  final int documentsToPending;

  /// Analyse elements hosted on the node, placed in « Services ».
  final int rehostedElements;

  bool get isEmpty =>
      removedAcquisitions == 0 &&
      sharedAcquisitions == 0 &&
      keptDocuments == 0 &&
      rehostedElements == 0;
}

/// Spec used when syncing documents after a form save.
class NodeDocumentWrite {
  const NodeDocumentWrite({
    this.existingId,
    required this.displayName,
    required this.relPath,
    required this.mimeType,
    required this.byteSize,
    this.contentSha256,
    this.qualification,
  });

  /// Non-null when keeping an already persisted document.
  final String? existingId;
  final String displayName;
  final String relPath;
  final String mimeType;
  final int byteSize;

  /// Lowercase hex SHA-256 of a new document's file, when computed.
  final String? contentSha256;

  /// Explicit qualification (V5-REF-06-C1 §3.5). Null keeps a persisted
  /// document's qualification and leaves a new one `unqualified`.
  final DocumentQualification? qualification;
}

class InventorySearchCriteria {
  const InventorySearchCriteria({
    this.name = '',
    this.type,
    this.branchId,
    this.space = InventorySpace.goods,
  });

  final String name;
  final NodeType? type;
  final String? branchId;
  final InventorySpace space;

  bool get isEmpty =>
      name.trim().isEmpty && type == null && branchId == null;
}

class InventorySearchResult {
  const InventorySearchResult({
    required this.nodeId,
    required this.name,
    required this.type,
    required this.quantity,
    required this.path,
    this.valuation,
  });

  final String nodeId;
  final String name;
  final NodeType type;
  final int? quantity;
  final String path;

  /// Present only for item types when a valuation is stored.
  final NodeValuation? valuation;
}

/// Cumulative financial total for a node and its active descendants.
sealed class SubtreeFinancialTotal {
  const SubtreeFinancialTotal();
}

/// At least one active financial item contributes; [cents] may be 0.
final class SubtreeFinancialAmount extends SubtreeFinancialTotal {
  const SubtreeFinancialAmount(this.cents);

  final int cents;
}

/// No active financial valuation in the subtree (empty or sentimental only).
final class SubtreeFinancialNone extends SubtreeFinancialTotal {
  const SubtreeFinancialNone();
}

/// Sum exceeded the signed 64-bit integer domain limit.
final class SubtreeFinancialOverflow extends SubtreeFinancialTotal {
  const SubtreeFinancialOverflow();
}

class InventorySearchResponse {
  const InventorySearchResponse({
    required this.results,
    required this.branchPath,
  });

  final List<InventorySearchResult> results;
  final List<InventoryNode>? branchPath;
}
