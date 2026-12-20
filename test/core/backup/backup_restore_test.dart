import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/core/backup/backup_codec.dart';
import 'package:inventory/core/backup/backup_contract.dart';
import 'package:inventory/core/backup/backup_exporter.dart';
import 'package:inventory/core/backup/backup_payload.dart';
import 'package:inventory/core/backup/backup_restorer.dart';
import 'package:inventory/core/backup/restoration_recovery.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/permanent_roots.dart';
import '../../helpers/engine_fixtures.dart';

void main() {
  final fixedNow = DateTime.utc(2026, 11, 14, 16, 0, 0);
  var idSeq = 1;

  Future<
    ({
      InventoryDatabase database,
      InventoryEngine engine,
      BackupExporter exporter,
    })
  >
  open() async {
    final database = InventoryDatabase(NativeDatabase.memory());
    final engine = InventoryEngine(
      database,
      clock: () => fixedNow,
      generateId: () =>
          '00000000-0000-4000-8000-${(100000000000 + idSeq++).toString()}',
    );
    final exporter = BackupExporter(database, clock: () => fixedNow);
    return (database: database, engine: engine, exporter: exporter);
  }

  Future<String> fingerprint(InventoryDatabase database) async {
    final inventories = await database.select(database.inventories).get();
    final nodes = await database.select(database.nodes).get();
    return jsonEncode({
      'inventories': [
        for (final row in inventories) [row.id, row.updatedAt],
      ],
      'nodes': [
        for (final row in nodes)
          [row.id, row.name, row.parentId, row.status, row.updatedAt],
      ],
    });
  }

  test('restaure un inventaire validé et conserve les relations', () async {
    final source = await open();
    final target = await open();
    try {
      final maison = await source.engine.createNode(name: 'Maison',
        type: NodeType.location,
        parentId: (await source.engine.goodsRoot()).id,);
      final bureau = await source.engine.createNode(
        name: 'Bureau',
        type: NodeType.location,
        parentId: maison.id,
      );
      await source.engine.createNode(
        name: 'Lampe',
        type: NodeType.item,
        parentId: bureau.id,
        quantity: 2,
        valuation: const FinancialValuation(1250),
      );
      final photo = await source.engine.createNode(
        name: 'Photo',
        type: NodeType.item,
        parentId: bureau.id,
        valuation: const SentimentalValuation(5),
      );
      await source.engine.withdrawItem(photo.id, WithdrawalReason.donation);
      final bytes = await source.exporter.buildFileBytes();

      await target.engine.createNode(name: 'Temporaire',
        type: NodeType.location,
        parentId: (await target.engine.goodsRoot()).id,);

      final restorer = BackupRestorer(target.database, clock: () => fixedNow);
      final prepared = await restorer.prepare(bytes);
      expect(prepared.summary.nodeCount, 5); // + Inventaire permanent
      expect(prepared.summary.withdrawnCount, 1);
      await restorer.apply(prepared.snapshot);
      await restorer.acknowledgeJournal();

      final roots = await target.engine.getRootLocations();
      expect(roots.map((node) => node.name), [PermanentRoots.defaultName]);
      final top = await target.engine.getChildren(roots.single.id);
      expect(top.map((node) => node.name), ['Maison']);
      final children = await target.engine.getChildren(top.single.id);
      expect(children.map((node) => node.name), ['Bureau']);
      final items = await target.engine.getChildren(children.single.id);
      expect(items.map((node) => node.name), ['Lampe']);
      expect(items.single.quantity, 2);
      expect(items.single.financialTotalCents, 2500);
      final history = await target.engine.getWithdrawnItems();
      expect(history.single.name, 'Photo');
      expect(history.single.withdrawalReason, WithdrawalReason.donation);
      expect(await BackupRestorer.currentJournal(target.database), isNull);
    } finally {
      await source.database.close();
      await target.database.close();
    }
  });

  test('rejette un fichier altéré sans modifier la base active', () async {
    final fixture = await open();
    try {
      await fixture.engine.createNode(name: 'Actuel', type: NodeType.location,
        parentId: (await fixture.engine.goodsRoot()).id,);
      final before = await fingerprint(fixture.database);
      final bytes = Uint8List.fromList(
        utf8.encode('INVENTORY-BACKUP\n{"format_id":"inventory-backup"}\n{}'),
      );
      final restorer = BackupRestorer(fixture.database);
      expect(
        () => restorer.prepare(bytes),
        throwsA(isA<BackupException>()),
      );
      expect(await fingerprint(fixture.database), before);
      expect(await BackupRestorer.currentJournal(fixture.database), isNull);
    } finally {
      await fixture.database.close();
    }
  });

  test('une interruption après pending conserve l’ancien inventaire', () async {
    final source = await open();
    final target = await open();
    try {
      await source.engine.createNode(name: 'Archive', type: NodeType.location,
        parentId: (await source.engine.goodsRoot()).id,);
      final bytes = await source.exporter.buildFileBytes();
      await target.engine.createNode(name: 'Courant', type: NodeType.location,
        parentId: (await target.engine.goodsRoot()).id,);
      final before = await fingerprint(target.database);

      final restorer = BackupRestorer(
        target.database,
        clock: () => fixedNow,
        debugAfterPending: () async {
          throw Exception('interrupted after pending');
        },
      );
      final prepared = await restorer.prepare(bytes);
      await expectLater(
        () => restorer.apply(prepared.snapshot),
        throwsA(isA<BackupException>()),
      );
      expect(await fingerprint(target.database), before);
      final journal = await BackupRestorer.currentJournal(target.database);
      expect(journal?.status, RestorationJournalStatus.pending.storageValue);

      final recovery = await RestorationRecovery(target.database).inspect();
      expect(recovery?.messageKind, RestorationRecoveryMessage.notApplied);
      await RestorationRecovery(target.database).acknowledge(recovery!);
      expect(await BackupRestorer.currentJournal(target.database), isNull);
      expect(await fingerprint(target.database), before);
    } finally {
      await source.database.close();
      await target.database.close();
    }
  });

  test('un échec avant committed annule le remplacement', () async {
    final source = await open();
    final target = await open();
    try {
      await source.engine.createNode(name: 'Archive', type: NodeType.location,
        parentId: (await source.engine.goodsRoot()).id,);
      final bytes = await source.exporter.buildFileBytes();
      await target.engine.createNode(name: 'Courant', type: NodeType.location,
        parentId: (await target.engine.goodsRoot()).id,);
      final before = await fingerprint(target.database);

      final restorer = BackupRestorer(
        target.database,
        clock: () => fixedNow,
        debugBeforeCommit: () async {
          throw Exception('interrupted before committed');
        },
      );
      final prepared = await restorer.prepare(bytes);
      await expectLater(
        () => restorer.apply(prepared.snapshot),
        throwsA(isA<BackupException>()),
      );
      expect(await fingerprint(target.database), before);
      expect(
        (await BackupRestorer.currentJournal(target.database))?.status,
        RestorationJournalStatus.pending.storageValue,
      );
    } finally {
      await source.database.close();
      await target.database.close();
    }
  });

  test('refuse une sauvegarde avec cycle hiérarchique', () async {
    final fixture = await open();
    try {
      final root = await fixture.engine.createNode(name: 'A',
        type: NodeType.location,
        parentId: (await fixture.engine.goodsRoot()).id,);
      final child = await fixture.engine.createNode(
        name: 'B',
        type: NodeType.location,
        parentId: root.id,
      );
      final bytes = await fixture.exporter.buildFileBytes();
      final file = BackupCodec.decodeAndVerify(bytes);
      final snapshot = BackupPayload.parseVerifiedFile(file);
      final mutated = BackupSnapshot(
        inventory: snapshot.inventory,
        nodes: [
          for (final node in snapshot.nodes)
            if (node['id'] == root.id)
              {...node, 'parent_id': child.id}
            else
              node,
        ],
        categories: snapshot.categories,
        nodeCategories: snapshot.nodeCategories,
      );
      final corrupt = BackupCodec.encodeFile(
        mutated,
        createdAtUtc: fixedNow,
      );
      expect(
        () => BackupPayload.decodeBytes(corrupt),
        throwsA(
          isA<BackupException>().having(
            (error) => error.code,
            'code',
            BackupErrorCode.invalidBusinessData,
          ),
        ),
      );
    } finally {
      await fixture.database.close();
    }
  });

  test('normalise un ancien nœud container en item_container', () {
    final legacy = BackupPayload.normalizeLegacyNode({
      'id': 'x',
      'node_type': 'container',
      'description': 'ancien',
      'quantity': null,
      'value_mode': 'financial',
      'financial_value_cents': 500,
      'sentimental_value': null,
    }, dataSchemaVersion: 1);
    expect(legacy['node_type'], 'item_container');
    expect(legacy['quantity'], 1);
    expect(legacy['description'], isNull);
    expect(legacy['value_mode'], isNull);
    expect(legacy['financial_value_cents'], isNull);

    Map<String, Object?> zero() => {
      'node_type': 'item',
      'description': 'ancien',
      'quantity': 2,
      'value_mode': 'financial',
      'financial_value_cents': 0,
      'sentimental_value': null,
    };
    final v1Zero = BackupPayload.normalizeLegacyNode(
      zero(),
      dataSchemaVersion: 1,
    );
    expect(v1Zero['node_type'], 'item');
    expect(v1Zero['quantity'], 2);
    expect(v1Zero['value_mode'], isNull,
        reason: r'V1 : 0 $ était le défaut de création avant DEV-17');
    expect(v1Zero['financial_value_cents'], isNull);

    for (final version in [2, 3, backupDataSchemaVersion]) {
      final explicitZero = BackupPayload.normalizeLegacyNode(
        zero(),
        dataSchemaVersion: version,
      );
      expect(explicitZero['value_mode'], 'financial', reason: '$version');
      expect(explicitZero['financial_value_cents'], 0, reason: '$version');
    }

    final priced = BackupPayload.normalizeLegacyNode({
      'node_type': 'item',
      'value_mode': 'financial',
      'financial_value_cents': 100,
    }, dataSchemaVersion: 1);
    expect(priced['value_mode'], 'financial');
    expect(priced['financial_value_cents'], 100);
  });

  test('aller-retour : aucune, 0 \$, montant et sentimentale restitués '
      'fidèlement', () async {
    final source = await open();
    final target = await open();
    try {
      final root = (await source.engine.createNode(
        name: 'Salon',
        type: NodeType.location,
        parentId: (await source.engine.goodsRoot()).id,
      )).id;
      final cases = <String, NodeValuation?>{
        'Sans valeur': null,
        'Zéro': const FinancialValuation(0),
        'Montant': const FinancialValuation(1250),
        'Souvenir': const SentimentalValuation(3),
      };
      for (final MapEntry(key: name, value: valuation) in cases.entries) {
        final node = await source.engine.createNode(
          name: name,
          type: NodeType.item,
          parentId: root,
        );
        await source.engine.setValuation(node.id, valuation);
      }
      final container = await source.engine.createNode(
        name: 'Coffre',
        type: NodeType.itemContainer,
        parentId: root,
      );
      await source.engine.setValuation(
        container.id,
        const FinancialValuation(0),
      );
      final bytes = await source.exporter.buildFileBytes();

      final restorer = BackupRestorer(target.database, clock: () => fixedNow);
      final prepared = await restorer.prepare(bytes);
      await restorer.apply(prepared.snapshot);
      await restorer.acknowledgeJournal();

      final salon = (await target.engine.getChildren(
        (await target.engine.goodsRoot()).id,
      )).single;
      final restored = {
        for (final node in await target.engine.getChildren(salon.id))
          node.name: node.valuation,
      };
      for (final MapEntry(key: name, value: valuation) in cases.entries) {
        expect(restored[name], valuation, reason: name);
      }
      expect(restored['Coffre'], const FinancialValuation(0));
    } finally {
      await source.database.close();
      await target.database.close();
    }
  });

  test('restaure un inventaire vide valide', () async {
    final source = await open();
    final target = await open();
    try {
      final bytes = await source.exporter.buildFileBytes();
      await target.engine.createNode(name: 'À remplacer',
        type: NodeType.location,
        parentId: (await target.engine.goodsRoot()).id,);
      final restorer = BackupRestorer(target.database, clock: () => fixedNow);
      final prepared = await restorer.prepare(bytes);
      expect(prepared.summary.nodeCount, 0);
      await restorer.apply(prepared.snapshot);
      await restorer.acknowledgeJournal();
      expect(await target.engine.getRootLocations(), isEmpty);
    } finally {
      await source.database.close();
      await target.database.close();
    }
  });
}
