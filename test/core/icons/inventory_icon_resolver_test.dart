import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/icons/inventory_icon_catalog.dart';
import 'package:inventory/core/icons/inventory_icon_resolver.dart';

void main() {
  group('InventoryIconResolver', () {
    test('clé manuelle connue prime sur le titre', () {
      final key = InventoryIconResolver.resolveKey(
        name: 'Chaise',
        type: NodeType.item,
        manualKey: 'lamp',
      );
      expect(key, 'lamp');
      expect(InventoryIconCatalog.isKnown('lamp'), isTrue);
    });

    test('sans clé manuelle : résolution selon le titre', () {
      final key = InventoryIconResolver.resolveKey(
        name: 'Lampe',
        type: NodeType.item,
        manualKey: null,
      );
      expect(key, isNotNull);
      expect(key, 'lamp');
    });

    test('clé vide ou inconnue revient au mode automatique', () {
      expect(
        InventoryIconResolver.resolveKey(
          name: 'Lampe',
          type: NodeType.item,
          manualKey: '',
        ),
        'lamp',
      );
      expect(
        InventoryIconResolver.resolveKey(
          name: 'Lampe',
          type: NodeType.item,
          manualKey: 'cle_inconnue_xyz',
        ),
        'lamp',
      );
    });

    test('titre stocké distinct de la présentation n’altère pas la résolution', () {
      // normalize lowercases; typed casing does not change the key.
      expect(
        InventoryIconResolver.resolveKey(
          name: 'lampe',
          type: NodeType.item,
        ),
        InventoryIconResolver.resolveKey(
          name: 'Lampe',
          type: NodeType.item,
        ),
      );
    });
  });
}
