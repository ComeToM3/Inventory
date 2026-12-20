import 'dart:io';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:drift/native.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/app_strings.dart';
import 'package:inventory/app/goods_documents_field.dart';
import 'package:inventory/app/goods_main_photo_field.dart';
import 'package:inventory/app/inventory_creation_screen.dart';
import 'package:inventory/app/inventory_tree_controller.dart';
import 'package:inventory/app/inventory_ui.dart';
import 'package:inventory/core/backup/backup_media.dart';
import 'package:inventory/core/domain/analysis/analysis_records.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/stock_quantity.dart';
import 'package:inventory/core/media/goods_document_store.dart';
import 'package:inventory/core/media/goods_photo_store.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import '../helpers/engine_fixtures.dart';

class _FakePaths extends PathProviderPlatform {
  _FakePaths(this.root);
  final Directory root;

  @override
  Future<String?> getApplicationSupportPath() async => root.path;

  @override
  Future<String?> getTemporaryPath() async => p.join(root.path, 'cache');
}

base class _PickedFile extends PlatformFile {
  _PickedFile(this.file) : uri = Uri.file(file.path);

  final File file;

  @override
  String get name => p.basename(file.path);

  @override
  final Uri uri;

  @override
  XFile get xFile => XFile(file.path);

  @override
  int? lengthSync() => file.lengthSync();

  @override
  Future<int?> length() => file.length();

  @override
  Future<Uint8List> readAsBytes() => file.readAsBytes();

  @override
  Stream<Uint8List> readAsByteStream() =>
      file.openRead().map(Uint8List.fromList);
}

class _FakePicker extends FilePickerPlatform {
  File? next;

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    final file = next;
    return file == null ? null : _PickedFile(file);
  }
}

/// 1×1 PNG, enough for the photo preview to decode.
final _pngBytes = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0xF8, 0xCF, 0xC0, 0xF0,
  0x1F, 0x00, 0x05, 0x00, 0x01, 0xFF, 0x89, 0x99, 0x3D, 0x1D, 0x00, 0x00,
  0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

