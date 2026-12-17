import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/permanent_roots.dart';

/// Shared fixtures for engine tests under the permanent-root model (schema 18).
extension EngineFixtures on InventoryEngine {
  Future<InventoryNode> goodsRoot() =>
      ensurePermanentRoot(space: InventorySpace.goods);

  Future<InventoryNode> stockRoot() =>
      ensurePermanentRoot(space: InventorySpace.stock);

  Future<InventoryNode> toBuyRoot() =>
      ensurePermanentRoot(space: InventorySpace.toBuy);

  Future<InventoryNode> rootFor(InventorySpace space) =>
      ensurePermanentRoot(space: space);

  /// Creates under [parentId], or under the permanent root of [space] when null.
  Future<InventoryNode> createUnderRoot({
    required String name,
    required NodeType type,
    InventorySpace space = InventorySpace.goods,
    String? parentId,
    String? condition,
    int? quantity,
    NodeValuation? valuation,
    int? stockReference,
    int? targetPriceCents,
    String? barcodeRef,
    String? purchaseDate,
    int? purchasePriceCents,
    String? purchasePlace,
    ItemObjective objective = ItemObjective.none,
    String? photoRelPath,
    String? iconKey,
    bool awaitingSheetConsultation = false,
  }) async {
    final resolvedParent =
        parentId ?? (await ensurePermanentRoot(space: space)).id;
    return createNode(
      name: name,
      type: type,
      space: space,
      parentId: resolvedParent,
      condition: condition,
      quantity: quantity,
      valuation: valuation,
      stockReference: stockReference,
      targetPriceCents: targetPriceCents,
      barcodeRef: barcodeRef,
      purchaseDate: purchaseDate,
      purchasePriceCents: purchasePriceCents,
      purchasePlace: purchasePlace,
      objective: objective,
      photoRelPath: photoRelPath,
      iconKey: iconKey,
      awaitingSheetConsultation: awaitingSheetConsultation,
    );
  }
}

/// Path names including the permanent root label when present.
List<String> nodeNames(Iterable<InventoryNode> nodes) =>
    nodes.map((n) => n.name).toList();

bool isPermanentRootName(String name) => name == PermanentRoots.defaultName;
