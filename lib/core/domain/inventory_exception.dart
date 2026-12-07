enum InventoryErrorCode {
  inventoryUnavailable,
  nodeNotFound,
  parentNotFound,
  inventoryMismatch,
  spaceMismatch,
  emptyName,
  nameTooLong,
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
  invalidReminderTarget,
  invalidStoredData,
  constraintViolation,
  storageFailure,
}

/// Domain failure exposed to callers. [cause] keeps the technical error for
/// local diagnosis; [toString] deliberately omits it because it may contain
/// SQL or personal inventory data.
class InventoryException implements Exception {
  const InventoryException(this.code, {this.cause});

  final InventoryErrorCode code;
  final Object? cause;

  @override
  String toString() => 'InventoryException(${code.name})';
}
