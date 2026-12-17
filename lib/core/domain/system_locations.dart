import 'inventory_models.dart';
import 'permanent_roots.dart';

/// Stable system locations that are not permanent roots (V4-ACT-03).
///
/// [unfiledGoodsId] holds goods created automatically without a chosen parent.
abstract final class SystemLocations {
  /// Child of [PermanentRoots.goodsId] — display name [unfiledGoodsName].
  static const unfiledGoodsId = '00000000-0000-4000-8000-000000000020';

  static const unfiledGoodsName = 'À classer';

  static bool isUnfiledGoodsId(String id) => id == unfiledGoodsId;

  static bool isSystemId(String id) => isUnfiledGoodsId(id);

  /// Permanent roots and system locations — not user-editable structurally.
  static bool isProtectedId(String id) =>
      PermanentRoots.isPermanentId(id) || isSystemId(id);

  static bool isUnfiledGoodsNode(InventoryNode node) =>
      isUnfiledGoodsId(node.id) &&
      node.type == NodeType.location &&
      node.space == InventorySpace.goods &&
      node.parentId == PermanentRoots.goodsId;
}
