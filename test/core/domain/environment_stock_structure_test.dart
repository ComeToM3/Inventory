import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/inventory_tree_controller.dart';
import 'package:inventory/core/backup/backup_exporter.dart';
import 'package:inventory/core/backup/backup_restorer.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/permanent_roots.dart';
import 'package:inventory/core/domain/purchase_models.dart';
import 'package:inventory/core/domain/stock_quantity.dart';
import 'package:inventory/core/environment/environment_catalog.dart';
import 'package:inventory/core/environment/environment_links.dart';
import 'package:path/path.dart' as p;

import '../../helpers/engine_fixtures.dart';

/// V4-REF-19 / 19-C1 / 19-C2 / 20 — structures de base des trois espaces
/// (ENV-02), constitution unique, identité et propagation structurelle
/// (ENV-03), confirmation progressive (ENV-06).
void main() {
  late InventoryDatabase database;
  late InventoryEngine engine;
  const home = {UsageContext.personal};
  const business = {UsageContext.business};

  setUp(() async {
    database = InventoryDatabase(NativeDatabase.memory());
    engine = InventoryEngine(database);
    for (final space in InventorySpace.environmentSpaces) {
      await engine.ensurePermanentRoot(space: space);
    }
  });

  tearDown(() async {
    await database.close();
  });

  Future<List<InventoryNode>> rootChildren(InventorySpace space) async =>
      engine.getChildren((await engine.rootFor(space)).id);

  /// Space nodes as « Parent/Enfant (type) » lines, depth first.
  Future<List<String>> tree(InventorySpace space) async {
    final lines = <String>[];
    Future<void> walk(String parentId, String prefix) async {
      for (final node in await engine.getChildren(parentId)) {
        final path = '$prefix${node.name}';
        lines.add('$path (${node.type.name})');
        await walk(node.id, '$path/');
      }
    }

    await walk((await engine.rootFor(space)).id, '');
    return lines;
  }

  Future<InventoryNode> nodeAt(InventorySpace space, String path) async {
    var parentId = (await engine.rootFor(space)).id;
    late InventoryNode node;
    for (final name in path.split('/')) {
      node = (await engine.getChildren(parentId))
          .singleWhere((n) => n.name == name);
      parentId = node.id;
    }
    return node;
  }

  Future<InventoryNode> stockNode(String path) =>
      nodeAt(InventorySpace.stock, path);
  Future<InventoryNode> goodsNode(String path) =>
      nodeAt(InventorySpace.goods, path);
  Future<InventoryNode> toBuyNode(String path) =>
      nodeAt(InventorySpace.toBuy, path);

  Future<bool> confirmed(InventoryNode node) async =>
      !(await engine.unconfirmedNodeIds()).contains(node.id);

  Future<void> deleteBranch(InventoryNode node) async {
    for (final child in await engine.getChildren(node.id)) {
      await deleteBranch(child);
    }
    await engine.deleteNodePermanently(node.id);
  }

  Future<List<String>> pending() async => [
    for (final entry in await engine.pendingCorrespondences())
      '${entry.space.name}:${entry.name}',
  ];

  Future<InventoryNode> store(String name, String path) async =>
      engine.createUnderRoot(
        name: name,
        type: NodeType.item,
        space: InventorySpace.stock,
        parentId: (await stockNode(path)).id,
      );

  var sequence = 0;

  /// Node as an earlier version stored it, without propagation.
  Future<String> legacy(
    String name, {
    NodeType type = NodeType.location,
    InventorySpace space = InventorySpace.stock,
    String? parentId,
    String? iconKey,
  }) async {
    final root = await (database.select(database.nodes)
          ..where((n) => n.id.equals(PermanentRoots.idFor(space))))
        .getSingle();
    final id = 'legacy-${sequence++}';
    final now = DateTime.utc(2026).toIso8601String();
    await database.into(database.nodes).insert(
      NodesCompanion.insert(
        id: id,
        inventoryId: root.inventoryId,
        parentId: Value(parentId ?? root.id),
        space: Value(space.storageValue),
        name: name,
        nodeType: type.storageValue,
        quantity: Value(switch ((space, type)) {
          (InventorySpace.stock, NodeType.item) => 2,
          (InventorySpace.goods, NodeType.item || NodeType.itemContainer) =>
            1,
          _ => null,
        }),
        stockUnit: Value(
          space == InventorySpace.stock && type == NodeType.item
              ? stockUnitSentinel
              : null,
        ),
        valueMode: const Value(null),
        financialValueCents: const Value(null),
        siblingOrder: Value(sequence),
        iconKey: Value(iconKey),
        awaitingSheetConsultation: const Value(true),
        createdAt: now,
        updatedAt: now,
      ),
    );
    return id;
  }

  const m = 'Maison ou appartement';
  const e = 'Entreprise';
  const homeStock = [
    '$m (location)',
    '$m/Cuisine (location)',
    '$m/Cuisine/Réfrigérateur (itemContainer)',
    '$m/Cuisine/Réfrigérateur/Lait (item)',
    '$m/Cuisine/Garde-manger (itemContainer)',
    '$m/Cuisine/Garde-manger/Riz (item)',
    '$m/Cuisine/Congélateur (itemContainer)',
    '$m/Cuisine/Congélateur/Légumes surgelés (item)',
    '$m/Salle de bain (location)',
    '$m/Salle de bain/Armoire (itemContainer)',
    '$m/Salle de bain/Armoire/Dentifrice (item)',
    '$m/Buanderie (location)',
    '$m/Buanderie/Étagère (itemContainer)',
    '$m/Buanderie/Étagère/Savon à lessive (item)',
  ];
  const homeGoods = [
    '$m (location)',
    '$m/Chambre principale (location)',
    '$m/Chambre principale/Bureau (itemContainer)',
    '$m/Chambre principale/Bureau/Ordinateur (item)',
    '$m/Salon (location)',
    '$m/Salon/Étui à guitare (itemContainer)',
    '$m/Salon/Étui à guitare/Guitare (item)',
    '$m/Salon/Bibliothèque (itemContainer)',
    '$m/Salon/Bibliothèque/Livre (item)',
    '$m/Garage (location)',
    '$m/Garage/Support de musculation (itemContainer)',
    '$m/Garage/Support de musculation/Haltères (item)',
    '$m/Garage/Coffre à outils (itemContainer)',
    '$m/Garage/Coffre à outils/Perceuse (item)',
  ];
  const homeToBuy = [
    '$m (location)',
    '$m/Cuisine (location)',
    '$m/Cuisine/Réfrigérateur (itemContainer)',
    '$m/Cuisine/Garde-manger (itemContainer)',
    '$m/Cuisine/Congélateur (itemContainer)',
    '$m/Chambre principale (location)',
    '$m/Chambre principale/Bureau (itemContainer)',
    '$m/Salon (location)',
    '$m/Salon/Étui à guitare (itemContainer)',
    '$m/Salon/Bibliothèque (itemContainer)',
    '$m/Garage (location)',
    '$m/Garage/Support de musculation (itemContainer)',
    '$m/Garage/Coffre à outils (itemContainer)',
    '$m/Salle de bain (location)',
    '$m/Salle de bain/Armoire (itemContainer)',
    '$m/Buanderie (location)',
    '$m/Buanderie/Étagère (itemContainer)',
  ];

  /// Structures outside the home base structure.
  Future<List<String>> mine(InventorySpace space) async {
    final base = switch (space) {
      InventorySpace.stock => homeStock,
      InventorySpace.goods => homeGoods,
      InventorySpace.toBuy => homeToBuy,
      InventorySpace.analysis => const <String>[],
    };
    return [
      for (final line in await tree(space))
        if (!base.contains(line)) line,
    ];
  }

  group('référentiels des deux orientations', () {
    test('maison : Stock et Biens pédagogiques, À acheter les structures',
        () async {
      final outcome = await engine.constituteEnvironment(home);
      expect(await tree(InventorySpace.stock), homeStock);
      expect(await tree(InventorySpace.goods), homeGoods);
      expect(await tree(InventorySpace.toBuy), homeToBuy);
      expect(outcome.createdIn(InventorySpace.stock), hasLength(14));
      expect(outcome.createdIn(InventorySpace.goods), hasLength(14));
      expect(outcome.createdIn(InventorySpace.toBuy), hasLength(17));
      final fridge = await stockNode('$m/Cuisine/Réfrigérateur');
      expect(fridge.quantity, isNull);
      expect(fridge.awaitingSheetConsultation, isTrue);
      final milk = await stockNode('$m/Cuisine/Réfrigérateur/Lait');
      expect(milk.type, NodeType.item);
      expect(milk.quantity, StockLevel.full.storageQuarters);
      expect(milk.stockReference, isNull, reason: 'aucune quantité fictive');
      expect(milk.awaitingConfirmation, isTrue);
      final computer = await goodsNode(
        '$m/Chambre principale/Bureau/Ordinateur',
      );
      expect(computer.quantity, 1);
      expect(computer.valuation, isNull);
      expect(computer.awaitingConfirmation, isTrue);
      for (final space in InventorySpace.environmentSpaces) {
        expect([for (final n in await rootChildren(space)) n.name], [m],
            reason: 'une seule branche sous Inventaire');
      }
      final house = await goodsNode(m);
      expect(house.awaitingConfirmation, isTrue);
      expect(house.awaitingSheetConsultation, isTrue);
      expect(
        await tree(InventorySpace.goods),
        isNot(contains('$m/Cuisine (location)')),
        reason: 'les structures de Stock ne sont pas imposées à Biens',
      );
      expect(
        (await tree(InventorySpace.toBuy)).where((l) => l.contains('(item)')),
        isEmpty,
      );
    });

    test('entreprise', () async {
      await engine.constituteEnvironment(business);
      expect(await tree(InventorySpace.stock), [
        '$e (location)',
        '$e/Réserve (location)',
        '$e/Réserve/Étagère (itemContainer)',
        '$e/Réserve/Étagère/Matières premières (item)',
        '$e/Réserve/Bac de rangement (itemContainer)',
        '$e/Réserve/Bac de rangement/Emballages (item)',
        '$e/Espace administratif (location)',
        '$e/Espace administratif/Armoire (itemContainer)',
        '$e/Espace administratif/Armoire/Papier (item)',
        '$e/Espace administratif/Tiroir (itemContainer)',
        '$e/Espace administratif/Tiroir/Stylos (item)',
        "$e/Espace d'entretien (location)",
        "$e/Espace d'entretien/Armoire (itemContainer)",
        "$e/Espace d'entretien/Armoire/Désinfectant (item)",
      ]);
      expect(await tree(InventorySpace.goods), [
        '$e (location)',
        '$e/Bureau (location)',
        '$e/Bureau/Poste de travail (itemContainer)',
        '$e/Bureau/Poste de travail/Ordinateur (item)',
        '$e/Bureau/Classeur (itemContainer)',
        '$e/Bureau/Classeur/Documents (item)',
        '$e/Atelier (location)',
        '$e/Atelier/Coffre à outils (itemContainer)',
        '$e/Atelier/Coffre à outils/Perceuse (item)',
        '$e/Atelier/Établi (itemContainer)',
        '$e/Atelier/Établi/Étau (item)',
        '$e/Entrepôt (location)',
        '$e/Entrepôt/Zone de manutention (itemContainer)',
        '$e/Entrepôt/Zone de manutention/Chariot (item)',
      ]);
      expect(
        (await tree(InventorySpace.toBuy)).where((l) => l.contains('(item)')),
        isEmpty,
      );
      expect(await tree(InventorySpace.toBuy), hasLength(17));
    });

    test('les deux : deux branches distinctes, chaque lieu une fois par '
        'espace', () async {
      await engine.constituteEnvironment({...home, ...business});
      for (final space in InventorySpace.environmentSpaces) {
        final lines = await tree(space);
        expect(lines.toSet(), hasLength(lines.length));
        expect([for (final n in await rootChildren(space)) n.name], [m, e]);
      }
      expect(
        await tree(InventorySpace.goods),
        hasLength(14 + 11),
        reason: 'LIN-02 : Ordinateur, Coffre à outils et Perceuse déjà pris',
      );
    });

    test('éléments constitués : réels, non confirmés, non consultés',
        () async {
      await engine.constituteEnvironment(home);
      final unconfirmed = await engine.unconfirmedNodeIds();
      expect(unconfirmed, hasLength(14 + 14 + 17));
      final salon = await goodsNode('$m/Salon');
      expect(salon.awaitingConfirmation, isTrue);
      expect(salon.awaitingSheetConsultation, isTrue);
    });

    test('orientations retirées : plus rien constitué', () async {
      for (final retired in [
        UsageContext.professional,
        UsageContext.organization,
      ]) {
        final outcome = await engine.constituteEnvironment({retired});
        expect(outcome.changed, isFalse);
      }
      for (final space in InventorySpace.environmentSpaces) {
        expect(await rootChildren(space), isEmpty);
      }
      await engine.constituteEnvironment({
        UsageContext.personal,
        UsageContext.professional,
      });
      expect(await tree(InventorySpace.stock), homeStock);
      expect(UsageContext.offered, [
        UsageContext.personal,
        UsageContext.business,
      ]);
    });

    test('sans orientation : rien', () async {
      final outcome = await engine.constituteEnvironment(const {});
      expect(outcome.changed, isFalse);
      expect(await rootChildren(InventorySpace.stock), isEmpty);
    });
  });

  group('constitution unique', () {
    test('revalidée : aucun doublon, rien recréé', () async {
      await engine.constituteEnvironment(home);
      final again = await engine.constituteEnvironment(home);
      expect(again.changed, isFalse);
      expect(again.ambiguous, isEmpty);
      expect(await tree(InventorySpace.toBuy), homeToBuy);
    });

    test('renommé, déplacé ou supprimé, dans chaque espace : jamais recréé, '
        'descendants inclus', () async {
      await engine.constituteEnvironment(home);
      await engine.renameNode((await stockNode('$m/Cuisine/Réfrigérateur')).id,
          'Frigo');
      await engine.moveNode(
        (await stockNode('$m/Cuisine/Garde-manger')).id,
        (await stockNode('$m/Salle de bain')).id,
      );
      await deleteBranch(await stockNode('$m/Buanderie'));
      await deleteBranch(await goodsNode('$m/Garage'));
      await engine.renameNode((await goodsNode('$m/Salon')).id, 'Séjour');
      await deleteBranch(await toBuyNode('$m/Cuisine'));

      final again = await engine.constituteEnvironment(home);
      expect(again.changed, isFalse);
      expect(await tree(InventorySpace.stock), [
        '$m (location)',
        '$m/Cuisine (location)',
        '$m/Cuisine/Frigo (itemContainer)',
        '$m/Cuisine/Frigo/Lait (item)',
        '$m/Cuisine/Congélateur (itemContainer)',
        '$m/Cuisine/Congélateur/Légumes surgelés (item)',
        '$m/Salle de bain (location)',
        '$m/Salle de bain/Armoire (itemContainer)',
        '$m/Salle de bain/Armoire/Dentifrice (item)',
        '$m/Salle de bain/Garde-manger (itemContainer)',
        '$m/Salle de bain/Garde-manger/Riz (item)',
        '$m/Séjour (location)',
      ]);
      expect(await tree(InventorySpace.goods), isNot(contains(
        '$m/Garage (location)',
      )));
      expect(await tree(InventorySpace.goods), contains('$m/Séjour (location)'));
      expect(await confirmed(await stockNode('$m/Séjour')), isFalse,
          reason: 'un correspondant non confirmé suit, sans être confirmé');
      expect(
        (await tree(InventorySpace.toBuy)).where((l) => l.contains('Cuisine')),
        isEmpty,
      );
    });

    test('nature changée : ni recréé ni reconverti à la revalidation',
        () async {
      await engine.constituteEnvironment(home);
      await engine.convertLocationToItemContainer(
        (await goodsNode('$m/Garage')).id,
      );

      final again = await engine.constituteEnvironment(home);
      expect(again.changed, isFalse);
      final goods = await tree(InventorySpace.goods);
      expect(goods, contains('$m/Garage (itemContainer)'));
      expect(goods, isNot(contains('$m/Garage (location)')));
    });

    test('changement d’orientation puis retour : rien recréé', () async {
      await engine.constituteEnvironment(home);
      await deleteBranch(await goodsNode('$m/Garage'));
      await engine.constituteEnvironment(business);
      await engine.constituteEnvironment(home);
      expect(await tree(InventorySpace.goods),
          isNot(contains('$m/Garage (location)')));
    });

    test('orientation ajoutée ensuite : seuls ses lieux', () async {
      await engine.constituteEnvironment(home);
      final outcome = await engine.constituteEnvironment({
        ...home,
        ...business,
      });
      expect(outcome.createdIn(InventorySpace.goods), [
        e,
        'Bureau',
        'Poste de travail',
        'Classeur',
        'Documents',
        'Atelier',
        'Établi',
        'Étau',
        'Entrepôt',
        'Zone de manutention',
        'Chariot',
      ]);
    });

    test('inventaire existant : homonyme de même nature adopté, d’une autre '
        'nature signalé, rien converti ni déplacé', () async {
      final kitchen = await engine.createUnderRoot(
        name: 'CUISINE',
        type: NodeType.location,
        space: InventorySpace.stock,
      );
      final frigo = await engine.createUnderRoot(
        name: 'Frigo',
        type: NodeType.location,
        space: InventorySpace.stock,
        parentId: kitchen.id,
      );
      final outcome = await engine.constituteEnvironment(home);
      expect(outcome.adopted, contains('Cuisine'));
      expect(outcome.ambiguous, contains('Réfrigérateur'));
      expect((await engine.getNode(frigo.id)).type, NodeType.location);
      final links = await engine.placeOfLinkedNodes(InventorySpace.stock);
      expect(links[kitchen.id], 'kitchen');
      expect(links[frigo.id], isNull, reason: 'jamais une autre nature');
      expect(
        [for (final n in await engine.getChildren(kitchen.id)) n.name],
        ['Frigo', 'Garde-manger', 'Congélateur'],
      );
      expect(await confirmed(kitchen), isTrue,
          reason: 'un élément de l’utilisateur n’est jamais « proposé »');
      expect((await engine.getNode(kitchen.id)).parentId,
          PermanentRoots.stockId,
          reason: 'adopté sous Inventaire, jamais déplacé ni doublé');
      expect(await tree(InventorySpace.stock),
          isNot(contains('$m/Cuisine (location)')));
    });

    test('homonyme d’une autre branche : lieu distinct, base créée', () async {
      final chalet = await engine.createUnderRoot(
        name: 'Chalet',
        type: NodeType.location,
        space: InventorySpace.stock,
      );
      await engine.createUnderRoot(
        name: 'Réfrigérateur',
        type: NodeType.itemContainer,
        space: InventorySpace.stock,
        parentId: chalet.id,
      );
      await engine.constituteEnvironment(home);
      expect(await tree(InventorySpace.stock),
          contains('$m/Cuisine/Réfrigérateur (itemContainer)'));
    });

    test('homonymes : signalés, ni choix ni descendants créés', () async {
      for (final name in ['Cuisine', 'cuisine']) {
        await engine.createUnderRoot(
          name: name,
          type: NodeType.location,
          space: InventorySpace.stock,
        );
      }
      final outcome = await engine.constituteEnvironment(home);
      expect(outcome.ambiguous, contains('Cuisine'));
      expect(outcome.createdIn(InventorySpace.stock),
          isNot(contains('Réfrigérateur')));
    });
  });

  group('confirmation progressive', () {
    setUp(() => engine.constituteEnvironment(home));

    test('consultation, dépliage, réordonnancement : non confirmés', () async {
      final fridge = await stockNode('$m/Cuisine/Réfrigérateur');
      final pantry = await stockNode('$m/Cuisine/Garde-manger');
      final freezer = await stockNode('$m/Cuisine/Congélateur');
      await engine.markNodeSheetConsulted(fridge.id);
      await engine.getChildren(fridge.id);
      await engine.reorderSiblings(
        space: InventorySpace.stock,
        parentId: fridge.parentId,
        orderedIds: [pantry.id, fridge.id, freezer.id],
      );
      expect(await confirmed(fridge), isFalse);
      expect(await confirmed(pantry), isFalse);
      expect((await engine.getNode(fridge.id)).awaitingSheetConsultation,
          isFalse);
    });

    test('renommage : l’élément et ses ancêtres, consultation inchangée',
        () async {
      final fridge = await stockNode('$m/Cuisine/Réfrigérateur');
      final renamed = await engine.renameNode(fridge.id, 'Frigo');
      expect(renamed.awaitingConfirmation, isFalse);
      expect(renamed.awaitingSheetConsultation, isTrue, reason: 'DON-06');
      expect(await confirmed(await stockNode('$m/Cuisine')), isTrue);
      expect(await confirmed(await stockNode('$m/Cuisine/Garde-manger')), isFalse);
      expect(await confirmed(await stockNode('$m/Buanderie')), isFalse);
    });

    test('élément ajouté dedans : le contenant et ses ancêtres', () async {
      await store('Beurre', '$m/Cuisine/Réfrigérateur');
      expect(await confirmed(await stockNode('$m/Cuisine/Réfrigérateur')), isTrue);
      expect(await confirmed(await stockNode('$m/Cuisine')), isTrue);
      expect(await confirmed(await stockNode('$m/Cuisine/Garde-manger')), isFalse);
    });

    test('déplacement : l’élément et sa nouvelle branche, pas l’ancienne',
        () async {
      final pantry = await stockNode('$m/Cuisine/Garde-manger');
      final bath = await stockNode('$m/Salle de bain');
      await engine.moveNode(pantry.id, bath.id);
      expect(await confirmed(pantry), isTrue);
      expect(await confirmed(bath), isTrue);
      expect(await confirmed(await stockNode('$m/Cuisine')), isFalse);
    });

    test('caractéristique effectivement modifiée : confirmé ; identique : '
        'non', () async {
      final salon = await goodsNode('$m/Salon');
      await engine.updateDetails(salon.id, name: 'Salon');
      expect(await confirmed(salon), isFalse);
      await engine.updateDetails(salon.id, name: 'Salon', iconKey: 'sofa');
      expect(await confirmed(salon), isTrue);
    });

    test('créé par l’utilisateur : confirmé d’emblée', () async {
      final cave = await engine.createUnderRoot(
        name: 'Cave',
        type: NodeType.location,
      );
      expect(cave.awaitingConfirmation, isFalse);
      expect(await confirmed(cave), isTrue);
    });

    test('supprimé : retiré de l’ensemble', () async {
      final garage = await goodsNode('$m/Garage');
      await deleteBranch(garage);
      expect(await engine.unconfirmedNodeIds(), isNot(contains(garage.id)));
    });
  });

  group('propagation structurelle', () {
    test('Lait rangé dans Cuisine › Réfrigérateur : la branche dans Biens, '
        'correspondants réutilisés, produit non propagé', () async {
      await engine.constituteEnvironment(home);
      await store('Beurre', '$m/Cuisine/Réfrigérateur');
      await store('Yaourt', '$m/Cuisine/Réfrigérateur');
      expect(
        await tree(InventorySpace.goods),
        containsAll([
          '$m/Cuisine (location)',
          '$m/Cuisine/Réfrigérateur (itemContainer)',
          ...homeGoods,
        ]),
      );
      expect(
        await tree(InventorySpace.goods),
        isNot(contains('$m/Cuisine/Réfrigérateur/Beurre (item)')),
        reason: 'le produit reste dans Stock',
      );
      expect(await tree(InventorySpace.toBuy), homeToBuy,
          reason: 'déjà présent : rien ajouté');
      final fridge = await goodsNode('$m/Cuisine/Réfrigérateur');
      expect(fridge.quantity, 1);
      expect(fridge.awaitingConfirmation, isTrue,
          reason: 'la propagation ne confirme pas');
      expect(fridge.awaitingSheetConsultation, isTrue);
      expect(await engine.getChildren(fridge.id), isEmpty);
      expect(await confirmed(await goodsNode('$m/Salon')), isFalse);
      expect(
        (await engine.setValuation(
          fridge.id,
          const FinancialValuation(89900),
        )).valuation,
        const FinancialValuation(89900),
      );
    });

    test('élément créé par l’utilisateur : dans les trois espaces, '
        'hiérarchie et nature conservées', () async {
      await engine.constituteEnvironment(home);
      final cellar = await engine.createUnderRoot(
        name: 'Cave',
        type: NodeType.location,
        space: InventorySpace.stock,
      );
      await engine.createUnderRoot(
        name: 'Casier',
        type: NodeType.itemContainer,
        space: InventorySpace.toBuy,
        parentId: (await toBuyNode('Cave')).id,
      );
      for (final space in InventorySpace.environmentSpaces) {
        expect(await mine(space), ['Cave (location)',
            'Cave/Casier (itemContainer)'], reason: space.name);
      }
      expect(await confirmed(cellar), isTrue);
      expect(await confirmed(await goodsNode('Cave/Casier')), isFalse);
      expect(await confirmed(await toBuyNode('Cave')), isTrue,
          reason: 'élément ajouté dedans');
    });

    test('renommage et déplacement suivis par les correspondants non '
        'confirmés ; confirmés laissés tels quels', () async {
      await engine.constituteEnvironment(home);
      final cellar = await engine.createUnderRoot(
        name: 'Cave',
        type: NodeType.location,
        space: InventorySpace.stock,
      );
      final garage = await engine.createUnderRoot(
        name: 'Abri',
        type: NodeType.location,
        space: InventorySpace.stock,
      );
      await engine.renameNode((await goodsNode('Cave')).id, 'Ma cave');
      await engine.renameNode(cellar.id, 'Cellier');
      expect(await rootChildren(InventorySpace.toBuy),
          contains(predicate<InventoryNode>((n) => n.name == 'Cellier')));
      expect((await goodsNode('Ma cave')).id, isNotEmpty);

      await engine.moveNode(cellar.id, garage.id);
      expect(await mine(InventorySpace.toBuy), [
        'Abri (location)',
        'Abri/Cellier (location)',
      ]);
      expect(await mine(InventorySpace.goods),
          containsAll(['Ma cave (location)', 'Abri (location)']));
      expect(await confirmed(await toBuyNode('Abri/Cellier')), isFalse);
    });

    test('emplacement converti en bien contenant : suivi', () async {
      await engine.constituteEnvironment(home);
      final shelf = await engine.createUnderRoot(
        name: 'Étagère',
        type: NodeType.location,
      );
      await engine.convertLocationToItemContainer(shelf.id);
      expect(await mine(InventorySpace.stock),
          ['Étagère (itemContainer)']);
    });

    test('correspondant supprimé : jamais recréé, rien propagé dessous',
        () async {
      await engine.constituteEnvironment(home);
      await store('Beurre', '$m/Cuisine/Réfrigérateur');
      await deleteBranch(await goodsNode('$m/Cuisine'));
      await store('Yaourt', '$m/Cuisine/Réfrigérateur');
      expect(await tree(InventorySpace.goods), homeGoods);
    });

    test('source supprimée : correspondants conservés', () async {
      await engine.constituteEnvironment(home);
      final cellar = await engine.createUnderRoot(
        name: 'Cave',
        type: NodeType.location,
        space: InventorySpace.stock,
      );
      await engine.deleteNodePermanently(cellar.id);
      expect(await mine(InventorySpace.goods), ['Cave (location)']);
    });

    test('nom de bien déjà pris (LIN-02) : en attente, opération préservée',
        () async {
      await engine.constituteEnvironment(home);
      final garage = await goodsNode('$m/Garage');
      final appliance = await engine.createUnderRoot(
        name: 'Réfrigérateur',
        type: NodeType.item,
        parentId: garage.id,
      );
      final milk = await store('Beurre', '$m/Cuisine/Réfrigérateur');
      expect(milk.name, 'Beurre');
      expect(await pending(), ['goods:Réfrigérateur']);
      expect((await engine.getNode(appliance.id)).parentId, garage.id);

      await engine.renameNode(appliance.id, 'Congélateur');
      await store('Yaourt', '$m/Cuisine/Réfrigérateur');
      expect(await pending(), isEmpty);
      expect(await mine(InventorySpace.goods),
          contains('$m/Cuisine/Réfrigérateur (itemContainer)'));
    });

    test('homonyme d’une autre nature : signalé, jamais associé', () async {
      await engine.constituteEnvironment(home);
      await legacy(
        'Cave',
        type: NodeType.itemContainer,
        space: InventorySpace.goods,
      );
      await engine.createUnderRoot(
        name: 'Cave',
        type: NodeType.location,
        space: InventorySpace.stock,
      );
      expect(await mine(InventorySpace.goods), ['Cave (itemContainer)']);
      expect(await pending(), contains('goods:Cave'));
    });

    test('homonymes multiples : en attente, rien choisi ni créé', () async {
      await engine.constituteEnvironment(home);
      for (final name in ['Cave', 'cave']) {
        await legacy(name);
      }
      await engine.createUnderRoot(
        name: 'Cave',
        type: NodeType.location,
      );
      expect(await mine(InventorySpace.stock), hasLength(2));
      expect(await mine(InventorySpace.toBuy), ['Cave (location)']);
      expect(await pending(), ['stock:Cave']);
    });

    test('éléments distincts de l’utilisateur : chacun son correspondant',
        () async {
      await engine.constituteEnvironment(home);
      for (final name in ['Cave', 'cave']) {
        await engine.createUnderRoot(
          name: name,
          type: NodeType.location,
          space: InventorySpace.toBuy,
        );
      }
      expect(await mine(InventorySpace.stock), hasLength(2));
      expect(await pending(), isEmpty);
    });

    test('correspondant déjà présent sous une autre identité : réutilisé, '
        'jamais doublé', () async {
      await engine.constituteEnvironment(home);
      final goodsKitchen = await engine.createUnderRoot(
        name: 'Cuisine',
        type: NodeType.location,
        parentId: (await goodsNode(m)).id,
      );
      await engine.createUnderRoot(
        name: 'Réfrigérateur',
        type: NodeType.itemContainer,
        parentId: goodsKitchen.id,
      );
      expect(
        (await tree(InventorySpace.stock))
            .where((l) => l.endsWith('Réfrigérateur (itemContainer)')),
        ['$m/Cuisine/Réfrigérateur (itemContainer)'],
      );
      final goodsFridge = await goodsNode('$m/Cuisine/Réfrigérateur');
      expect(
        (await engine.placeOfLinkedNodes(InventorySpace.goods))[goodsFridge.id],
        'fridge',
      );
      expect(await confirmed(await stockNode('$m/Cuisine/Réfrigérateur')),
          isFalse);
    });

    test('validation après des structures de l’utilisateur : adoptées, '
        'jamais doublées', () async {
      final kitchen = await engine.createUnderRoot(
        name: 'Cuisine',
        type: NodeType.location,
        space: InventorySpace.stock,
      );
      await engine.constituteEnvironment(home);
      for (final space in [InventorySpace.stock, InventorySpace.toBuy]) {
        expect(
          (await tree(space)).where(
            (l) => l == 'Cuisine (location)' || l == '$m/Cuisine (location)',
          ),
          hasLength(1),
          reason: space.name,
        );
      }
      expect(
        await tree(InventorySpace.goods),
        isNot(contains('$m/Cuisine (location)')),
        reason: 'Cuisine n’est pas une pièce initiale de Biens',
      );
      expect(
        (await engine.placeOfLinkedNodes(InventorySpace.stock))[kitchen.id],
        'kitchen',
      );
    });

    test('produit déplacé dans une branche de base : branche propagée',
        () async {
      await engine.constituteEnvironment(home);
      final soap = await engine.createUnderRoot(
        name: 'Savon',
        type: NodeType.item,
        space: InventorySpace.stock,
      );
      await engine.moveNode(
        soap.id,
        (await stockNode('$m/Cuisine/Garde-manger')).id,
      );
      expect(await tree(InventorySpace.goods),
          contains('$m/Cuisine/Garde-manger (itemContainer)'));
    });

    test('sans orientation : espaces indépendants, rien propagé', () async {
      final cellar = await engine.createUnderRoot(
        name: 'Cave',
        type: NodeType.location,
        space: InventorySpace.stock,
      );
      await engine.createUnderRoot(
        name: 'Vin',
        type: NodeType.item,
        space: InventorySpace.stock,
        parentId: cellar.id,
      );
      expect(await rootChildren(InventorySpace.goods), isEmpty);
      expect(await rootChildren(InventorySpace.toBuy), isEmpty);
      expect(await engine.unconfirmedNodeIds(), isEmpty);
    });

    test('constitution seule : aucune propagation', () async {
      await engine.constituteEnvironment(home);
      expect(await tree(InventorySpace.goods), homeGoods);
    });

    test('acquisition : position correspondante par identité, besoin '
        'décompté', () async {
      await engine.constituteEnvironment(home);
      final need = await engine.createUnderRoot(
        name: 'Café',
        type: NodeType.item,
        space: InventorySpace.toBuy,
        quantity: 2,
        parentId: (await toBuyNode('$m/Cuisine/Garde-manger')).id,
      );
      final pantry = await stockNode('$m/Cuisine/Garde-manger');
      final goodsPantry = await goodsNode('$m/Cuisine/Garde-manger');
      expect(goodsPantry.awaitingConfirmation, isTrue,
          reason: 'besoin ajouté dans À acheter : branche propagée');
      await engine.renameNode(pantry.id, 'Placard');
      expect(
        await engine.correspondingPosition(need.id, InventorySpace.stock),
        pantry.id,
        reason: 'par identité, non par nom',
      );
      expect(
        await engine.correspondingPosition(need.id, InventorySpace.goods),
        goodsPantry.id,
      );
      expect((await engine.getNode(goodsPantry.id)).name, 'Placard');
      await engine.acquireNeed(
        need.id,
        quantity: 1,
        destinationSpace: InventorySpace.stock,
        destinationParentId: pantry.id,
        stockMode: StockAcquireMode.createNew,
      );
      expect([for (final n in await engine.getChildren(pantry.id)) n.name],
          ['Riz', 'Café']);
      expect((await engine.getNode(need.id)).quantity, 1);
      expect(await tree(InventorySpace.goods),
          contains('$m/Cuisine/Placard (itemContainer)'));
    });
  });

  group('structures des versions antérieures', () {
    Future<void> writeLinks(EnvironmentLinks links) => database
        .into(database.appPreferences)
        .insertOnConflictUpdate(
          AppPreferencesCompanion.insert(
            key: EnvironmentLinks.key,
            value: links.serialize(),
          ),
        );

    Future<EnvironmentLinks> readLinks() async => EnvironmentLinks.parse(
      (await (database.select(database.appPreferences)
                ..where((t) => t.key.equals(EnvironmentLinks.key)))
              .getSingle())
          .value,
    );

    /// Domestic flat structure of V4-REF-19, Lait stored in the fridge and
    /// the fridge established in Biens as a root location.
    Future<Map<String, String>> ref19Home() async {
      final nodes = {
        'fridge': await legacy('Réfrigérateur'),
        'pantry': await legacy('Garde-manger'),
        'bathroom': await legacy('Salle de bain'),
        'laundry': await legacy('Buanderie'),
        'office': await legacy('Bureau'),
      };
      nodes['milk'] = await legacy(
        'Lait',
        type: NodeType.item,
        parentId: nodes['fridge'],
      );
      nodes['goodsFridge'] = await legacy(
        'Réfrigérateur',
        space: InventorySpace.goods,
      );
      var links = EnvironmentLinks.empty;
      for (final place in ['fridge', 'pantry', 'bathroom', 'laundry']) {
        links = links.linking(InventorySpace.stock, place, nodes[place]!);
      }
      await writeLinks(
        links
            .linking(InventorySpace.stock, 'office', nodes['office']!)
            .linking(InventorySpace.goods, 'fridge', nodes['goodsFridge']!),
      );
      return nodes;
    }

    test('REF-19 plate non personnalisée : hiérarchie, identités et contenu '
        'conservés, aucun doublon dans aucun espace', () async {
      final before = await ref19Home();
      final outcome = await engine.constituteEnvironment(home);
      expect(
        await tree(InventorySpace.stock),
        unorderedEquals([...homeStock, 'Bureau (location)']),
      );
      expect(
        outcome.reorganized,
        [
          'Réfrigérateur',
          'Garde-manger',
          'Salle de bain',
          'Buanderie',
        ],
      );
      expect((await stockNode('$m/Buanderie')).id, before['laundry']);
      final fridge = await stockNode('$m/Cuisine/Réfrigérateur');
      expect(fridge.id, before['fridge']);
      expect((await engine.getNode(before['milk']!)).parentId, fridge.id);
      expect((await engine.getNode(before['office']!)).parentId,
          PermanentRoots.stockId);

      final goodsFridge = await engine.getNode(before['goodsFridge']!);
      expect(goodsFridge.type, NodeType.location,
          reason: 'Cuisine n’est plus constituée dans Biens');
      expect(await tree(InventorySpace.goods), containsAll(homeGoods));
      expect(await tree(InventorySpace.toBuy), containsAll(homeToBuy));
    });

    test('état laissé par 14214 : Bureau vierge en double remplacé par '
        'l’ancien, aucun doublon', () async {
      await ref19Home();
      final kitchen = await legacy('Cuisine');
      final bedroom = await legacy('Chambre');
      final pristineDesk = await legacy(
        'Bureau',
        type: NodeType.itemContainer,
        parentId: bedroom,
      );
      final dresser = await legacy(
        'Commode',
        type: NodeType.itemContainer,
        parentId: bedroom,
      );
      final living = await legacy('Salon');
      await writeLinks(
        (await readLinks())
            .linking(InventorySpace.stock, 'kitchen', kitchen)
            .linking(InventorySpace.stock, 'bedroom', bedroom)
            .linking(InventorySpace.stock, 'desk', pristineDesk)
            .linking(InventorySpace.stock, 'dresser', dresser)
            .linking(InventorySpace.stock, 'living', living),
      );
      await engine.constituteEnvironment(home);
      expect((await stockNode('$m/Cuisine')).id, kitchen);
      expect((await engine.getNode(bedroom)).parentId, PermanentRoots.stockId);
      expect((await engine.getNode(pristineDesk)).id, pristineDesk);
    });

    test('Bureau de l’utilisateur déjà dans la Chambre : adopté, l’ancien '
        'reste tel quel', () async {
      final before = await ref19Home();
      final bedroom = await legacy('Chambre');
      final desk = await legacy(
        'Bureau',
        type: NodeType.itemContainer,
        parentId: bedroom,
      );
      await engine.constituteEnvironment(home);
      final office = await engine.getNode(before['office']!);
      expect(office.parentId, PermanentRoots.stockId);
      expect(office.type, NodeType.location);
      expect((await engine.placeOfLinkedNodes(InventorySpace.stock))[desk],
          isNull,
          reason: 'le Bureau n’est plus un lieu de Stock');
    });

    test('Travail autonome déclaré avant son retrait : Bureau conservé tel '
        'quel, rien de ses lieux constitué', () async {
      final before = await ref19Home();
      await engine.constituteEnvironment({
        UsageContext.personal,
        UsageContext.professional,
      });
      final office = await engine.getNode(before['office']!);
      expect(office.parentId, PermanentRoots.stockId);
      expect(office.type, NodeType.location);
      final stock = await tree(InventorySpace.stock);
      expect(stock, contains('Bureau (location)'));
      expect(stock, isNot(contains('Atelier (location)')));
    });

    test('éléments personnalisés : ni déplacés ni convertis', () async {
      final renamed = await legacy('Frigo');
      final adorned = await legacy('Garde-manger', iconKey: 'kitchen');
      await writeLinks(
        EnvironmentLinks.empty
            .linking(InventorySpace.stock, 'fridge', renamed)
            .linking(InventorySpace.stock, 'pantry', adorned),
      );
      final outcome = await engine.constituteEnvironment(home);
      expect(outcome.reorganized, isEmpty);
      for (final id in [renamed, adorned]) {
        final now = await engine.getNode(id);
        expect(now.parentId, PermanentRoots.stockId);
        expect(now.type, NodeType.location);
      }
    });

    test('enregistrement initial de la confirmation : intacts non confirmés, '
        'touchés et leurs ancêtres confirmés, une seule fois', () async {
      final before = await ref19Home();
      final kitchen = await legacy('Cuisine');
      final bedroom = await legacy('Chambre');
      final dresser = await legacy(
        'Commode',
        type: NodeType.itemContainer,
        parentId: bedroom,
      );
      final living = await legacy('Salon', iconKey: 'sofa');
      await writeLinks(
        (await readLinks())
            .linking(InventorySpace.stock, 'kitchen', kitchen)
            .linking(InventorySpace.stock, 'bedroom', bedroom)
            .linking(InventorySpace.stock, 'dresser', dresser)
            .linking(InventorySpace.stock, 'living', living),
      );
      await engine.constituteEnvironment(home);
      final unconfirmed = await engine.unconfirmedNodeIds();
      expect(unconfirmed, contains(dresser));
      expect(unconfirmed, contains(before['pantry']));
      expect(unconfirmed, isNot(contains(living)), reason: 'icône choisie');
      expect(unconfirmed, contains(before['fridge']),
          reason: 'Lait adopté comme élément de base');
      expect(unconfirmed, contains(kitchen),
          reason: 'Lait adopté : la Cuisine apparaît encore constituée');

      await engine.renameNode(dresser, 'Commode');
      await engine.constituteEnvironment(home);
      expect(await engine.unconfirmedNodeIds(), contains(dresser),
          reason: 'jamais réenregistré');
    });

    test('arborescence déjà chargée : niveaux rechargés après validation',
        () async {
      await ref19Home();
      final kitchen = await legacy('Cuisine');
      final stock = InventoryTreeController(
        engine,
        space: InventorySpace.stock,
      );
      addTearDown(stock.dispose);
      await stock.refreshChildren(PermanentRoots.stockId);
      await stock.refreshChildren(kitchen);
      expect(stock.cachedChildren(kitchen), isEmpty);
      await engine.constituteEnvironment(home);
      await stock.refreshLoadedChildren();
      expect(
        [for (final n in stock.cachedChildren(kitchen)!) n.name],
        ['Réfrigérateur', 'Garde-manger', 'Congélateur'],
      );
    });

    test('réalignement une seule fois : un choix ultérieur n’est plus défait',
        () async {
      await ref19Home();
      await engine.constituteEnvironment(home);
      final fridge = await stockNode('$m/Cuisine/Réfrigérateur');
      await engine.moveNode(fridge.id, PermanentRoots.stockId);
      final again = await engine.constituteEnvironment(home);
      expect(again.changed, isFalse);
      expect((await engine.getNode(fridge.id)).parentId,
          PermanentRoots.stockId);
    });
  });

  group('V4-REF-21-C1 : structures constituées avant les branches '
      'd’orientation', () {
    Future<String?> preference(String key) async =>
        (await (database.select(database.appPreferences)
                  ..where((t) => t.key.equals(key)))
                .getSingleOrNull())
            ?.value;

    Future<void> setPreference(String key, String value) => database
        .into(database.appPreferences)
        .insertOnConflictUpdate(
          AppPreferencesCompanion.insert(key: key, value: value),
        );

    /// Home structure as V4-REF-20 / V4-REF-21 left it: rooms directly
    /// under each root, linked, unconfirmed, revision « hierarchical ».
    Future<void> ref21Home() async {
      await engine.constituteEnvironment(home);
      final links = EnvironmentLinks.parse(
        await preference(EnvironmentLinks.key),
      );
      final removed = <String>{};
      var order = 0;
      for (final space in InventorySpace.environmentSpaces) {
        final house = links.nodeFor(space, 'home')!;
        removed.add(house);
        for (final room in await engine.getChildren(house)) {
          await (database.update(database.nodes)
                ..where((n) => n.id.equals(room.id)))
              .write(NodesCompanion(
            parentId: Value(PermanentRoots.idFor(space)),
            siblingOrder: Value(order++),
          ));
        }
        await (database.delete(database.nodes)
              ..where((n) => n.id.equals(house)))
            .go();
      }
      await setPreference(
        EnvironmentLinks.key,
        EnvironmentLinks({
          for (final space in InventorySpace.environmentSpaces)
            space: {
              for (final MapEntry(:key, :value) in links.of(space).entries)
                if (key != 'home') key: value,
            },
        }).serialize(),
      );
      final unconfirmed = await engine.unconfirmedNodeIds();
      await setPreference(
        'environment.unconfirmed',
        jsonEncode((unconfirmed..removeAll(removed)).toList()),
      );
      await setPreference('environment.structure', 'hierarchical');
    }

    test('rattachées une seule fois sous Maison ou appartement : identités, '
        'contenu, correspondances et état conservés, aucun doublon',
        () async {
      await ref21Home();
      final milk = await store('Beurre', 'Cuisine/Réfrigérateur');
      final user = await engine.createUnderRoot(
        name: 'Cave',
        type: NodeType.location,
        space: InventorySpace.goods,
      );
      final ids = {
        for (final space in InventorySpace.environmentSpaces)
          space: {for (final n in await rootChildren(space)) n.name: n.id},
      };

      final outcome = await engine.reviseEnvironmentStructure(home);
      for (final space in InventorySpace.environmentSpaces) {
        expect(outcome.createdIn(space), [m], reason: space.name);
        final names = [for (final n in await rootChildren(space)) n.name];
        expect(names.first, m, reason: 'à la place de la première pièce');
        final house = await nodeAt(space, m);
        for (final MapEntry(key: name, value: id) in ids[space]!.entries) {
          if (name == 'Cave') continue;
          expect((await engine.getNode(id)).parentId, house.id,
              reason: '${space.name} $name');
        }
      }
      expect(await mine(InventorySpace.toBuy), ['Cave (location)']);
      expect(await mine(InventorySpace.goods), [
        '$m/Cuisine (location)',
        '$m/Cuisine/Réfrigérateur (itemContainer)',
        'Cave (location)',
      ]);
      expect((await engine.getNode(user.id)).parentId, PermanentRoots.goodsId);
      expect((await engine.getNode(milk.id)).parentId,
          (await stockNode('$m/Cuisine/Réfrigérateur')).id);
      expect(await confirmed(await stockNode('$m/Cuisine')), isTrue);
      expect(await confirmed(await stockNode(m)), isTrue,
          reason: 'ancêtre d’une branche utilisée');
      expect(await confirmed(await goodsNode(m)), isFalse);
      expect(await confirmed(await goodsNode('$m/Salon')), isFalse);
      expect(
        (await engine.placeOfLinkedNodes(InventorySpace.goods))[
            (await goodsNode(m)).id],
        'home',
      );
      expect(await preference('environment.structure'), 'oriented');

      final again = await engine.reviseEnvironmentStructure(home);
      expect(again.changed, isFalse);
      expect((await engine.constituteEnvironment(home)).changed, isFalse);
    });

    test('interventions de l’utilisateur conservées ; rien recréé', () async {
      await ref21Home();
      final salon = await goodsNode('Salon');
      await engine.renameNode(salon.id, 'Séjour');
      await engine.moveNode(
        (await stockNode('Salle de bain')).id,
        (await stockNode('Cuisine')).id,
      );
      await deleteBranch(await toBuyNode('Buanderie'));

      await engine.reviseEnvironmentStructure(home);
      final renamed = await engine.getNode(salon.id);
      expect(renamed.name, 'Séjour');
      expect(renamed.parentId, (await goodsNode(m)).id);
      expect(await confirmed(renamed), isTrue);
      expect(await confirmed(await goodsNode(m)), isTrue);
      expect(await tree(InventorySpace.stock),
          contains('$m/Cuisine/Salle de bain (location)'));
      expect(
        (await tree(InventorySpace.toBuy)).where((l) => l.contains('Buanderie')),
        isEmpty,
      );
    });

    test('pièces toutes supprimées dans un espace : aucun parent vide',
        () async {
      await ref21Home();
      for (final room in await rootChildren(InventorySpace.goods)) {
        await deleteBranch(room);
      }
      await engine.reviseEnvironmentStructure(home);
      expect(await rootChildren(InventorySpace.goods), isEmpty);
      expect(await tree(InventorySpace.stock), homeStock);
    });

    test('correction seule : aucune orientation jamais constituée ajoutée',
        () async {
      await ref21Home();
      final outcome = await engine.reviseEnvironmentStructure({
        ...home,
        ...business,
      });
      expect(await tree(InventorySpace.goods), homeGoods);
      expect(outcome.createdIn(InventorySpace.goods), [m]);
    });

    test('choix ultérieur de l’utilisateur jamais défait', () async {
      await ref21Home();
      await engine.reviseEnvironmentStructure(home);
      final kitchen = await stockNode('$m/Cuisine');
      await engine.moveNode(kitchen.id, PermanentRoots.stockId);
      await engine.reviseEnvironmentStructure(home);
      expect((await engine.constituteEnvironment(home)).changed, isFalse);
      expect((await engine.getNode(kitchen.id)).parentId,
          PermanentRoots.stockId);
    });

    test('inventaire vierge ou sans structure : sans effet', () async {
      expect((await engine.reviseEnvironmentStructure(home)).changed, isFalse);
      for (final space in InventorySpace.environmentSpaces) {
        expect(await rootChildren(space), isEmpty);
      }
    });
  });

  test('liens malformés ou inconnus : ignorés', () {
    expect(EnvironmentLinks.parse('{oops').of(InventorySpace.stock), isEmpty);
    final links = EnvironmentLinks.parse(
      '{"stock":{"fridge":"a","x":3},"mars":{"y":"z"}}',
    );
    expect(links.of(InventorySpace.stock), {'fridge': 'a'});
  });

  test('sauvegarde et restauration : structures, liens et confirmations '
      'conservés, rien recréé', () async {
    final temp = Directory.systemTemp.createTempSync('inventory_env_links_');
    final target = InventoryDatabase(NativeDatabase.memory());
    addTearDown(() async {
      await target.close();
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });
    await engine.constituteEnvironment(home);
      await store('Beurre', '$m/Cuisine/Réfrigérateur');
    final fridge = await stockNode('$m/Cuisine/Réfrigérateur');
    await engine.renameNode(fridge.id, 'Frigo');
    await deleteBranch(await stockNode('$m/Buanderie'));
    await deleteBranch(await goodsNode('$m/Garage'));
    final trees = {
      for (final space in InventorySpace.environmentSpaces) space: await tree(space),
    };
    final unconfirmed = await engine.unconfirmedNodeIds();

    final bytes = await BackupExporter(
      database,
      temporaryDirectory: () async => temp,
    ).buildFileBytes();
    await InventoryEngine(target).goodsRoot();
    final restorer = BackupRestorer(
      target,
      temporaryDirectory: () async =>
          Directory(p.join(temp.path, 'restore'))..createSync(),
    );
    final prepared = await restorer.prepare(bytes);
    await restorer.apply(prepared.snapshot);
    await restorer.acknowledgeJournal();

    final restored = InventoryEngine(target);
    engine = restored;
    for (final space in InventorySpace.environmentSpaces) {
      expect(await tree(space), trees[space], reason: space.name);
    }
    expect(await restored.unconfirmedNodeIds(), unconfirmed);
    expect(
      (await restored.placeOfLinkedNodes(InventorySpace.stock))[fridge.id],
      'fridge',
    );
    final again = await restored.constituteEnvironment(home);
    expect(again.changed, isFalse,
        reason: 'ni l’élément renommé ni les supprimés ne reviennent');
    expect(await restored.unconfirmedNodeIds(), unconfirmed);
  });

  test('inventaire déjà constitué : la révision n’ajoute pas le nouveau '
      'référentiel ni ne recrée un lieu supprimé', () async {
    final kitchen = await engine.createUnderRoot(
      name: 'Cuisine',
      type: NodeType.location,
      space: InventorySpace.stock,
      parentId: (await engine.createUnderRoot(
        name: m,
        type: NodeType.location,
        space: InventorySpace.stock,
      )).id,
    );
    await database.into(database.appPreferences).insertOnConflictUpdate(
      AppPreferencesCompanion.insert(
        key: EnvironmentLinks.key,
        value: EnvironmentLinks.empty
            .linking(InventorySpace.stock, 'kitchen', kitchen.id)
            .serialize(),
      ),
    );
    await database.into(database.appPreferences).insertOnConflictUpdate(
      AppPreferencesCompanion.insert(
        key: 'environment.structure',
        value: 'oriented',
      ),
    );
    final before = [
      for (final space in InventorySpace.environmentSpaces)
        await tree(space),
    ];
    final outcome = await engine.reviseEnvironmentStructure(home);
    expect(outcome.changed, isFalse);
    expect(
      [
        for (final space in InventorySpace.environmentSpaces)
          await tree(space),
      ],
      before,
    );
    expect(await tree(InventorySpace.stock), isNot(contains(
      '$m/Cuisine/Réfrigérateur (itemContainer)',
    )));
    expect(await tree(InventorySpace.goods), isEmpty);
  });
}
