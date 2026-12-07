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
  });

  final String id;
  final String targetNodeId;
  final String title;
  final ActionOrigin origin;

  /// Optional free-text précisions (V4-05-C4). Null or blank = absent.
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get hasNotes {
    final value = notes;
    return value != null && value.trim().isNotEmpty;
  }
}
