enum InventoryErrorCode {
  inventoryUnavailable,
  nodeNotFound,
  parentNotFound,
  inventoryMismatch,
  spaceMismatch,
  emptyName,
  nameTooLong,
  /// Active goods item / item_container name already used (V4-ACT-03).
  duplicateGoodsName,
  parentRequired,
  parentCannotContain,
  parentInactive,
  nodeInactive,
  cycleDetected,
  invalidHierarchy,
  requiresItem,
  invalidQuantity,
  insufficientStock,
  invalidStockUnit,
  invalidPurchaseQuantity,
  invalidPurchaseDestination,
  invalidFinancialValue,
  invalidSentimentalValue,
  financialTotalOverflow,
  nodeHasChildren,
  permanentRootProtected,
  /// System location « À classer » (and similar) — structural edits forbidden.
  systemLocationProtected,
  /// Goods only: Inventaire may hold locations/containers, not simple items.
  permanentRootRejectsSimpleItem,
  /// Goods subtree still has V4 actions; withdraw/delete blocked.
  nodeHasActions,
  /// Action target is missing or not an admissible active goods node.
  invalidActionTarget,
  actionNotFound,
  reminderNotFound,
  reminderAlreadyExists,
  invalidReminderInterval,
  invalidReminderSnooze,
  invalidReminderTarget,
  invalidStoredData,
  constraintViolation,
  storageFailure,
}

/// Domain failure exposed to callers. [cause] keeps the technical error for
/// local diagnosis; [toString] deliberately omits it because it may contain
/// SQL or personal inventory data.
class InventoryException implements Exception {
  const InventoryException(
    this.code, {
    this.cause,
    this.conflictNode,
    this.conflictLocationLabel,
  });

  final InventoryErrorCode code;
  final Object? cause;

  /// When [code] is [InventoryErrorCode.duplicateGoodsName], the existing node.
  final Object? conflictNode;

  /// Direct parent display label for [conflictNode], when known.
  final String? conflictLocationLabel;

  @override
  String toString() => 'InventoryException(${code.name})';
}