/// Fiches matérielles : aucune écriture sans modification effective,
/// validation atomique du niveau Stock et intégrité des documents et de la
/// photo d'un Bien en cas d'échec, d'annulation ou d'interruption.
void main() {
  late InventoryDatabase database;
  late InventoryEngine engine;

  setUp(() {
    database = InventoryDatabase(NativeDatabase.memory());
    engine = InventoryEngine(database);
  });

  tearDown(() async {
    await database.close();
  });

  Future<void> pumpFrames(WidgetTester tester, [int count = 12]) async {
    for (var i = 0; i < count; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<List<Object?>> openFiche(WidgetTester tester, Widget fiche) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 1.5;
    addTearDown(tester.view.reset);
    final navigatorKey = GlobalKey<NavigatorState>();
    final results = <Object?>[];
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        home: const Scaffold(body: SizedBox.expand()),
      ),
    );
    navigatorKey.currentState!
        .push<Object?>(MaterialPageRoute(builder: (_) => fiche))
        .then(results.add);
    await pumpFrames(tester, 20);
    return results;
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.tap(find.text(text).last);
    await pumpFrames(tester, 20);
  }

  Finder fieldWithText(String text) => find.byWidgetPredicate(
        (widget) => widget is EditableText && widget.controller.text == text,
      );

  Future<void> sqlTrigger(WidgetTester? tester, String sql) async {
    if (tester == null) return database.customStatement(sql);
    await tester.runAsync(() => database.customStatement(sql));
  }

  const failCorrection =
      "CREATE TRIGGER zz_fail_correct BEFORE INSERT ON stock_movements "
      "WHEN NEW.movement_type = 'correct' "
      "BEGIN SELECT RAISE(ABORT, 'zz'); END;";
  const dropFailCorrection = 'DROP TRIGGER zz_fail_correct;';

  Future<List<StockMovementType>> movementTypes(String nodeId) async => [
        for (final entry in await engine.getStockMovements(nodeId)) entry.type,
      ];

  group('A1 — validation sans modification effective', () {
    testWidgets('Biens : nom modifié puis rétabli — fermeture sans écriture, '
        'valeur et objectif intacts', (tester) async {
      final controller = InventoryTreeController(engine);
      addTearDown(controller.dispose);
      final bike = (await tester.runAsync(() async {
        final home = await engine.createUnderRoot(
          name: 'ZZ Maison',
          type: NodeType.location,
        );
        return engine.createUnderRoot(
          name: 'ZZ Vélo',
          type: NodeType.item,
          parentId: home.id,
          valuation: const FinancialValuation(1250),
          objective: ItemObjective.sell,
        );
      }))!;
      final results = await openFiche(
        tester,
        InventoryCreationScreen(
          controller: controller,
          type: NodeType.item,
          existing: bike,
        ),
      );
      await tester.enterText(find.byType(TextFormField).first, 'ZZ Autre');
      await pumpFrames(tester);
      await tester.enterText(find.byType(TextFormField).first, bike.name);
      await pumpFrames(tester);
      await tapText(tester, AppStrings.save);

      expect(results, [false]);
      final after = (await tester.runAsync(() => engine.getNode(bike.id)))!;
      expect(after.updatedAt, bike.updatedAt);
      expect(after.valuation, isA<FinancialValuation>());
      expect((after.valuation! as FinancialValuation).unitCents, 1250);
      expect(after.objective, ItemObjective.sell);
      final actions =
          (await tester.runAsync(() => engine.listActionsForTarget(bike.id)))!;
      expect(actions, hasLength(1),
          reason: 'aucune resynchronisation d’objectif');
    });

    testWidgets('Biens : modification effective — écrite',
        (tester) async {
      final controller = InventoryTreeController(engine);
      addTearDown(controller.dispose);
      final bike = (await tester.runAsync(() async {
        final home = await engine.createUnderRoot(
          name: 'ZZ Maison',
          type: NodeType.location,
        );
        return engine.createUnderRoot(
          name: 'ZZ Vélo',
          type: NodeType.item,
          parentId: home.id,
          valuation: const FinancialValuation(1250),
        );
      }))!;
      final results = await openFiche(
        tester,
        InventoryCreationScreen(
          controller: controller,
          type: NodeType.item,
          existing: bike,
        ),
      );
      await tester.enterText(find.byType(TextFormField).first, 'ZZ Vélo bleu');
      await pumpFrames(tester);
      await tapText(tester, AppStrings.save);
      expect(results, [true]);
      final after = (await tester.runAsync(() => engine.getNode(bike.id)))!;
      expect(after.name, 'ZZ Vélo bleu');
      expect((after.valuation! as FinancialValuation).unitCents, 1250);
    });

    testWidgets('Stock : niveau modifié puis rétabli, référence reformulée — '
        'aucun mouvement, aucune écriture', (tester) async {
      final controller =
          InventoryTreeController(engine, space: InventorySpace.stock);
      addTearDown(controller.dispose);
      final rice = (await tester.runAsync(() async {
        final root = await engine.stockRoot();
        return engine.createNode(
          name: 'ZZ Riz',
          type: NodeType.item,
          space: InventorySpace.stock,
          parentId: root.id,
          stockReference: 3,
          stockLevel: StockLevel.half,
        );
      }))!;
      final movementsBefore =
          (await tester.runAsync(() => movementTypes(rice.id)))!;
      final results = await openFiche(
        tester,
        InventoryCreationScreen(
          controller: controller,
          type: NodeType.item,
          existing: rice,
        ),
      );
      final stepper = tester.widget<InventoryStockLevelStepper>(
        find.byType(InventoryStockLevelStepper),
      );
      stepper.onChanged(StockLevel.empty);
      await pumpFrames(tester);
      tester
          .widget<InventoryStockLevelStepper>(
            find.byType(InventoryStockLevelStepper),
          )
          .onChanged(StockLevel.half);
      await tester.enterText(fieldWithText('3'), ' 3 ');
      await pumpFrames(tester);
      await tapText(tester, AppStrings.save);

      expect(results, [false]);
      final after = (await tester.runAsync(() => engine.getNode(rice.id)))!;
      expect(after.updatedAt, rice.updatedAt);
      expect(after.stockLevel, StockLevel.half);
      expect(await tester.runAsync(() => movementTypes(rice.id)),
          movementsBefore);
    });

    testWidgets('À acheter : prix cible reformulé — aucune écriture',
        (tester) async {
      final controller =
          InventoryTreeController(engine, space: InventorySpace.toBuy);
      addTearDown(controller.dispose);
      final need = (await tester.runAsync(
        () => engine.createUnderRoot(
          name: 'ZZ Piles',
          type: NodeType.item,
          space: InventorySpace.toBuy,
          targetPriceCents: 400,
        ),
      ))!;
      final results = await openFiche(
        tester,
        InventoryCreationScreen(
          controller: controller,
          type: NodeType.item,
          existing: need,
        ),
      );
      await tester.enterText(fieldWithText('4,00'), '4');
      await pumpFrames(tester);
      await tapText(tester, AppStrings.save);
      expect(results, [false]);
      final after = (await tester.runAsync(() => engine.getNode(need.id)))!;
      expect(after.updatedAt, need.updatedAt);
      expect(after.targetPriceCents, 400);
    });

    testWidgets('effet de consultation conservé : indicateur acquitté à '
        'l’ouverture, fermeture sans autre écriture', (tester) async {
      final controller = InventoryTreeController(engine);
      addTearDown(controller.dispose);
      final bike = (await tester.runAsync(() async {
        final home = await engine.createUnderRoot(
          name: 'ZZ Maison',
          type: NodeType.location,
        );
        return engine.createUnderRoot(
          name: 'ZZ Vélo',
          type: NodeType.item,
          parentId: home.id,
          awaitingSheetConsultation: true,
        );
      }))!;
      final results = await openFiche(
        tester,
        InventoryCreationScreen(
          controller: controller,
          type: NodeType.item,
          existing: bike,
        ),
      );
      await tapText(tester, AppStrings.save);
      expect(results, [false]);
      final after = (await tester.runAsync(() => engine.getNode(bike.id)))!;
      expect(after.awaitingSheetConsultation, isFalse);
      expect(after.name, bike.name);
    });
  });

  group('D09-36 — échec à l’écriture du niveau Stock', () {
    test('création : aucun produit, puis une seule création à la nouvelle '
        'tentative', () async {
      final root = await engine.stockRoot();
      await sqlTrigger(null, failCorrection);
      await expectLater(
        engine.createNode(
          name: 'ZZ Riz',
          type: NodeType.item,
          space: InventorySpace.stock,
          parentId: root.id,
          stockLevel: StockLevel.quarter,
        ),
        throwsA(anything),
      );
      expect(await engine.getChildren(root.id), isEmpty);
      await sqlTrigger(null, dropFailCorrection);
      await engine.createNode(
        name: 'ZZ Riz',
        type: NodeType.item,
        space: InventorySpace.stock,
        parentId: root.id,
        stockLevel: StockLevel.quarter,
      );
      final children = await engine.getChildren(root.id);
      expect(children, hasLength(1));
      expect(children.single.stockLevel, StockLevel.quarter);
    });

    test('modification : nom, niveau et historique inchangés', () async {
      final root = await engine.stockRoot();
      final rice = await engine.createNode(
        name: 'ZZ Riz',
        type: NodeType.item,
        space: InventorySpace.stock,
        parentId: root.id,
        stockLevel: StockLevel.half,
      );
      final history = await movementTypes(rice.id);
      await sqlTrigger(null, failCorrection);
      await expectLater(
        engine.updateStockProduct(
          rice.id,
          name: 'ZZ Riz long',
          parentId: root.id,
          stockLevel: StockLevel.empty,
        ),
        throwsA(anything),
      );
      final after = await engine.getNode(rice.id);
      expect(after.name, rice.name);
      expect(after.stockLevel, StockLevel.half);
      expect(after.updatedAt, rice.updatedAt);
      expect(await movementTypes(rice.id), history);
    });

    testWidgets('fiche, création : saisie conservée, puis un seul produit',
        (tester) async {
      final controller =
          InventoryTreeController(engine, space: InventorySpace.stock);
      addTearDown(controller.dispose);
      final root = (await tester.runAsync(engine.stockRoot))!;
      await sqlTrigger(tester, failCorrection);
      final results = await openFiche(
        tester,
        InventoryCreationScreen(
          controller: controller,
          type: NodeType.item,
          initialParent: root,
        ),
      );
      await tester.enterText(find.byType(TextFormField).first, 'ZZ Riz');
      tester
          .widget<InventoryStockLevelStepper>(
            find.byType(InventoryStockLevelStepper),
          )
          .onChanged(StockLevel.quarter);
      await pumpFrames(tester);
      await tapText(tester, AppStrings.create);

      expect(results, isEmpty, reason: 'la fiche reste ouverte');
      expect(find.text(AppStrings.creationError), findsOneWidget);
      expect(find.text('ZZ Riz'), findsOneWidget);
      expect(
        tester
            .widget<InventoryStockLevelStepper>(
              find.byType(InventoryStockLevelStepper),
            )
            .level,
        StockLevel.quarter,
      );
      expect(await tester.runAsync(() => engine.getChildren(root.id)),
          isEmpty);

      await sqlTrigger(tester, dropFailCorrection);
      await tapText(tester, AppStrings.create);
      expect(results, hasLength(1));
      final children =
          (await tester.runAsync(() => engine.getChildren(root.id)))!;
      expect(children, hasLength(1), reason: 'aucun doublon');
      expect(children.single.stockLevel, StockLevel.quarter);
    });

    testWidgets('fiche, modification : saisie conservée, historique intact',
        (tester) async {
      final controller =
          InventoryTreeController(engine, space: InventorySpace.stock);
      addTearDown(controller.dispose);
      final rice = (await tester.runAsync(() async {
        final root = await engine.stockRoot();
        return engine.createNode(
          name: 'ZZ Riz',
          type: NodeType.item,
          space: InventorySpace.stock,
          parentId: root.id,
        );
      }))!;
      await sqlTrigger(tester, failCorrection);
      final results = await openFiche(
        tester,
        InventoryCreationScreen(
          controller: controller,
          type: NodeType.item,
          existing: rice,
        ),
      );
      await tester.enterText(find.byType(TextFormField).first, 'ZZ Riz long');
      tester
          .widget<InventoryStockLevelStepper>(
            find.byType(InventoryStockLevelStepper),
          )
          .onChanged(StockLevel.empty);
      await pumpFrames(tester);
      await tapText(tester, AppStrings.save);

      expect(results, isEmpty);
      expect(find.text(AppStrings.saveError), findsOneWidget);
      expect(find.text('ZZ Riz long'), findsOneWidget);
      var after = (await tester.runAsync(() => engine.getNode(rice.id)))!;
      expect(after.name, rice.name);
      expect(after.stockLevel, StockLevel.full);
      expect(await tester.runAsync(() => movementTypes(rice.id)),
          [StockMovementType.initial]);

      await sqlTrigger(tester, dropFailCorrection);
      await tapText(tester, AppStrings.save);
      expect(results, [true]);
      after = (await tester.runAsync(() => engine.getNode(rice.id)))!;
      expect(after.name, 'ZZ Riz long');
      expect(after.stockLevel, StockLevel.empty);
      expect(
        (await tester.runAsync(() => movementTypes(rice.id)))!
            .where((type) => type == StockMovementType.correct),
        hasLength(1),
      );
    });
  });

  group('D09-37 — documents et photo d’un Bien', () {
    late Directory support;
    late _FakePicker picker;
    late PathProviderPlatform previousPaths;
    late FilePickerPlatform previousPicker;

    setUp(() {
      support = Directory.systemTemp.createTempSync('inv_docs_');
      previousPaths = PathProviderPlatform.instance;
      previousPicker = FilePickerPlatform.instance;
      PathProviderPlatform.instance = _FakePaths(support);
      picker = _FakePicker();
      FilePickerPlatform.instance = picker;
    });

    tearDown(() {
      PathProviderPlatform.instance = previousPaths;
      FilePickerPlatform.instance = previousPicker;
      try {
        support.deleteSync(recursive: true);
      } on FileSystemException {
        // Best effort.
      }
    });

    File supportFile(String relPath) => File(p.join(support.path, relPath));

    List<String> filesIn(String dir) {
      final directory = Directory(p.join(support.path, dir));
      if (!directory.existsSync()) return const [];
      return [
        for (final entity in directory.listSync())
          if (entity is File) '$dir/${p.basename(entity.path)}',
      ]..sort();
    }

    File sourceFile(String name, String content) {
      final source = Directory(p.join(support.path, 'external'))
        ..createSync(recursive: true);
      return File(p.join(source.path, name))..writeAsStringSync(content);
    }

    /// Goods item with one saved document and a saved photo.
    Future<InventoryNode> seedItem(WidgetTester tester) async =>
        (await tester.runAsync(() async {
          supportFile('documents/zz-ancien.pdf')
            ..createSync(recursive: true)
            ..writeAsStringSync('ancien');
          supportFile('photos/zz-photo.webp')
            ..createSync(recursive: true)
            ..writeAsBytesSync(_pngBytes);
          final home = await engine.createUnderRoot(
            name: 'ZZ Maison',
            type: NodeType.location,
          );
          final bike = await engine.createUnderRoot(
            name: 'ZZ Vélo',
            type: NodeType.item,
            parentId: home.id,
            photoRelPath: 'photos/zz-photo.webp',
          );
          await engine.syncNodeDocuments(
            bike.id,
            documents: const [
              NodeDocumentWrite(
                displayName: 'zz-ancien.pdf',
                relPath: 'documents/zz-ancien.pdf',
                mimeType: 'application/pdf',
                byteSize: 6,
              ),
            ],
          );
          return engine.getNode(bike.id);
        }))!;

    Future<void> addDocument(WidgetTester tester, File source) async {
      picker.next = source;
      tester
          .widget<GoodsMainPhotoField>(find.byType(GoodsMainPhotoField))
          .onPickDocument(DocumentQualification.other);
      await pumpFrames(tester, 20);
    }

    Future<void> removeSavedDocument(WidgetTester tester) async {
      final field = tester.widget<GoodsDocumentsField>(
        find.byType(GoodsDocumentsField),
      );
      field.onRemove(field.documents.firstWhere((doc) => doc.saved != null));
      await pumpFrames(tester);
      await tester.tap(
        find.widgetWithText(FilledButton, AppStrings.documentDissociate),
      );
      await pumpFrames(tester);
    }

    Future<void> removePhoto(WidgetTester tester) async {
      tester
          .widget<GoodsMainPhotoField>(find.byType(GoodsMainPhotoField))
          .onRemove();
      await pumpFrames(tester);
      await tester.tap(find.widgetWithText(FilledButton, AppStrings.removePhoto));
      await pumpFrames(tester);
    }

    Future<List<NodeDocument>> documentsOf(WidgetTester tester, String id) async =>
        (await tester.runAsync(() => engine.listNodeDocuments(id)))!;

    Future<void> expectBackupReadable(WidgetTester tester) async {
      await tester.runAsync(() async {
        final nodes = await database.select(database.nodes).get();
        final docs = await database.select(database.documents).get();
        await BackupMedia.collectReferenced(
          photoRelPaths: [for (final node in nodes) node.photoRelPath],
          documentRelPaths: [for (final doc in docs) doc.relPath],
        );
      });
    }

    const failDocumentInsert =
        "CREATE TRIGGER zz_fail_doc BEFORE INSERT ON documents "
        "BEGIN SELECT RAISE(ABORT, 'zz'); END;";

    testWidgets('modification en échec : documents, photo et saisie '
        'conservés ; nouvelle tentative sans doublon', (tester) async {
      final controller = InventoryTreeController(engine);
      addTearDown(controller.dispose);
      final bike = await seedItem(tester);
      final results = await openFiche(
        tester,
        InventoryCreationScreen(
          controller: controller,
          type: NodeType.item,
          existing: bike,
        ),
      );
      await addDocument(tester, sourceFile('zz-facture.pdf', 'facture'));
      await removeSavedDocument(tester);
      await removePhoto(tester);
      await tester.enterText(find.byType(TextFormField).first, 'ZZ Vélo bleu');
      await pumpFrames(tester);
      await sqlTrigger(tester, failDocumentInsert);
      await tapText(tester, AppStrings.save);

      expect(results, isEmpty, reason: 'la fiche reste ouverte');
      expect(find.text(AppStrings.saveError), findsOneWidget);
      expect(find.text('ZZ Vélo bleu'), findsOneWidget);
      expect(find.text('zz-facture.pdf'), findsOneWidget,
          reason: 'le document ajouté reste dans la saisie');
      var node = (await tester.runAsync(() => engine.getNode(bike.id)))!;
      expect(node.name, bike.name, reason: 'aucune modification partielle');
      expect(node.photoRelPath, 'photos/zz-photo.webp');
      expect(supportFile('photos/zz-photo.webp').existsSync(), isTrue);
      var docs = await documentsOf(tester, bike.id);
      expect([for (final doc in docs) doc.relPath], ['documents/zz-ancien.pdf']);
      expect(filesIn('documents'), ['documents/zz-ancien.pdf'],
          reason: 'aucune copie orpheline après l’échec');
      expect(filesIn('documents/tmp'), hasLength(1),
          reason: 'la copie en attente est conservée pour réessayer');
      await expectBackupReadable(tester);

      await sqlTrigger(tester, 'DROP TRIGGER zz_fail_doc;');
      await tapText(tester, AppStrings.save);

      expect(results, [true]);
      node = (await tester.runAsync(() => engine.getNode(bike.id)))!;
      expect(node.name, 'ZZ Vélo bleu');
      expect(node.photoRelPath, isNull);
      expect(supportFile('photos/zz-photo.webp').existsSync(), isFalse);
      docs = await documentsOf(tester, bike.id);
      expect([for (final doc in docs) doc.displayName], ['zz-facture.pdf'],
          reason: 'un seul document, sans doublon');
      expect(supportFile(docs.single.relPath).readAsStringSync(), 'facture');
      expect(
        filesIn('documents'),
        unorderedEquals(['documents/zz-ancien.pdf', docs.single.relPath]),
        reason: 'le document dissocié reste conservé (I7, V5-DEV-04)',
      );
      expect(filesIn('documents/tmp'), isEmpty);
      await expectBackupReadable(tester);
    });

    testWidgets('création en échec : aucun bien, aucune copie ; nouvelle '
        'tentative : un seul bien et son document', (tester) async {
      final controller = InventoryTreeController(engine);
      addTearDown(controller.dispose);
      final home = (await tester.runAsync(
        () => engine.createUnderRoot(
          name: 'ZZ Maison',
          type: NodeType.location,
        ),
      ))!;
      final results = await openFiche(
        tester,
        InventoryCreationScreen(
          controller: controller,
          type: NodeType.item,
          initialParent: home,
        ),
      );
      await tester.enterText(find.byType(TextFormField).first, 'ZZ Lampe');
      await addDocument(tester, sourceFile('zz-notice.pdf', 'notice'));
      await sqlTrigger(tester, failDocumentInsert);
      await tapText(tester, AppStrings.create);

      expect(results, isEmpty);
      expect(find.text(AppStrings.creationError), findsOneWidget);
      expect(find.text('zz-notice.pdf'), findsOneWidget);
      expect(await tester.runAsync(() => engine.getChildren(home.id)),
          isEmpty, reason: 'bien et documents validés ensemble');
      expect(filesIn('documents'), isEmpty);
      expect(filesIn('documents/tmp'), hasLength(1));

      await sqlTrigger(tester, 'DROP TRIGGER zz_fail_doc;');
      await tapText(tester, AppStrings.create);

      expect(results, hasLength(1));
      final children =
          (await tester.runAsync(() => engine.getChildren(home.id)))!;
      expect(children, hasLength(1), reason: 'aucun doublon');
      final docs = await documentsOf(tester, children.single.id);
      expect(docs.single.displayName, 'zz-notice.pdf');
      expect(supportFile(docs.single.relPath).readAsStringSync(), 'notice');
      expect(filesIn('documents/tmp'), isEmpty);
    });

    testWidgets('annulation : documents, photo et fichiers inchangés, copie '
        'en attente retirée', (tester) async {
      final controller = InventoryTreeController(engine);
      addTearDown(controller.dispose);
      final bike = await seedItem(tester);
      final results = await openFiche(
        tester,
        InventoryCreationScreen(
          controller: controller,
          type: NodeType.item,
          existing: bike,
        ),
      );
      await addDocument(tester, sourceFile('zz-facture.pdf', 'facture'));
      await removeSavedDocument(tester);
      await removePhoto(tester);
      await tapText(tester, AppStrings.cancel);
      await tapText(tester, AppStrings.discard);

      expect(results, [false]);
      final node = (await tester.runAsync(() => engine.getNode(bike.id)))!;
      expect(node.photoRelPath, 'photos/zz-photo.webp');
      expect(node.updatedAt, bike.updatedAt);
      final docs = await documentsOf(tester, bike.id);
      expect([for (final doc in docs) doc.relPath], ['documents/zz-ancien.pdf']);
      expect(filesIn('documents'), ['documents/zz-ancien.pdf']);
      expect(filesIn('photos'), ['photos/zz-photo.webp']);
      expect(filesIn('documents/tmp'), isEmpty);
    });

    test('promotion par copie : le temporaire reste jusqu’à la validation',
        () async {
      final store = GoodsDocumentStore();
      final pending = await store.copyToTemp(
        sourcePath: sourceFile('zz-a.pdf', 'a').path,
        displayName: 'zz-a.pdf',
        extension: 'pdf',
      );
      final relPath = await store.promoteTemp(pending);
      expect(pending.tempFile.existsSync(), isTrue);
      expect(supportFile(relPath).readAsStringSync(), 'a');

      final photos = GoodsPhotoStore();
      final tempPhoto = File(p.join(support.path, 'photos', 'tmp', 'zz.webp'))
        ..createSync(recursive: true)
        ..writeAsBytesSync(_pngBytes);
      final photoRel = await photos.promoteTemp(tempPhoto);
      expect(tempPhoto.existsSync(), isTrue);
      expect(supportFile(photoRel).existsSync(), isTrue);
    });

    test('reprise après interruption : seuls les temporaires sont balayés',
        () async {
      supportFile('documents/zz-garde.pdf')
        ..createSync(recursive: true)
        ..writeAsStringSync('garde');
      supportFile('documents/tmp/zz-orphelin.pdf')
        ..createSync(recursive: true)
        ..writeAsStringSync('x');
      supportFile('photos/zz-garde.webp')
        ..createSync(recursive: true)
        ..writeAsBytesSync(_pngBytes);
      supportFile('photos/tmp/zz-orphelin.webp')
        ..createSync(recursive: true)
        ..writeAsBytesSync(_pngBytes);

      await GoodsDocumentStore().discardOrphanTemps();
      await GoodsPhotoStore().discardOrphanTemps();

      expect(filesIn('documents'), ['documents/zz-garde.pdf']);
      expect(filesIn('documents/tmp'), isEmpty);
      expect(filesIn('photos'), ['photos/zz-garde.webp']);
      expect(filesIn('photos/tmp'), isEmpty);
    });
  });
}
