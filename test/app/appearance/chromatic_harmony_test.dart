import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/appearance/chromatic_harmony.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/permanent_roots.dart';

InventoryNode _node({
  required String id,
  required NodeType type,
  String? parentId,
}) {
  final now = DateTime.utc(2026, 1, 1);
  return InventoryNode(
    id: id,
    parentId: parentId,
    space: InventorySpace.goods,
    name: 'n',
    type: type,
    condition: null,
    quantity: type.isItem ? 1 : null,
    valuation: null,
    status: NodeStatus.active,
    withdrawalReason: null,
    withdrawnAt: null,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  test('roles follow informational nature, not depth', () {
    final root = _node(id: PermanentRoots.goodsId, type: NodeType.location);
    final mid = _node(
      id: 'mid',
      type: NodeType.location,
      parentId: root.id,
    );
    final materialLoc = _node(
      id: 'mat',
      type: NodeType.location,
      parentId: mid.id,
    );
    final container = _node(
      id: 'box',
      type: NodeType.itemContainer,
      parentId: materialLoc.id,
    );
    final item = _node(
      id: 'item',
      type: NodeType.item,
      parentId: materialLoc.id,
    );

    expect(
      chromaticRoleFor(node: root, isActionLeaf: false),
      ChromaticRole.inventory,
    );
    expect(
      chromaticRoleFor(
        node: mid,
        isActionLeaf: false,
        directChildren: [materialLoc],
      ),
      ChromaticRole.intermediateLocation,
    );
    expect(
      chromaticRoleFor(
        node: materialLoc,
        isActionLeaf: false,
        directChildren: [container, item],
      ),
      ChromaticRole.materialContext,
    );
    expect(
      chromaticRoleFor(node: container, isActionLeaf: false),
      ChromaticRole.containingGoods,
    );
    expect(
      chromaticRoleFor(node: item, isActionLeaf: false),
      ChromaticRole.goods,
    );
    expect(
      chromaticRoleFor(node: item, isActionLeaf: true),
      ChromaticRole.action,
    );
  });

  test('resolve uses reference palette without presence/clarity modulation', () {
    final resolved = ResolvedAppearanceColors.resolve(
      harmonyId: ChromaticHarmonyId.mineral,
    );
    expect(
      resolved.title(ChromaticRole.inventory),
      ChromaticHarmonies.mineral.titles.inventory,
    );
    expect(
      resolved.surface(SurfaceZone.master),
      const Color(0xFFD5D9DE),
    );
    expect(
      resolved.surface(SurfaceZone.materialContext),
      const Color(0xFFADBFD2),
    );
    expect(
      resolved.surface(SurfaceZone.materialContainer),
      const Color(0xFFC4D2C5),
    );
    expect(resolved.lightConvergence, const Color(0xFFF7F8F6));
    expect(resolved.chrome.dominant, const Color(0xFF293E52));
    expect(resolved.chrome.selectionAccent, const Color(0xFFADBFD2));
    expect(resolved.chrome.neutralSurface, const Color(0xFFF7F8F6));
  });

  test('application chrome differs per harmony', () {
    final mineral = ResolvedAppearanceColors.resolve(
      harmonyId: ChromaticHarmonyId.mineral,
    );
    final jazz = ResolvedAppearanceColors.resolve(
      harmonyId: ChromaticHarmonyId.jazz,
    );
    final funk = ResolvedAppearanceColors.resolve(
      harmonyId: ChromaticHarmonyId.funk,
    );
    final swing = ResolvedAppearanceColors.resolve(
      harmonyId: ChromaticHarmonyId.swing,
    );
    expect(mineral.chrome.dominant, const Color(0xFF293E52));
    expect(jazz.chrome.dominant, const Color(0xFF34364D));
    expect(funk.chrome.dominant, const Color(0xFF38492C));
    expect(swing.chrome.dominant, const Color(0xFF533B30));
    expect(mineral.chrome.selectionAccent, const Color(0xFFADBFD2));
    expect(jazz.chrome.selectionAccent, const Color(0xFFC8D0C7));
    expect(funk.chrome.selectionAccent, const Color(0xFFC2CCAF));
    expect(swing.chrome.selectionAccent, const Color(0xFFCEC5B2));
    expect(
      mineral.surface(SurfaceZone.master),
      ChromaticHarmonies.mineral.surfaces.master,
    );
  });

  test('composition constants are fixed', () {
    expect(AppearanceDefaults.matterDensity, 0.60);
    expect(AppearanceDefaults.lightTransitionStart, 0.51);
    expect(AppearanceDefaults.lightTransitionFull, 0.79);
    expect(AppearanceDefaults.topFusionHeight, 0.11);
    expect(AppearanceDefaults.lightConvergence, const Color(0xFFF7F8F6));
  });

  test('library has 21 harmonies in four families', () {
    expect(ChromaticHarmonies.all.length, 21);
    expect(ChromaticHarmonyId.values.length, 21);
    expect(
      ChromaticHarmonies.inFamily(ChromaticHarmonyFamily.musicales).length,
      4,
    );
    expect(
      ChromaticHarmonies.inFamily(ChromaticHarmonyFamily.matieres).length,
      7,
    );
    expect(
      ChromaticHarmonies.inFamily(ChromaticHarmonyFamily.nocturnes).length,
      5,
    );
    expect(
      ChromaticHarmonies.inFamily(ChromaticHarmonyFamily.elegance).length,
      5,
    );
    final inventories = {
      for (final h in ChromaticHarmonies.all) h.titles.inventory.toARGB32(),
    };
    expect(inventories.length, 21);
  });

  test('six nocturnal expressions are dark', () {
    const darkIds = {
      ChromaticHarmonyId.nocturne,
      ChromaticHarmonyId.eclipse,
      ChromaticHarmonyId.midnightJazz,
      ChromaticHarmonyId.foretNocturne,
      ChromaticHarmonyId.ambre,
      ChromaticHarmonyId.velours,
    };
    expect(darkIds.length, 6);
    for (final id in ChromaticHarmonyId.values) {
      final h = ChromaticHarmonies.byId(id);
      final resolved = ResolvedAppearanceColors.resolve(harmonyId: id);
      expect(h.isDark, darkIds.contains(id));
      expect(resolved.isDark, darkIds.contains(id));
      expect(resolved.chrome.isDark, darkIds.contains(id));
      expect(resolved.lightConvergence, h.lightConvergence);
    }
  });

  test('classique titles surfaces and chrome match V4-UX-03-C1', () {
    final c = ResolvedAppearanceColors.resolve(
      harmonyId: ChromaticHarmonyId.classique,
    );
    expect(c.title(ChromaticRole.inventory), const Color(0xFF2C4C3B));
    expect(
      c.title(ChromaticRole.intermediateLocation),
      const Color(0xFF055233),
    );
    expect(c.title(ChromaticRole.materialContext), const Color(0xFF053C27));
    expect(c.title(ChromaticRole.containingGoods), const Color(0xFF054F5C));
    expect(c.title(ChromaticRole.goods), const Color(0xFF123476));
    expect(c.title(ChromaticRole.action), const Color(0xFF300C5E));
    expect(c.surface(SurfaceZone.master), const Color(0xFFDDDCD4));
    expect(c.surface(SurfaceZone.structuralParent), const Color(0xFFE4E0D4));
    expect(c.surface(SurfaceZone.materialContext), const Color(0xFFB7CBB9));
    expect(c.surface(SurfaceZone.materialContainer), const Color(0xFFB9C9D0));
    expect(c.lightConvergence, const Color(0xFFF7F8F6));
    expect(c.chrome.dominant, const Color(0xFF2C4C3B));
    expect(c.chrome.dominantDeep, const Color(0xFF1D3327));
    expect(c.chrome.selectionAccent, const Color(0xFFB7CBB9));
    expect(c.chrome.neutralSurface, const Color(0xFFF7F8F6));
  });

  test('mineral slate-blue titles match V4-UX-03-C2', () {
    final m = ChromaticHarmonies.mineral;
    expect(m.titles.inventory, const Color(0xFF354652));
    expect(m.titles.intermediateLocation, const Color(0xFF40566B));
    expect(m.titles.materialContext, const Color(0xFF183C59));
    expect(m.titles.containingGoods, const Color(0xFF315F65));
    expect(m.titles.goods, const Color(0xFF234B38));
    expect(m.titles.action, const Color(0xFF28143F));
  });

  test('existing five harmonies preserved', () {
    expect(ChromaticHarmonies.jazz.titles.inventory, const Color(0xFF626052));
    expect(ChromaticHarmonies.funk.titles.inventory, const Color(0xFF66604B));
    expect(ChromaticHarmonies.swing.titles.inventory, const Color(0xFF655F56));
    expect(
      ChromaticHarmonies.classique.titles.inventory,
      const Color(0xFF2C4C3B),
    );
    expect(ChromaticHarmonies.mineral.surfaces.master, const Color(0xFFD5D9DE));
  });

  test('nocturne convergence and titles match V4-UX-03-C3', () {
    final n = ChromaticHarmonies.nocturne;
    expect(n.lightConvergence, const Color(0xFF171E2B));
    expect(n.surfaces.master, const Color(0xFF202A3A));
    expect(n.titles.inventory, const Color(0xFFB8C4D4));
    final resolved = ResolvedAppearanceColors.resolve(
      harmonyId: ChromaticHarmonyId.nocturne,
    );
    expect(resolved.chrome.dominant, const Color(0xFF151D30));
    expect(resolved.chrome.selectionAccent, const Color(0xFFA0C9E3));
    expect(resolved.chrome.isDark, isTrue);
  });

  test('unknown storage falls back to mineral', () {
    expect(ChromaticHarmonyId.parse('unknown'), ChromaticHarmonyId.mineral);
    expect(
      ChromaticHarmonyId.parse('midnight_jazz'),
      ChromaticHarmonyId.midnightJazz,
    );
  });
}
