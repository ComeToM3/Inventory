import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/environment/environment_affinity.dart';
import 'package:inventory/core/environment/environment_catalog.dart';

/// V4-REF-17/19/19-C1 — référentiels hiérarchiques, structure de base de
/// Stock et présélection de la position (ENV-02, ENV-04).
void main() {
  final epoch = DateTime.utc(2026);
  InventoryNode node(
    String id,
    String name, {
    String parentId = 'root',
    NodeType type = NodeType.location,
  }) => InventoryNode(
    id: id,
    parentId: parentId,
    space: InventorySpace.stock,
    name: name,
    type: type,
    condition: null,
    quantity: null,
    valuation: null,
    status: NodeStatus.active,
    withdrawalReason: null,
    withdrawnAt: null,
    createdAt: epoch,
    updatedAt: epoch,
  );

  List<String> ids(Iterable<CataloguePlace> places) =>
      [for (final p in places) p.id];

  group('EnvironmentCatalog', () {
    test('maison : Stock pédagogique, trois niveaux', () {
      final places = EnvironmentCatalog.stockBaseFor({UsageContext.personal});
      expect(ids(places), [
        'home',
        'kitchen',
        'fridge',
        'milk',
        'pantry',
        'rice',
        'freezer',
        'frozen_vegetables',
        'bathroom',
        'bath_cabinet',
        'toothpaste',
        'laundry',
        'laundry_shelf',
        'laundry_soap',
      ]);
      final byId = {for (final p in places) p.id: p};
      expect(byId['fridge']!.parent, 'kitchen');
      expect(byId['fridge']!.type, NodeType.itemContainer);
      expect(byId['milk']!.parent, 'fridge');
      expect(byId['milk']!.type, NodeType.item);
      expect(byId['kitchen']!.type, NodeType.location);
      expect(byId['home']!.parent, isNull);
    });

    test('V4-REF-21-C1 : une branche par orientation, ses lieux dedans', () {
      for (final context in UsageContext.offered) {
        for (final space in InventorySpace.environmentSpaces) {
          final places = EnvironmentCatalog.baseFor(space, {context});
          final top = [for (final p in places) if (p.parent == null) p];
          expect(top, hasLength(1), reason: '$context ${space.name}');
          expect(top.single.orientation, isTrue);
          expect(top.single.type, NodeType.location);
          expect(places.first, top.single, reason: 'créé avant ses lieux');
        }
      }
      expect(EnvironmentCatalog.byId('home')!.name, 'Maison ou appartement');
      expect(EnvironmentCatalog.byId('company')!.name, 'Entreprise');
      expect(EnvironmentCatalog.designatedBy('Maison')!.id, 'home');
      expect(
        EnvironmentCatalog.all.where((p) => p.orientation).map((p) => p.id),
        ['home', 'company'],
      );
    });

    test('V4-REF-20 : deux orientations proposées, les retirées ne '
        'constituent plus rien', () {
      expect(UsageContext.offered, [
        UsageContext.personal,
        UsageContext.business,
      ]);
      for (final retired in [
        UsageContext.professional,
        UsageContext.organization,
      ]) {
        for (final space in InventorySpace.environmentSpaces) {
          expect(EnvironmentCatalog.baseFor(space, {retired}), isEmpty);
        }
        expect(EnvironmentCatalog.byId(retired == UsageContext.professional
            ? 'office'
            : 'secretariat'), isNotNull, reason: 'identité conservée');
      }
    });

    test('Biens maison et entreprise : hiérarchie pédagogique distincte', () {
      expect(
        [
          for (final p in EnvironmentCatalog.baseFor(
            InventorySpace.goods,
            {UsageContext.personal},
          ))
            p.nameIn(InventorySpace.goods),
        ],
        [
          'Maison ou appartement',
          'Chambre principale',
          'Bureau',
          'Ordinateur',
          'Salon',
          'Étui à guitare',
          'Guitare',
          'Bibliothèque',
          'Livre',
          'Garage',
          'Support de musculation',
          'Haltères',
          'Coffre à outils',
          'Perceuse',
        ],
      );
      expect(
        [
          for (final p in EnvironmentCatalog.baseFor(
            InventorySpace.goods,
            {UsageContext.business},
          ))
            p.nameIn(InventorySpace.goods),
        ],
        [
          'Entreprise',
          'Bureau',
          'Poste de travail',
          'Ordinateur',
          'Classeur',
          'Documents',
          'Atelier',
          'Coffre à outils',
          'Perceuse',
          'Établi',
          'Étau',
          'Entrepôt',
          'Zone de manutention',
          'Chariot',
        ],
      );
    });

    test('À acheter : structures de Stock et Biens, sans éléments simples', () {
      for (final context in UsageContext.offered) {
        final toBuy = ids(
          EnvironmentCatalog.baseFor(InventorySpace.toBuy, {context}),
        );
        final union = {
          ...ids(
            EnvironmentCatalog.baseFor(InventorySpace.stock, {context})
                .where((p) => p.type != NodeType.item),
          ),
          ...ids(
            EnvironmentCatalog.baseFor(InventorySpace.goods, {context})
                .where((p) => p.type != NodeType.item),
          ),
        };
        expect(toBuy.toSet(), union);
        expect(toBuy, hasLength(union.length));
        expect(
          EnvironmentCatalog.baseFor(InventorySpace.toBuy, {context})
              .every((p) => p.type != NodeType.item),
          isTrue,
        );
      }
    });

    test('chaque référentiel : trois niveaux, parents d’abord, natures valides',
        () {
      for (final context in UsageContext.offered) {
        for (final space in [InventorySpace.stock, InventorySpace.goods]) {
          final places = EnvironmentCatalog.baseFor(space, {context});
          expect(
            places.where((p) => p.parent != null && p.type == NodeType.location),
            hasLength(3),
            reason: '$context ${space.name} emplacements',
          );
          expect(
            places.where((p) => p.type == NodeType.itemContainer),
            hasLength(5),
            reason: '$context ${space.name} contenants',
          );
          expect(
            places.where((p) => p.type == NodeType.item),
            hasLength(5),
            reason: '$context ${space.name} éléments simples',
          );
          final seen = <String>{};
          for (final place in places) {
            final parent = place.parent;
            if (parent != null) {
              expect(seen, contains(parent), reason: place.id);
              expect(
                EnvironmentCatalog.byId(parent)!.type.canContain,
                isTrue,
              );
            }
            expect(
              place.type,
              anyOf(NodeType.location, NodeType.itemContainer, NodeType.item),
            );
            seen.add(place.id);
          }
        }
      }
    });

    test('noms des biens constitués uniques dans Biens (LIN-02)', () {
      for (final context in UsageContext.offered) {
        final names = [
          for (final place in EnvironmentCatalog.baseFor(
            InventorySpace.goods,
            {context},
          ))
            if (place.type.isItem)
              EnvironmentCatalog.placeKey(place.nameIn(InventorySpace.goods)),
        ];
        expect(names.toSet(), hasLength(names.length), reason: '$context');
      }
    });

    test('familles multiples : union sans doublon', () {
      final places = ids(
        EnvironmentCatalog.stockBaseFor(UsageContext.values.toSet()),
      );
      expect(places.toSet(), hasLength(places.length));
      expect(places, containsAll(['fridge', 'freezer', 'company_stockroom']));
      expect(places, isNot(contains('office')));
    });

    test('aucune famille : aucune structure', () {
      expect(EnvironmentCatalog.stockBaseFor({}), isEmpty);
    });

    test('lieux sémantiques : reconnus, jamais constitués', () {
      final base = ids(
        EnvironmentCatalog.stockBaseFor(UsageContext.values.toSet()),
      );
      for (final id in ['workspace', 'production']) {
        expect(EnvironmentCatalog.byId(id), isNotNull);
        expect(base, isNot(contains(id)));
      }
      expect(base, isNot(contains('garage')));
      expect(
        ids(EnvironmentCatalog.baseFor(
          InventorySpace.goods,
          {UsageContext.personal},
        )),
        contains('garage'),
      );
    });

    test('clé de lieu : casse, accents, pluriels, alias', () {
      final bathroom = EnvironmentCatalog.byId('bathroom')!;
      expect(bathroom.designates('salle de bain'), isTrue);
      expect(bathroom.designates('SALLE DE BAINS'), isTrue);
      expect(bathroom.designates("Salle d'eau"), isTrue);
      expect(bathroom.designates('Salle'), isFalse);
      expect(EnvironmentCatalog.byId('warehouse')!.designates('entrepot'),
          isTrue);
      expect(EnvironmentCatalog.designatedBy('Frigo')!.id, 'fridge');
      expect(EnvironmentCatalog.designatedBy('Cellier')!.id, 'pantry');
      expect(EnvironmentCatalog.designatedBy('Réception')!.id, 'reception');
      expect(EnvironmentCatalog.designatedBy('Cave'), isNull);
    });

    test('homonymes du catalogue : la nature départage', () {
      expect(
        EnvironmentCatalog.designatedBy('Bureau', type: NodeType.location)!.id,
        'office',
      );
      expect(
        EnvironmentCatalog.designatedBy(
          'Bureau',
          type: NodeType.itemContainer,
        )!.id,
        'desk',
      );
    });

    test('stockage des familles : valeurs stables', () {
      expect(UsageContext.tryParse('business'), UsageContext.business);
      expect(UsageContext.tryParse('organization'), UsageContext.organization);
      expect(UsageContext.tryParse('martian'), isNull);
    });
  });

  group('EnvironmentAffinity', () {
    test('exemples des mandats (genres de lieux)', () {
      expect(EnvironmentAffinity.placesFor('Café', NodeType.item).first,
          'pantry');
      expect(EnvironmentAffinity.placesFor('Lait', NodeType.item).first,
          'fridge');
      expect(EnvironmentAffinity.placesFor('Shampooing', NodeType.item).first,
          'bathroom');
      expect(EnvironmentAffinity.placesFor('Détergent', NodeType.item).first,
          'laundry');
      expect(
        EnvironmentAffinity.placesFor('Papier imprimante', NodeType.item),
        containsAllInOrder(['supplies', 'office', 'desk']),
      );
      expect(EnvironmentAffinity.placesFor('Perceuse', NodeType.item).take(2),
          ['tools', 'workshop']);
    });

    test('papier : le sens prime sur le mot', () {
      expect(
        EnvironmentAffinity.placesFor('Papier toilette', NodeType.item).first,
        'bathroom',
      );
    });

    test('abstention du résolveur : aucune proposition', () {
      expect(EnvironmentAffinity.placesFor('Zx qwv', NodeType.item), isEmpty);
      expect(
        EnvironmentAffinity.placesFor('Cuisine', NodeType.location),
        isEmpty,
      );
    });

    test('nœud réel reconnu par nom, alias ou concept, selon sa nature', () {
      expect(EnvironmentAffinity.placeOfLocation('Bureau'), 'office');
      expect(
        EnvironmentAffinity.placeOfLocation(
          'Bureau',
          type: NodeType.itemContainer,
        ),
        'desk',
      );
      expect(EnvironmentAffinity.placeOfLocation('Cellier'), 'pantry');
      expect(EnvironmentAffinity.placeOfLocation('Frigo'), 'fridge');
      expect(EnvironmentAffinity.placeOfLocation('Réserve'), 'stockroom');
      expect(
        EnvironmentAffinity.placeOfLocation('Armoire à fournitures'),
        'supplies',
      );
      expect(EnvironmentAffinity.placeOfLocation('Grenier'), isNull);
    });

    group('présélection hiérarchique', () {
      final kitchen = node('k', 'Cuisine');
      final fridge = node(
        'f',
        'Réfrigérateur',
        parentId: 'k',
        type: NodeType.itemContainer,
      );
      final pantry = node(
        'p',
        'Garde-manger',
        parentId: 'k',
        type: NodeType.itemContainer,
      );
      final bedroom = node('c', 'Chambre');
      final desk = node(
        'd',
        'Bureau',
        parentId: 'c',
        type: NodeType.itemContainer,
      );
      final dresser = node(
        'm',
        'Commode',
        parentId: 'c',
        type: NodeType.itemContainer,
      );
      final bath = node('b', 'Salle de bain');
      final laundry = node('l', 'Buanderie');
      final home = [
        kitchen,
        fridge,
        pantry,
        bedroom,
        desk,
        dresser,
        bath,
        laundry,
      ];
      const links = {
        'k': 'kitchen',
        'f': 'fridge',
        'p': 'pantry',
        'c': 'bedroom',
        'd': 'desk',
        'm': 'dresser',
        'b': 'bathroom',
        'l': 'laundry',
      };

      InventoryNode? preselect(
        String name, {
        List<InventoryNode>? real,
        Map<String, String> placeOfNode = links,
      }) => EnvironmentAffinity.preselect(
        name: name,
        type: NodeType.item,
        real: real ?? home,
        placeOfNode: placeOfNode,
      );

      test('exemples du mandat : la branche exacte', () {
        expect(preselect('Café'), pantry);
        expect(preselect('Lait'), fridge);
        expect(preselect('Shampooing'), bath);
        expect(preselect('Papier imprimante'), desk);
        expect(preselect('Détergent'), laundry);
        expect(preselect('Chemise'), dresser);
      });

      test('sans liens : reconnus par nom et nature', () {
        expect(preselect('Lait', placeOfNode: const {}), fridge);
        expect(preselect('Papier imprimante', placeOfNode: const {}), desk);
      });

      test('travail : armoire de fournitures avant le bureau', () {
        final office = node('o', 'Bureau');
        final cabinet = node(
          'a',
          'Armoire de bureau',
          parentId: 'o',
          type: NodeType.itemContainer,
        );
        expect(
          preselect(
            'Papier imprimante',
            real: [office, cabinet],
            placeOfNode: {'o': 'office', 'a': 'office_cabinet'},
          ),
          cabinet,
        );
      });

      test('homonymes : le contexte hiérarchique départage', () {
        final garage = node('g', 'Garage');
        final garageFridge = node(
          'f2',
          'Frigo',
          parentId: 'g',
          type: NodeType.itemContainer,
        );
        expect(
          preselect('Lait', real: [...home, garage, garageFridge]),
          fridge,
        );
      });

      test('homonymes sans contexte distinctif : aucune présélection, '
          'propositions offertes', () {
        final other = node('f2', 'Frigo', type: NodeType.itemContainer);
        final real = [
          node('f1', 'Réfrigérateur', type: NodeType.itemContainer),
          other,
        ];
        expect(preselect('Lait', real: real, placeOfNode: const {}), isNull);
        expect(
          EnvironmentAffinity.suggest(
            name: 'Lait',
            type: NodeType.item,
            real: real,
          ),
          hasLength(2),
        );
      });

      test('lien d’identité : élément renommé toujours reconnu', () {
        final renamed = node(
          'f',
          'Frigo du bas',
          parentId: 'k',
          type: NodeType.itemContainer,
        );
        expect(preselect('Lait', real: [kitchen, renamed, pantry]), renamed);
      });

      test('nom inconnu ou lieu absent : aucune présélection', () {
        expect(preselect('Zx qwv'), isNull);
        expect(preselect(''), isNull);
        expect(preselect('Perceuse'), isNull);
      });

      test('un emplacement n’est jamais présélectionné pour un lieu', () {
        expect(
          EnvironmentAffinity.preselect(
            name: 'Cuisine',
            type: NodeType.location,
            real: home,
          ),
          isNull,
        );
      });
    });
  });
}
