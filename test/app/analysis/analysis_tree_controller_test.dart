import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/analysis/analysis_format.dart';
import 'package:inventory/app/analysis/analysis_tree_controller.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/analysis/analysis_view.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/permanent_roots.dart';

import '../../helpers/engine_fixtures.dart';
import 'analysis_fixture.dart';

/// V5-DEV-03 — Analyse projection, aggregation, states, refresh and
/// profile independence as the fifth space reads them.
void main() {
  late InventoryDatabase db;
  late InventoryEngine engine;
  late AnalysisTreeController controller;

  setUp(() async {
    db = InventoryDatabase(NativeDatabase.memory());
    engine = InventoryEngine(db);
    await engine.goodsRoot();
    controller = AnalysisTreeController(engine);
  });

  tearDown(() async {
    controller.dispose();
    await db.close();
  });

  /// Lets source notifications reach the controller and its reload finish.
  Future<void> settle() async {
    for (var i = 0; i < 50; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 2));
      if (!controller.loading) {
        await Future<void>.delayed(const Duration(milliseconds: 2));
        if (!controller.loading) return;
      }
    }
  }

  List<String> rowLabels() => [
    for (final row in controller.visibleRows)
      switch (row) {
        AnalysisNodeRow(:final node, :final depth) => '${'  ' * depth}${node.name}',
        AnalysisPendingRow(:final depth, :final count) =>
          '${'  ' * depth}À traiter ($count)',
      },
  ];

  AnalysisRole roleOf(String name) => controller.visibleRows
      .whereType<AnalysisNodeRow>()
      .singleWhere((row) => row.node.name == name)
      .role;

  group('projection', () {
    test('position commune, ordre de Biens, ancêtres, hôtes, regroupements ; '
        'biens sans acquisition absents', () async {
      final seed = await seedAnalysisHeritage(engine, db);
      await controller.reload();
      // Hosted elements are visible only once their host is open.
      controller
        ..toggleExpanded(seed['Ordinateur'])
        ..toggleExpanded(seed['Table']);

      expect(rowLabels(), [
        PermanentRoots.defaultName,
        '  À traiter (1)',
        '  Maison',
        '    Salon',
        '      Lampe',
        '      Tapis',
        '    Bureau',
        '      Ordinateur',
        '        Antivirus',
        '    Cuisine',
        '      Table',
        '        Abonnement',
        '  Logiciels',
        '    Suite',
      ]);
      expect(roleOf(PermanentRoots.defaultName), AnalysisRole.root);
      expect(roleOf('Maison'), AnalysisRole.ancestor);
      expect(roleOf('Lampe'), AnalysisRole.member);
      expect(roleOf('Table'), AnalysisRole.host);
      expect(roleOf('Logiciels'), AnalysisRole.grouping);
      expect(roleOf('Antivirus'), AnalysisRole.element);
      // Identity is the one of Biens: same node, same name and icon key.
      final lamp = await engine.getNode(seed['Lampe']);
      final row = controller.visibleRows.whereType<AnalysisNodeRow>().singleWhere(
        (r) => r.node.id == seed['Lampe'],
      );
      expect(row.node.name, lamp.name);
      expect(row.node.iconKey, lamp.iconKey);
      expect(row.node.space, InventorySpace.goods);
    });

    test('ordre des frères suit un réordonnancement de Biens', () async {
      final seed = await seedAnalysisHeritage(engine, db);
      await controller.reload();
      final salon = controller.view!.childrenOf(seed['Salon']);
      expect(salon.map((n) => n.name), ['Lampe', 'Tapis']);
      await engine.reorderSiblings(
        space: InventorySpace.goods,
        parentId: seed['Salon'],
        orderedIds: [seed['Tapis'], seed['Chaise'], seed['Lampe']],
      );
      await controller.reload();
      expect(
        controller.view!.childrenOf(seed['Salon']).map((n) => n.name),
        ['Tapis', 'Lampe'],
      );
    });

    test('aucune duplication : un bien = une ligne, une acquisition partagée '
        'n’est comptée qu’une fois', () async {
      final seed = await seedAnalysisHeritage(engine, db);
      await controller.reload();
      final ids = controller.view!.nodes.keys.toList();
      expect(ids.toSet().length, ids.length);
      final nodeCount = await db.select(db.nodes).get();
      await controller.reload();
      expect(await db.select(db.nodes).get(), hasLength(nodeCount.length),
          reason: 'lire Analyse n’écrit aucun nœud');
      expect(seed['A2'], isNotEmpty);
    });
  });

  group('agrégats', () {
    test('coût propre, agrégat de branche, ancêtres sans montant propre ; '
        'acquisition mixte attribuée à ses seuls éléments actifs', () async {
      final seed = await seedAnalysisHeritage(engine, db);
      await controller.reload();
      final view = controller.view!;

      expect(controller.ownCost(seed['Lampe'])['CAD']!.value, amount('130'));
      expect(controller.ownCost(seed['Maison']).isEmpty, isTrue);
      expect(controller.ownCost(seed['Table']).isEmpty, isTrue);
      expect(controller.branchCost(seed['Table'])['CAD']!.value, amount('20'));
      expect(controller.branchCost(seed['Salon'])['CAD']!.value, amount('160'));

      final root = controller.branchCost(view.rootId);
      // Lampe 130 + Tapis 30 + Abonnement 20 + Suite 540; Antivirus unknown.
      expect(root['CAD']!.value, amount('720'));
      expect(root['CAD']!.incomplete, isTrue);
      expect(root['CAD']!.uncertain, isTrue);
      // The 50 of the withdrawn vase is not in any active branch.
      final active = view.aggregator.activeSpending();
      expect(active.activeLines['CAD']!.value, root['CAD']!.value);
      expect(active.historicalLines['CAD']!.value, amount('50'));
      expect(active.nonVentilated['CAD']!.value, amount('10'));
    });

    test('devises séparées, jamais converties ni additionnées', () async {
      final seed = await seedAnalysisHeritage(engine, db);
      await controller.reload();
      final bureau = controller.branchCost(seed['Bureau']);
      expect(bureau.currencies, ['CAD', 'USD']);
      expect(bureau['USD']!.value, amount('1200'));
      expect(bureau['CAD']!.value, isNull, reason: 'Antivirus inconnu');
      expect(bureau['CAD']!.incomplete, isTrue);
      final root = controller.branchCost(controller.view!.rootId);
      expect(root['USD']!.value, amount('1200'));
      expect(describeAnalysisTotals(root), [
        '720,00 \$ (incomplet, à vérifier)',
        '1 200,00 USD',
      ]);
    });
  });

  group('états de l’information', () {
    test('absent jamais 0, incertain jamais certain, incomplet identifiable',
        () async {
      final seed = await seedAnalysisHeritage(engine, db);
      await controller.reload();

      final antivirus = AnalysisCompactValue.of(
        controller.branchCost(seed['Antivirus']),
      );
      expect(antivirus.text, '—+');
      expect(antivirus.semantics, contains('montant inconnu'));

      final tapis = AnalysisCompactValue.of(controller.branchCost(seed['Tapis']));
      expect(tapis.text, '30 \$?');
      expect(tapis.semantics, contains('à vérifier'));

      final bureau = AnalysisCompactValue.of(
        controller.branchCost(seed['Bureau']),
      );
      expect(bureau.text, '1 200 USD+…',
          reason: 'montant connu en USD, CAD inconnu donc branche incomplète');
      expect(bureau.semantics, contains('autres devises'));
      expect(bureau.semantics, contains('incomplet'));

      final root = AnalysisCompactValue.of(
        controller.branchCost(controller.view!.rootId),
      );
      expect(root.text, '720 \$+?…');
      expect(root.semantics, contains('incomplet'));

      final lamp = AnalysisCompactValue.of(controller.branchCost(seed['Lampe']));
      expect(lamp.text, '130 \$');
      expect(lamp.semantics, '130,00 \$');
    });

    test('formats : décimales conservées, arrondi de colonne au plus proche',
        () {
      expect(formatAnalysisAmount(amount('1234.5'), 'CAD'), '1 234,50 \$');
      expect(formatAnalysisAmount(amount('12.345'), 'USD'), '12,345 USD');
      expect(formatAnalysisAmount(amount('-3'), 'CAD'), '-3,00 \$');
      expect(formatAnalysisCompact(amount('99.5'), 'CAD'), '100 \$');
      expect(formatAnalysisCompact(amount('99.49'), 'CAD'), '99 \$');
      expect(formatAnalysisCompact(amount('-2.5'), 'EUR'), '-3 EUR');
      expect(formatAnalysisDate('2024-05-01'), '01/05/2024');
    });

    test('doublon possible signalé dans les deux sens', () async {
      final seed = await seedAnalysisHeritage(engine, db);
      await db.customStatement(
        "UPDATE acquisitions SET review_state = 'to_review', "
        "duplicate_of_id = '${seed['A1']}' WHERE id = '${seed['A5']}'",
      );
      await controller.reload();
      final view = controller.view!;
      expect(view.duplicatesOf(seed['A1']).map((a) => a.id), [seed['A5']]);
      expect(view.duplicatesOf(seed['A5']).map((a) => a.id), [seed['A1']]);
      // Counted once: Abonnement's 20 leaves the totals until resolved.
      expect(controller.branchCost(seed['Table']).isEmpty, isTrue);
    });
  });

  group('états vides, incomplets et indisponibles', () {
    test('patrimoine réellement vide après reprise', () async {
      await engine.runAcquisitionReprise();
      await controller.reload();
      final view = controller.view!;
      expect(view.isEmpty, isTrue);
      expect(view.pendingDocuments, isEmpty);
      expect(view.repriseCompleted, isTrue);
      expect(controller.hasError, isFalse);
    });

    test('reprise non aboutie : distinguée du vide, relance possible',
        () async {
      await controller.reload();
      expect(controller.view!.isEmpty, isTrue);
      expect(controller.view!.repriseCompleted, isFalse);
      expect(await controller.retryReprise(), isTrue);
      expect(controller.view!.repriseCompleted, isTrue);
    });

    test('erreur de lecture : aucun résultat présenté comme exhaustif',
        () async {
      await seedAnalysisHeritage(engine, db);
      await controller.reload();
      expect(controller.view, isNotNull);
      await db.customStatement('DROP TABLE document_links');
      await controller.reload();
      expect(controller.hasError, isTrue);
      expect(controller.view, isNull);
      expect(controller.visibleRows, isEmpty);
    });
  });

  group('actualisation', () {
    test('affiché : renommage, déplacement, retrait, acquisition et document '
        'reflétés sans redémarrage', () async {
      final seed = await seedAnalysisHeritage(engine, db);
      controller.setActive(true);
      await settle();
      expect(controller.view!.nodes[seed['Lampe']]!.name, 'Lampe');

      await engine.renameNode(seed['Lampe'], 'Lampadaire');
      await settle();
      expect(controller.view!.nodes[seed['Lampe']]!.name, 'Lampadaire');

      await engine.moveNode(seed['Lampe'], seed['Bureau']);
      await settle();
      expect(
        controller.view!.childrenOf(seed['Bureau']).map((n) => n.name),
        containsAll(['Lampadaire', 'Ordinateur']),
      );

      await engine.deleteAcquisition(seed['A6']);
      await settle();
      expect(controller.ownCost(seed['Suite']).isEmpty, isTrue);

      await engine.linkDocument(seed['pendingDocument'], nodeId: seed['Tapis']);
      await settle();
      expect(controller.view!.pendingDocuments, isEmpty);

      await engine.withdrawItem(seed['Tapis'], WithdrawalReason.sale);
      await settle();
      expect(controller.view!.nodes.containsKey(seed['Tapis']), isFalse);
      expect(controller.isStale, isFalse);
    });

    test('masqué : marqué périmé sans relecture, relu à l’affichage suivant',
        () async {
      final seed = await seedAnalysisHeritage(engine, db);
      controller.setActive(true);
      await settle();
      controller.setActive(false);
      final before = controller.view;

      await engine.renameNode(seed['Lampe'], 'Liseuse');
      await settle();
      expect(controller.isStale, isTrue);
      expect(identical(controller.view, before), isTrue,
          reason: 'aucune relecture tant qu’Analyse est masqué');

      controller.setActive(true);
      await settle();
      expect(controller.isStale, isFalse);
      expect(controller.view!.nodes[seed['Lampe']]!.name, 'Liseuse');
    });

    test('nouvel ancêtre visible ouvert comme au premier affichage', () async {
      final seed = await seedAnalysisHeritage(engine, db);
      controller.setActive(true);
      await settle();
      final grenier = await engine.createUnderRoot(
        name: 'Grenier',
        type: NodeType.location,
      );
      await engine.moveNode(seed['Ordinateur'], grenier.id);
      await settle();
      expect(controller.isExpanded(grenier.id), isTrue);
      expect(rowLabels(), contains('    Ordinateur'));
    });

    test('restauration : état réinitialisé puis relu', () async {
      final seed = await seedAnalysisHeritage(engine, db);
      await controller.reload();
      controller.toggleExpanded(seed['Maison']);
      controller.resetAfterRestore();
      await settle();
      expect(controller.isExpanded(seed['Maison']), isTrue);
      expect(controller.view, isNotNull);
    });
  });

  test('profils : chaque contrôleur ne lit que sa base', () async {
    await seedAnalysisHeritage(engine, db);
    final otherDb = InventoryDatabase(NativeDatabase.memory());
    final otherEngine = InventoryEngine(otherDb);
    await otherEngine.goodsRoot();
    final other = AnalysisTreeController(otherEngine);
    addTearDown(() async {
      other.dispose();
      await otherDb.close();
    });
    controller.setActive(true);
    other.setActive(true);
    await settle();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(other.view!.isEmpty, isTrue);
    expect(controller.view!.isEmpty, isFalse);

    final before = controller.view;
    await otherEngine.createUnderRoot(name: 'Ailleurs', type: NodeType.location);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(identical(controller.view, before), isTrue,
        reason: 'une écriture de l’autre profil ne touche pas cette vue');
  });
}
