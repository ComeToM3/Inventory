import 'inventory_exception.dart';
import 'inventory_models.dart';

/// Provenance of an [InventoryAction] (V4-02 / V4-03).
enum ActionOrigin {
  manual('manual'),
  objectiveSell('objective_sell'),
  objectiveDonate('objective_donate'),
  objectiveRepair('objective_repair');

  const ActionOrigin(this.storageValue);

  final String storageValue;

  static ActionOrigin parse(String raw) {
    for (final value in ActionOrigin.values) {
      if (value.storageValue == raw) return value;
    }
    throw const InventoryException(InventoryErrorCode.invalidStoredData);
  }

  static ActionOrigin? forObjective(ItemObjective objective) =>
      switch (objective) {
        ItemObjective.none => null,
        ItemObjective.sell => ActionOrigin.objectiveSell,
        ItemObjective.donate => ActionOrigin.objectiveDonate,
        ItemObjective.repair => ActionOrigin.objectiveRepair,
      };

  ItemObjective? get asObjective => switch (this) {
        ActionOrigin.manual => null,
        ActionOrigin.objectiveSell => ItemObjective.sell,
        ActionOrigin.objectiveDonate => ItemObjective.donate,
        ActionOrigin.objectiveRepair => ItemObjective.repair,
      };
}

/// Persisted intention linked to a goods node (V4).
class InventoryAction {
  const InventoryAction({
    required this.id,
    required this.targetNodeId,
    required this.title,
    required this.origin,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.awaitingSheetConsultation = false,
  });

  final String id;
  final String targetNodeId;
  final String title;
  final ActionOrigin origin;

  /// Optional précisions (V4-05-C4 / V4-15-C1). Stored as newline-separated
  /// points via [ActionNotes]; null or blank = absent.
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// V4-ACT-05 §3.8 — pending first full Action sheet consultation.
  final bool awaitingSheetConsultation;

  bool get hasNotes {
    final value = notes;
    return value != null && value.trim().isNotEmpty;
  }
}

/// Existing goods/item-container matching a uniqueness key (V4-ACT-05).
class GoodsNameMatch {
  const GoodsNameMatch({
    required this.node,
    required this.parentName,
    required this.pathLabels,
  });

  final InventoryNode node;

  /// Direct parent display name, or null when under a permanent root.
  final String? parentName;

  /// Path labels from permanent root to the node (inclusive), for UI.
  final List<String> pathLabels;
}
