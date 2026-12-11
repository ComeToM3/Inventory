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

    test('concepts §7 : objet désigné et composés', () {
      expect(
        InventoryIconResolver.resolveKey(
          name: 'Guitare acoustique Yamaha',
          type: NodeType.item,
        ),
        'guitar',
      );
      expect(
        InventoryIconResolver.resolveKey(
          name: 'Café instantané noisette',
          type: NodeType.item,
        ),
        'local_cafe',
      );
      expect(
        InventoryIconResolver.resolveKey(
          name: 'Perceuse sans fil DeWalt',
          type: NodeType.item,
        ),
        'drill',
      );
      // Objet = sac ; randonnée = usage/complément — pas l’activité hiking.
      expect(
        InventoryIconResolver.resolveKey(
          name: 'Sac de randonnée 45 L',
          type: NodeType.item,
        ),
        'hiking_pack',
      );
      expect(
        InventoryIconResolver.resolveKey(
          name: 'Câble de recharge USB-C',
          type: NodeType.item,
        ),
        'cable',
      );
      expect(
        InventoryIconResolver.resolveKey(
          name: 'Livre de gestion',
          type: NodeType.item,
        ),
        'menu_book',
      );
      expect(
        InventoryIconResolver.resolveKey(
          name: 'Ordinateur',
          type: NodeType.item,
        ),
        'computer',
      );
      expect(
        InventoryIconResolver.resolveKey(
          name: 'Boîte à outils',
          type: NodeType.itemContainer,
        ),
        'toolbox',
      );
      expect(
        InventoryIconResolver.resolveKey(
          name: 'sac a dos Osprey',
          type: NodeType.itemContainer,
        ),
        'backpack',
      );
      expect(
        InventoryIconResolver.resolveKey(
          name: 'Sac de couchage',
          type: NodeType.item,
        ),
        'sleeping_bag',
      );
      expect(
        InventoryIconResolver.resolveKey(
          name: 'Chargeur USB-C',
          type: NodeType.item,
        ),
        'charger',
      );
      expect(
        InventoryIconResolver.resolveKey(
          name: 'Cafetière',
          type: NodeType.item,
        ),
        'coffee_maker',
      );
    });

    test('linguistique : abréviation et faute', () {
      expect(
        InventoryIconResolver.resolveKey(
          name: 'ordi',
          type: NodeType.item,
        ),
        'computer',
      );
      expect(
        InventoryIconResolver.resolveKey(
          name: 'percuse sans fil DeWalt',
          type: NodeType.item,
        ),
        'drill',
      );
      expect(
        InventoryIconResolver.resolveKey(
          name: 'telehone',
          type: NodeType.item,
        ),
        anyOf('smartphone', 'phone'),
      );
    });

    test('ambiguïté par coordination : abstention', () {
      expect(
        InventoryIconResolver.resolveKey(
          name: 'Telephone ou ordinateur',
          type: NodeType.item,
        ),
        isNull,
      );
    });

    test('stopword EN the ne sélectionne pas tea', () {
      expect(
        InventoryIconResolver.resolveKey(
          name: 'The box',
          type: NodeType.itemContainer,
        ),
        isNot('tea'),
      );
    });
  });
}
