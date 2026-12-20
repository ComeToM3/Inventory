import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/app_strings.dart';
import 'package:inventory/app/appearance/chromatic_harmony.dart';
import 'package:inventory/app/environment/environment_preferences.dart';
import 'package:inventory/app/environment/environment_scope.dart';
import 'package:inventory/app/inventory_creation_screen.dart';
import 'package:inventory/app/inventory_tree_controller.dart';
import 'package:inventory/app/inventory_tree_screen.dart';
import 'package:inventory/app/inventory_ui.dart';
import 'package:inventory/app/inventory_dialog.dart';
import 'package:inventory/app/main_navigation_screen.dart';
import 'package:inventory/app/profiles/profile_session.dart';
import 'package:inventory/app/purchase_acquire_screen.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/permanent_roots.dart';
import 'package:inventory/core/environment/environment_catalog.dart';
import 'package:inventory/core/profiles/inventory_profile.dart';
import 'package:inventory/core/reminders/reminder_scheduler.dart';

import '../helpers/engine_fixtures.dart';

/// V4-REF-19 / 19-C1 — présélection hiérarchique de la position (ENV-04) ;
/// constitution de la structure de base d'un profil vierge (ENV-01/02).
void main() {
  const m = 'Maison ou appartement';
  late InventoryDatabase database;
  late InventoryEngine engine;
  late EnvironmentPreferences preferences;

  setUp(() async {
    database = InventoryDatabase(NativeDatabase.memory());
    engine = InventoryEngine(database);
    preferences = EnvironmentPreferences(database);
    for (final space in InventorySpace.values) {
      await engine.ensurePermanentRoot(space: space);
    }
  });

  tearDown(() async {
    preferences.dispose();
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

  Future<void> constitute(WidgetTester tester) async {
    await tester.runAsync(() async {
      await preferences.load();
      await preferences.setContexts({UsageContext.personal});
      await engine.constituteEnvironment({UsageContext.personal});
    });
  }

  Future<void> pumpScreen(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 1.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      EnvironmentScope(
        controller: preferences,
        child: MaterialApp(home: home),
      ),
    );
    await pumpFrames(tester, 20);
  }

  Future<List<InventoryNode>> childrenOf(
    WidgetTester tester,
    String parentId,
  ) async =>
      (await tester.runAsync(() => engine.getChildren(parentId)))!;

  Future<InventoryNode> placeIn(
    WidgetTester tester,
    String rootId,
    String path,
  ) async {
    var parentId = rootId;
    late InventoryNode node;
    for (final name in path.split('/')) {
      node = (await childrenOf(tester, parentId))
          .singleWhere((n) => n.name == name);
      parentId = node.id;
    }
    return node;
  }

  Future<InventoryNode> stockPlace(WidgetTester tester, String path) =>
      placeIn(tester, PermanentRoots.stockId, path);

  Future<List<String>> names(WidgetTester tester, String parentId) async => [
    for (final node in await childrenOf(tester, parentId)) node.name,
  ];

  Future<void> dispose(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpFrames(tester, 4);
  }

  /// Chip of a suggestion, read with its parent (« Cuisine › Lait »).
  Finder chip(String path) => find.widgetWithText(
    ChoiceChip,
    path.split(' › ').map(inventoryDisplayName).join(' › '),
  );

  bool chipSelected(WidgetTester tester, String path) =>
      tester.widget<ChoiceChip>(chip(path)).selected;

  Future<void> typeName(WidgetTester tester, String name) async {
    await tester.enterText(find.byKey(const ValueKey('creation-name')), name);
    await pumpFrames(tester, 6);
  }

  Future<void> tapCreate(WidgetTester tester) async {
    final button = find.text(AppStrings.create).last;
    await tester.ensureVisible(button);
    await tester.tap(button);
    await pumpFrames(tester, 20);
  }

  Future<InventoryTreeController> stockCreation(
    WidgetTester tester, {
    bool assistPosition = true,
    InventoryNode? initialParent,
  }) async {
    final stock = InventoryTreeController(engine, space: InventorySpace.stock);
    addTearDown(stock.dispose);
    await pumpScreen(
      tester,
      InventoryCreationScreen(
        controller: stock,
        type: NodeType.item,
        assistPosition: assistPosition,
        initialParent: initialParent,
      ),
    );
    return stock;
  }

  group('présélection à la création', () {
    testWidgets(
        'Café : Cuisine › Garde-manger présélectionné ; validé, rangé et '
        'continuité hiérarchique Biens', (tester) async {
      await constitute(tester);
      await stockCreation(tester);
      await typeName(tester, 'Café');
      expect(chipSelected(tester, 'Cuisine › Garde-manger'), isTrue);

      await tapCreate(tester);
      final pantry = await stockPlace(tester, '$m/Cuisine/Garde-manger');
      expect(await names(tester, pantry.id), ['Café']);
      final goodsKitchen =
          await placeIn(tester, PermanentRoots.goodsId, '$m/Cuisine');
      final goodsPantry = (await childrenOf(tester, goodsKitchen.id)).single;
      expect(goodsPantry.name, 'Garde-manger');
      expect(goodsPantry.type, NodeType.itemContainer);
      expect(await childrenOf(tester, goodsPantry.id), isEmpty,
          reason: 'le produit reste dans Stock');
      await dispose(tester);
    });

    testWidgets('la position suit le nom tant qu’elle n’est pas choisie',
        (tester) async {
      await constitute(tester);
      await stockCreation(tester);
      await typeName(tester, 'Lait');
      expect(chipSelected(tester, 'Cuisine › Réfrigérateur'), isTrue);
      await typeName(tester, 'Papier imprimante');
      expect(chipSelected(tester, 'Chambre › Bureau'), isTrue);
      await typeName(tester, 'Shampooing');
      expect(chipSelected(tester, '$m › Salle de bain'), isTrue);

      await typeName(tester, 'Zx qwv');
      expect(find.byType(ChoiceChip), findsNothing);
      await tapCreate(tester);
      expect(
        (await childrenOf(tester, PermanentRoots.stockId))
            .where((n) => n.name == 'Zx qwv'),
        hasLength(1),
        reason: 'sans correspondance, la position par défaut revient',
      );
      await dispose(tester);
    });

    testWidgets('un choix explicite n’est jamais remplacé', (tester) async {
      await constitute(tester);
      await stockCreation(tester);
      await typeName(tester, 'Détergent');
      expect(chipSelected(tester, '$m › Buanderie'), isTrue);
      await tester.tap(find.byIcon(Icons.keyboard_arrow_up));
      await pumpFrames(tester, 4);
      expect(chipSelected(tester, '$m › Buanderie'), isFalse);

      await typeName(tester, 'Lait');
      expect(chipSelected(tester, 'Cuisine › Réfrigérateur'), isFalse,
          reason: 'la proposition reste offerte, pas imposée');
      await dispose(tester);
    });

    testWidgets('parent contextuel (ajout dans un lieu) : aucune présélection',
        (tester) async {
      await constitute(tester);
      final bath = await stockPlace(tester, '$m/Salle de bain');
      await stockCreation(tester, assistPosition: false, initialParent: bath);
      await typeName(tester, 'Café');
      expect(chipSelected(tester, 'Cuisine › Garde-manger'), isFalse);
      await tapCreate(tester);
      expect(await names(tester, bath.id), ['Café']);
      await dispose(tester);
    });

    testWidgets('homonymes : aucune présélection arbitraire', (tester) async {
      await tester.runAsync(() async {
        for (final name in ['Frigo', 'Réfrigérateur']) {
          await engine.createUnderRoot(
            name: name,
            type: NodeType.location,
            space: InventorySpace.stock,
          );
        }
      });
      await stockCreation(tester);
      await typeName(tester, 'Lait');
      final chips = tester.widgetList<ChoiceChip>(find.byType(ChoiceChip));
      expect(chips, hasLength(2));
      expect(chips.where((c) => c.selected), isEmpty);
      await dispose(tester);
    });

    testWidgets('sans orientation : lieux réels de Biens reconnus',
        (tester) async {
      final office = (await tester.runAsync(
        () => engine.createUnderRoot(name: 'Bureau', type: NodeType.location),
      ))!;
      final goods = InventoryTreeController(engine);
      addTearDown(goods.dispose);
      await pumpScreen(
        tester,
        InventoryCreationScreen(
          controller: goods,
          type: NodeType.item,
          assistPosition: true,
        ),
      );
      await typeName(tester, 'Papier imprimante');
      expect(chipSelected(tester, 'Bureau'), isTrue);
      await tapCreate(tester);
      expect(
        (await childrenOf(tester, office.id)).map((n) => n.name),
        ['Papier imprimante'],
      );
      await dispose(tester);
    });
  });

  group('nature dans Stock : emplacement ou bien contenant', () {
    for (final (path, label, role) in [
      ('$m/Cuisine', AppStrings.locationType, ChromaticRole.materialContext),
      (
        '$m/Cuisine/Réfrigérateur',
        AppStrings.itemContainerType,
        ChromaticRole.containingGoods,
      ),
      (
        '$m/Chambre/Commode',
        AppStrings.itemContainerType,
        ChromaticRole.containingGoods,
      ),
      (
        '$m/Salle de bain',
        AppStrings.locationType,
        ChromaticRole.intermediateLocation,
      ),
    ]) {
      testWidgets('$path : fiche « $label », rôle ${role.name}',
          (tester) async {
        await constitute(tester);
        final node = await stockPlace(tester, path);
        final children = await childrenOf(tester, node.id);
        expect(
          chromaticRoleFor(
            node: node,
            isActionLeaf: false,
            directChildren: children,
          ),
          role,
        );
        final stock =
            InventoryTreeController(engine, space: InventorySpace.stock);
        addTearDown(stock.dispose);
        await pumpScreen(
          tester,
          InventoryCreationScreen(
            controller: stock,
            type: node.type,
            existing: node,
          ),
        );
        expect(find.text('${AppStrings.edit} $label'), findsOneWidget);
        await dispose(tester);
      });
    }
  });

  group('acquisition', () {
    Future<InventoryNode> need(WidgetTester tester) async =>
        (await tester.runAsync(
          () => engine.createUnderRoot(
            name: 'Shampooing',
            type: NodeType.item,
            space: InventorySpace.toBuy,
          ),
        ))!;

    Future<void> pumpAcquire(
      WidgetTester tester,
      InventoryNode need,
      InventorySpace destination,
    ) async {
      final toBuy = InventoryTreeController(engine, space: InventorySpace.toBuy);
      final goods = InventoryTreeController(engine);
      final stock = InventoryTreeController(engine, space: InventorySpace.stock);
      addTearDown(toBuy.dispose);
      addTearDown(goods.dispose);
      addTearDown(stock.dispose);
      await pumpScreen(
        tester,
        PurchaseAcquireScreen(
          toBuyController: toBuy,
          goodsController: goods,
          stockController: stock,
          need: need,
          initialDestination: destination,
        ),
      );
    }

    testWidgets(
        'même présélection qu’à la création ; validée, rangée et '
        'continuité Biens', (tester) async {
      await constitute(tester);
      final shampoo = await need(tester);
      await pumpAcquire(tester, shampoo, InventorySpace.stock);
      expect(chipSelected(tester, '$m › Salle de bain'), isTrue);

      final submit = find.text(AppStrings.purchaseAction);
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await pumpFrames(tester, 20);

      final bath = await stockPlace(tester, '$m/Salle de bain');
      expect(
        (await childrenOf(tester, bath.id)).map((n) => n.name),
        ['Shampooing'],
      );
      final goodsHouse = await placeIn(tester, PermanentRoots.goodsId, m);
      expect(
        (await childrenOf(tester, goodsHouse.id)).map((n) => n.name),
        [
          'Cuisine',
          'Chambre principale',
          'Chambre secondaire',
          'Salon',
          'Salle de bain',
          'Buanderie',
        ],
        reason: 'pièce déjà présente dans Biens : rien ajouté',
      );
      await dispose(tester);
    });

    testWidgets(
        'V4-REF-20 : position correspondante par identité, même sans '
        'affinité de nom', (tester) async {
      await constitute(tester);
      final pantry = (await tester.runAsync(() async {
        final toBuyHouse = (await engine.getChildren(PermanentRoots.toBuyId))
            .singleWhere((n) => n.name == m);
        final toBuyKitchen = (await engine.getChildren(toBuyHouse.id))
            .singleWhere((n) => n.name == 'Cuisine');
        return (await engine.getChildren(toBuyKitchen.id))
            .singleWhere((n) => n.name == 'Garde-manger');
      }))!;
      final item = (await tester.runAsync(
        () => engine.createUnderRoot(
          name: 'Zx qwv',
          type: NodeType.item,
          space: InventorySpace.toBuy,
          parentId: pantry.id,
        ),
      ))!;
      await pumpAcquire(tester, item, InventorySpace.stock);
      expect(chipSelected(tester, 'Cuisine › Garde-manger'), isTrue);
      await dispose(tester);
    });

    testWidgets('l’espace reste celui demandé ; choix explicite préservé',
        (tester) async {
      await constitute(tester);
      final shampoo = await need(tester);
      await pumpAcquire(tester, shampoo, InventorySpace.goods);
      expect(chipSelected(tester, '$m › Salle de bain'), isTrue,
          reason: 'la pièce de base de Biens');

      await tester.tap(find.text(AppStrings.destinationStock));
      await pumpFrames(tester, 10);
      expect(chipSelected(tester, '$m › Salle de bain'), isTrue);
      await tester.tap(find.byIcon(Icons.keyboard_arrow_up));
      await pumpFrames(tester, 10);
      expect(chipSelected(tester, '$m › Salle de bain'), isFalse,
          reason: 'aucune présélection ne revient sur un choix explicite');
      await dispose(tester);
    });
  });

  group('confirmation progressive (ENV-06)', () {
    /// Slant of the tree title span reading [name]; throws when absent.
    FontStyle? titleSlant(WidgetTester tester, String name) {
      for (final rich in tester.widgetList<RichText>(find.byType(RichText))) {
        FontStyle? slant;
        var hit = false;
        rich.text.visitChildren((span) {
          if (span is TextSpan && span.text == name) {
            slant = span.style?.fontStyle;
            hit = true;
            return false;
          }
          return true;
        });
        if (hit) return slant;
      }
      throw StateError('titre $name absent');
    }

    testWidgets('titre en italique tant que non confirmé, droit ensuite',
        (tester) async {
      await constitute(tester);
      final garage = (await tester.runAsync(
        () => engine.createUnderRoot(name: 'Garage', type: NodeType.location),
      ))!;
      final goods = InventoryTreeController(engine);
      addTearDown(goods.dispose);
      await pumpScreen(
        tester,
        Scaffold(body: InventoryTreeScreen(controller: goods)),
      );
      final house = inventoryDisplayName(m);
      expect(titleSlant(tester, house), FontStyle.italic);
      expect(titleSlant(tester, garage.name), isNull);
      expect(find.bySemanticsLabel(RegExp('${RegExp.escape(house)}.*'
          '${RegExp.escape(AppStrings.unconfirmedNode)}')), findsOneWidget);

      final houseNode = await placeIn(tester, PermanentRoots.goodsId, m);
      await tester.runAsync(
        () => goods.engine.markNodeSheetConsulted(houseNode.id),
      );
      await tester.runAsync(goods.refreshLoadedChildren);
      await pumpFrames(tester, 4);
      expect(titleSlant(tester, house), FontStyle.italic,
          reason: 'consulter n’est pas confirmer');

      final salon =
          await placeIn(tester, PermanentRoots.goodsId, '$m/Salon');
      await tester.runAsync(() => engine.renameNode(salon.id, 'Séjour'));
      await tester.runAsync(goods.refreshLoadedChildren);
      await pumpFrames(tester, 4);
      expect(titleSlant(tester, house), isNull,
          reason: 'ancêtre d’un élément confirmé');
      await dispose(tester);
    });
  });

  group('profil et structure de base', () {
    Future<ProfileSession> openSession(
      WidgetTester tester,
      InventoryProfile profile,
    ) async {
      final session = (await tester.runAsync(
        () => ProfileSession.open(
          profile,
          scheduler: ReminderScheduler(android: false),
          database: database,
        ),
      ))!;
      addTearDown(() {
        session.appearance.dispose();
        session.environment.dispose();
      });
      return session;
    }

    testWidgets('Domestique vierge : structure de son usage constituée',
        (tester) async {
      final session = await openSession(tester, InventoryProfile.domestic);
      expect(await tester.runAsync(session.constituteIfBlank), isTrue);
      expect(session.environment.contexts, {UsageContext.personal});
      for (final root in [
        PermanentRoots.goodsId,
        PermanentRoots.stockId,
        PermanentRoots.toBuyId,
      ]) {
        expect(await names(tester, root), [m],
            reason: 'une branche sous Inventaire');
      }
      expect(
        await names(tester, (await stockPlace(tester, m)).id),
        ['Cuisine', 'Chambre', 'Salon', 'Salle de bain', 'Buanderie'],
      );
      final kitchen = await stockPlace(tester, '$m/Cuisine');
      expect(
        await names(tester, kitchen.id),
        ['Réfrigérateur', 'Garde-manger'],
      );
      final goodsHouse = await placeIn(tester, PermanentRoots.goodsId, m);
      expect(await names(tester, goodsHouse.id), [
        'Cuisine',
        'Chambre principale',
        'Chambre secondaire',
        'Salon',
        'Salle de bain',
        'Buanderie',
      ]);
      final toBuyHouse = await placeIn(tester, PermanentRoots.toBuyId, m);
      expect(await childrenOf(tester, toBuyHouse.id), hasLength(6));
      expect(await tester.runAsync(session.constituteIfBlank), isFalse,
          reason: 'une seule fois');
    });

    testWidgets('Entreprise vierge : seule la branche Entreprise',
        (tester) async {
      final session = await openSession(tester, InventoryProfile.business);
      expect(await tester.runAsync(session.constituteIfBlank), isTrue);
      expect(session.environment.contexts, {UsageContext.business});
      expect(await names(tester, PermanentRoots.stockId), ['Entreprise']);
      expect(await names(tester, (await stockPlace(tester, 'Entreprise')).id), [
        'Accueil',
        'Administration',
        'Entrepôt',
        'Expédition',
        'Salle de pause',
      ]);
    });

    testWidgets('inventaire commencé : orientation non imposée',
        (tester) async {
      await tester.runAsync(
        () => engine.createUnderRoot(name: 'Salon', type: NodeType.location),
      );
      final session = await openSession(tester, InventoryProfile.domestic);
      expect(await tester.runAsync(session.constituteIfBlank), isFalse);
      expect(session.environment.answered, isFalse);
      expect(await names(tester, PermanentRoots.goodsId), ['Salon']);
    });

    testWidgets('navigation principale : plus d’invite d’orientation',
        (tester) async {
      await tester.runAsync(preferences.load);
      await pumpScreen(
        tester,
        MainNavigationScreen(engine: engine, database: database),
      );
      expect(find.byType(InventoryDialog), findsNothing);
      expect(preferences.answered, isFalse);
      await dispose(tester);
    });
  });
}
