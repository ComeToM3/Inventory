import 'inventory_exception.dart';

/// Visual remaining proportion for a Stock product.
///
/// Stored in [nodes.quantity] as quarters of a single conceptual unit:
/// full=4 (1), threeQuarters=3 (3/4), half=2 (2/4), quarter=1 (1/4), empty=0.
/// Numeric proportions: 1, 0.75, 0.50, 0.25, 0.
enum StockLevel {
  full(4, '1'),
  threeQuarters(3, '3/4'),
  half(2, '2/4'),
  quarter(1, '1/4'),
  empty(0, '0');

  const StockLevel(this.storageQuarters, this.label);

  final int storageQuarters;
  final String label;

  /// Proportion in \[0, 1\] corresponding to this level.
  double get proportion => storageQuarters / 4.0;

  StockLevel get next => switch (this) {
    StockLevel.full => StockLevel.threeQuarters,
    StockLevel.threeQuarters => StockLevel.half,
    StockLevel.half => StockLevel.quarter,
    StockLevel.quarter => StockLevel.empty,
    StockLevel.empty => StockLevel.full,
  };

  /// Maps any stored quarter balance onto the five allowed states.
  ///
  /// Legacy balances above 4 collapse to [full]. Negative or zero → [empty].
  /// Value 3 is now [threeQuarters] (previously unreachable via CHECK).
  static StockLevel fromStoredQuarters(int quarters) {
    if (quarters <= 0) return StockLevel.empty;
    if (quarters == 1) return StockLevel.quarter;
    if (quarters == 2) return StockLevel.half;
    if (quarters == 3) return StockLevel.threeQuarters;
    return StockLevel.full;
  }

  static StockLevel parseLabel(String raw) {
    // Legacy glyphs from the four-level graduation.
    if (raw == '½') return StockLevel.half;
    if (raw == '¼') return StockLevel.quarter;
    for (final value in StockLevel.values) {
      if (value.label == raw) return value;
    }
    throw const InventoryException(InventoryErrorCode.invalidQuantity);
  }
}

/// Sentinel persisted in [nodes.stock_unit] so existing NOT NULL CHECKs stay valid.
/// Never shown in the Stock UI.
const stockUnitSentinel = 'niveau';

enum StockMovementType {
  initial('initial'),
  supply('supply'),
  consume('consume'),
  correct('correct');

  const StockMovementType(this.storageValue);

  final String storageValue;

  static StockMovementType parse(String raw) {
    for (final value in StockMovementType.values) {
      if (value.storageValue == raw) return value;
    }
    throw const InventoryException(InventoryErrorCode.invalidStoredData);
  }
}

/// Domain ledger row for a Stock balance change (distinct from Drift row).
class StockLedgerEntry {
  const StockLedgerEntry({
    required this.id,
    required this.nodeId,
    required this.type,
    required this.deltaQuarters,
    required this.balanceAfterQuarters,
    required this.unit,
    required this.createdAt,
  });

  final String id;
  final String nodeId;
  final StockMovementType type;

  /// Signed delta in stored quarters (level change = new − old).
  final int deltaQuarters;
  final int balanceAfterQuarters;

  /// Snapshot label; for level changes stores the new level glyph.
  final String unit;
  final DateTime createdAt;

  StockLevel get levelAfter =>
      StockLevel.fromStoredQuarters(balanceAfterQuarters);

  StockLevel get levelBefore =>
      StockLevel.fromStoredQuarters(balanceAfterQuarters - deltaQuarters);
}

class StockLedgerEntryNamed {
  const StockLedgerEntryNamed({
    required this.entry,
    required this.productName,
  });

  final StockLedgerEntry entry;
  final String productName;
}
