import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/actions/actions_tree_controller.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/system_locations.dart';
import '../../helpers/engine_fixtures.dart';

void main() {
  late Directory directory;
  late InventoryDatabase database;
  late InventoryEngine engine;
  late ActionsTreeController controller;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('inventory_actions_c5_');
    final path = '${directory.path}${Platform.pathSeparator}inventory.sqlite';
    database = InventoryDatabase(NativeDatabase(File(path)));
    engine = InventoryEngine(
      database,
      clock: () => DateTime.utc(2026, 3, 5, 12),
    );
    controller = ActionsTreeController(engine);
    await engine.goodsRoot();
  });

  tearDown(() async {
    controller.dispose();
    await database.close();
    await directory.delete(recursive: true);
  });

  test('ACT-04 projection : actions sous le parent, bien non intermédiaire',
      () async {
    final home = await engine.createUnderRoot(
      name: 'Appartement',
      type: NodeType.location,
    );
    final room = await engine.createUnderRoot(
      name: 'Chambre de Joh',
      type: NodeType.location,
      parentId: home.id,
    );
    final support = await engine.createUnderRoot(
      name: 'Support',
      type: NodeType.itemContainer,
      parentId: room.id,
    );
    final guitar = await engine.createUnderRoot(
      name: 'Guitare',
      type: NodeType.item,
      parentId: support.id,
    );
    await engine.createUnderRoot(
      name: 'Manteau',
      type: NodeType.item,
      parentId: room.id,
    );

    await controller.reload();
    var names = controller.visibleRows
        .whereType<ActionsBranchRow>()
        .map((row) => row.node.name)
        .toSet();

    expect(names.contains('Chambre de Joh'), isTrue);
    expect(names.contains('Appartement'), isTrue);
    expect(names.contains('Guitare'), isFalse);
    expect(names.contains('Support'), isFalse);
    expect(names.contains('Manteau'), isFalse);

    final roulette = await controller.loadHierarchicalTargets(room);
    expect(
      roulette.map((o) => o.node.name).toSet(),
      {'Guitare', 'Support', 'Manteau'},
    );

    await controller.createActionForGoods(guitar);

    names = controller.visibleRows
        .whereType<ActionsBranchRow>()
        .map((row) => row.node.name)
        .toSet();
    expect(names.contains('Guitare'), isFalse);
    expect(names.contains('Support'), isTrue); // host
    expect(names.contains('Manteau'), isFalse);

    final leaves = controller.visibleRows.whereType<ActionsLeafRow>().toList();
    expect(leaves, hasLength(1));
    expect(leaves.single.action.title, 'Guitare');
    expect(leaves.single.action.targetNodeId, guitar.id);
    expect(leaves.single.target.id, guitar.id);

    await controller.deleteAction(leaves.single.action.id);
    names = controller.visibleRows
        .whereType<ActionsBranchRow>()
        .map((row) => row.node.name)
        .toSet();
    expect(names.contains('Chambre de Joh'), isTrue);
    expect(names.contains('Guitare'), isFalse);
    expect(names.contains('Support'), isFalse);
    expect(controller.visibleRows.whereType<ActionsLeafRow>(), isEmpty);
  });

  test('ACT-04 / V4-11: déploiement progressif sous le host', () async {
    final home = await engine.createUnderRoot(
      name: 'Appartement',
      type: NodeType.location,
    );
    final room = await engine.createUnderRoot(
      name: 'Chambre',
      type: NodeType.location,
      parentId: home.id,
    );
    final support = await engine.createUnderRoot(
      name: 'Support',
      type: NodeType.itemContainer,
      parentId: room.id,
    );
    final guitar = await engine.createUnderRoot(
      name: 'Guitare',
      type: NodeType.item,
      parentId: support.id,
    );
    await engine.createAction(targetNodeId: guitar.id, title: 'Accorder');
    await engine.createAction(targetNodeId: room.id, title: 'Ranger');

    await controller.reload();
    expect(
      controller.visibleRows.whereType<ActionsLeafRow>(),
      isEmpty,
      reason: 'intentions repliées à l’affichage initial',
    );
    expect(controller.isExpanded(support.id), isFalse);
    expect(
      controller.visibleRows
          .whereType<ActionsBranchRow>()
          .any((row) => row.node.id == support.id),
      isTrue,
      reason: 'host Support projeté sous emplacement ouvert',
    );
    expect(
      controller.visibleRows
          .whereType<ActionsBranchRow>()
          .any((row) => row.node.id == guitar.id),
      isFalse,
    );

    await controller.toggleExpanded(support.id);
    expect(
      controller.visibleRows
          .whereType<ActionsLeafRow>()
          .map((row) => row.action.title),
      ['Accorder'],
    );

    // Action on location Chambre is hosted under Appartement (already expanded).
    expect(controller.isExpanded(home.id), isTrue);
    if (!controller.actionsRevealed(home.id)) {
      await controller.toggleExpanded(home.id); // first tap reveals hosted
    }
    expect(
      controller.visibleRows
          .whereType<ActionsLeafRow>()
          .map((row) => row.action.title)
          .toSet(),
      containsAll({'Accorder', 'Ranger'}),
    );

    await controller.reload();
    expect(controller.isExpanded(support.id), isTrue);
    expect(controller.actionsRevealed(support.id), isTrue);
  });

  test('ACT-04: plusieurs actions / biens ; contenant avec descendants',
      () async {
    final room = await engine.createUnderRoot(
      name: 'Chambre',
      type: NodeType.location,
    );
    final outer = await engine.createUnderRoot(
      name: 'Coffre',
      type: NodeType.itemContainer,
      parentId: room.id,
    );
    final inner = await engine.createUnderRoot(
      name: 'Boîte',
      type: NodeType.itemContainer,
      parentId: outer.id,
    );
    final jewel = await engine.createUnderRoot(
      name: 'Bijou',
      type: NodeType.item,
      parentId: inner.id,
    );

    await controller.reload();

    await controller.createActionForGoods(outer);
    await controller.createActionForGoods(jewel);
    await engine.createAction(targetNodeId: jewel.id, title: 'Polir');
    await controller.reloadActionsOnly();
    await controller.ensureExpanded(room.id);
    await controller.ensureExpanded(outer.id);
    await controller.ensureExpanded(inner.id);

    final leaves = controller.visibleRows.whereType<ActionsLeafRow>().toList();
    expect(
      leaves.map((l) => l.action.targetNodeId).toSet(),
      {outer.id, jewel.id},
    );
    expect(
      leaves.where((l) => l.target.id == jewel.id),
      hasLength(2),
    );

    final branchNames = controller.visibleRows
        .whereType<ActionsBranchRow>()
        .map((r) => r.node.name)
        .toSet();
    expect(branchNames.contains('Boîte'), isTrue); // host of jewel
    expect(branchNames.contains('Bijou'), isFalse);
    expect(branchNames.contains('Coffre'), isTrue); // ancestor + own host under room
  });

  test('ACT-04: rename / move du bien suivis ; À classer host', () async {
    final room = await engine.createUnderRoot(
      name: 'Salon',
      type: NodeType.location,
    );
    final lamp = await engine.createUnderRoot(
      name: 'Lampe',
      type: NodeType.item,
      parentId: room.id,
    );
    await controller.reload();
    await controller.createActionForGoods(lamp);
    expect(
      controller.visibleRows.whereType<ActionsLeafRow>(),
      isNotEmpty,
    );
    await engine.renameNode(lamp.id, 'Lampe de salon');
    await controller.reloadActionsOnly();
    await controller.ensureExpanded(room.id);
    expect(
      controller.visibleRows.whereType<ActionsLeafRow>().single.target.name,
      'Lampe de salon',
    );

    final unfiled = await engine.ensureUnfiledGoodsLocation();
    await engine.moveNode(lamp.id, unfiled.id);
    await controller.reload();
    await controller.ensureExpanded(unfiled.id);

    final branches = controller.visibleRows.whereType<ActionsBranchRow>();
    expect(
      branches.any((r) => r.node.id == SystemLocations.unfiledGoodsId),
      isTrue,
    );
    final leavesUnderUnfiled = controller.visibleRows
        .whereType<ActionsLeafRow>()
        .where((l) => l.action.targetNodeId == lamp.id);
    expect(leavesUnderUnfiled, hasLength(1));

    await engine.moveNode(lamp.id, room.id);
    await controller.reload();
    expect(
      controller.visibleRows
          .whereType<ActionsBranchRow>()
          .any((r) => r.node.id == SystemLocations.unfiledGoodsId),
      isFalse,
      reason: 'À classer vide masqué',
    );
  });

  test(
      'D09-35 : reload actualise en place les niveaux chargés '
      '(noms, nouveaux biens) sans replier ni raccourcir l’arbre', () async {
    final home = await engine.createUnderRoot(
      name: 'Maison',
      type: NodeType.location,
    );
    final room = await engine.createUnderRoot(
      name: 'Salon',
      type: NodeType.location,
      parentId: home.id,
    );
    final bike = await engine.createUnderRoot(
      name: 'Vélo',
      type: NodeType.item,
      parentId: room.id,
    );
    await engine.createAction(targetNodeId: bike.id, title: 'Gonfler');
    await controller.reload();
    await controller.ensureExpanded(room.id);
    final rowsBefore = controller.visibleRows.length;
    expect(controller.isExpanded(room.id), isTrue);

    await engine.renameNode(home.id, 'Logis');
    final lamp = await engine.createUnderRoot(
      name: 'Lampe',
      type: NodeType.item,
      parentId: room.id,
    );
    await engine.createAction(targetNodeId: lamp.id, title: 'Changer ampoule');

    var minRows = rowsBefore;
    var done = false;
    final pending = controller.reload().whenComplete(() => done = true);
    // Sample between the reload's own microtasks, then between timers.
    var spins = 0;
    while (!done) {
      final length = controller.visibleRows.length;
      if (length < minRows) minRows = length;
      if (spins++ < 20000) {
        await Future<void>.value();
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 1));
      }
    }
    await pending;

    expect(minRows, rowsBefore, reason: 'aucun arbre raccourci transitoire');
    expect(controller.isExpanded(room.id), isTrue);
    expect(controller.actionsRevealed(room.id), isTrue);
    final branchNames = controller.visibleRows
        .whereType<ActionsBranchRow>()
        .map((r) => r.node.name)
        .toSet();
    expect(branchNames, contains('Logis'));
    expect(branchNames, isNot(contains('Maison')));
    expect(
      controller.visibleRows
          .whereType<ActionsLeafRow>()
          .map((l) => l.action.title)
          .toSet(),
      containsAll(<String>['Gonfler', 'Changer ampoule']),
    );
  });

  test('D09-16 : repli refusé seulement s’il masquerait les feuilles', () async {
    final home = await engine.createUnderRoot(
      name: 'Maison',
      type: NodeType.location,
    );
    final room = await engine.createUnderRoot(
      name: 'Salon',
      type: NodeType.location,
      parentId: home.id,
    );
    final bike = await engine.createUnderRoot(
      name: 'Vélo',
      type: NodeType.item,
      parentId: room.id,
    );
    final other = await engine.createUnderRoot(
      name: 'Cave',
      type: NodeType.location,
    );
    await engine.createAction(targetNodeId: bike.id, title: 'Gonfler');
    await controller.reload();
    await controller.ensureExpanded(room.id);

    expect(controller.hostsLeavesOf(room.id, bike.id), isTrue);
    expect(controller.hostsLeavesOf(home.id, bike.id), isTrue);
    expect(controller.hostsLeavesOf(other.id, bike.id), isFalse);
    expect(controller.toggleCollapses(room.id), isTrue);
    expect(controller.toggleCollapses(other.id), isTrue);
  });
}
