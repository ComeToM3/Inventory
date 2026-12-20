import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/profiles/profile_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/domain/inventory_engine.dart';
import 'package:inventory/core/domain/inventory_models.dart';
import 'package:inventory/core/domain/permanent_roots.dart';
import 'package:inventory/core/domain/reminder_policy.dart';
import 'package:inventory/core/environment/environment_catalog.dart';
import 'package:inventory/core/profiles/inventory_profile.dart';
import 'package:inventory/core/profiles/profile_registry.dart';
import 'package:inventory/core/reminders/reminder_native_key.dart';
import 'package:inventory/core/reminders/reminder_scheduler.dart';

import '../helpers/engine_fixtures.dart';

/// Profils Domestique et Entreprise (ENV-01, RAP-05, SAU-01) : registre,
/// isolation des bases, activation, rappels transversaux.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const remindersChannel = MethodChannel(
    'io.github.cometom3.inventory/reminders',
  );
  late Directory support;
  late List<MethodCall> nativeCalls;
  late List<Map<String, Object?>> nativeStore;
  late List<Map<String, Object?>> pendingInterventions;
  final opened = <InventoryDatabase>[];

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    support = await Directory.systemTemp.createTemp('inventory_profiles_');
    ProfileStorage.overrideSupportDirectory(() async => support);
    nativeCalls = [];
    nativeStore = [];
    pendingInterventions = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(remindersChannel, (call) async {
          nativeCalls.add(call);
          final args = call.arguments;
          switch (call.method) {
            case 'listScheduled':
              return [
                for (final entry in nativeStore)
                  {'reminderId': entry['reminderId']},
              ];
            case 'upsert':
              final map = Map<String, Object?>.from(args as Map);
              nativeStore
                ..removeWhere((e) => e['reminderId'] == map['reminderId'])
                ..add(map);
            case 'cancel':
              final key = (args as Map)['reminderId'];
              nativeStore.removeWhere((e) => e['reminderId'] == key);
            case 'drainPendingInterventions':
              final drained = List.of(pendingInterventions);
              pendingInterventions.clear();
              return drained;
          }
          return null;
        });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(remindersChannel, null);
    for (final db in opened) {
      try {
        await db.close();
      } on Object {
        // Already closed by its session.
      }
    }
    opened.clear();
    ProfileStorage.overrideSupportDirectory(null);
    // Windows : discardOrphanTemps (non attendu à l’ouverture) peut encore
    // tenir `photos/` ou `documents/` ; quelques essais suffisent.
    for (var attempt = 0; attempt < 8; attempt++) {
      try {
        if (await support.exists()) await support.delete(recursive: true);
        break;
      } on FileSystemException {
        if (attempt == 7) rethrow;
        await Future<void>.delayed(const Duration(milliseconds: 25));
      }
    }
  });

  InventoryDatabase openBase(InventoryProfile profile) {
    final dir = profile == InventoryProfile.domestic
        ? support
        : Directory(
            '${support.path}${Platform.pathSeparator}profiles'
            '${Platform.pathSeparator}${profile.storageValue}',
          );
    dir.createSync(recursive: true);
    final db = InventoryDatabase(
      NativeDatabase(
        File('${dir.path}${Platform.pathSeparator}inventory.sqlite'),
      ),
    );
    opened.add(db);
    return db;
  }

  Future<bool> baseExists(InventoryProfile profile) async =>
      (await ProfileStorage.databaseFile(profile)).exists();

  /// A base that already exists on the device (created and closed).
  Future<void> seedBase(InventoryProfile profile, {String? node}) async {
    final db = openBase(profile);
    final engine = InventoryEngine(db);
    await engine.goodsRoot();
    if (node != null) {
      await engine.createUnderRoot(name: node, type: NodeType.location);
    }
    await db.close();
    opened.remove(db);
  }

  ProfileController controller(ReminderScheduler scheduler) {
    final c = ProfileController(
      scheduler: scheduler,
      openDatabase: openBase,
    );
    addTearDown(() async {
      await c.close();
      c.dispose();
    });
    return c;
  }

  ReminderScheduler scheduler() => ReminderScheduler(android: true);

  Future<File> registryFile() async =>
      File('${support.path}${Platform.pathSeparator}${ProfileRegistry.fileName}');

  Future<List<String>> rootNames(InventoryEngine engine, String rootId) async =>
      [for (final node in await engine.getChildren(rootId)) node.name];

  group('registre', () {
    test('absent, valide, illisible', () async {
      final registry = ProfileRegistry();
      expect((await registry.read()).status, ProfileRegistryStatus.absent);

      await registry.write(
        active: InventoryProfile.business,
        created: {InventoryProfile.domestic, InventoryProfile.business},
      );
      final valid = await registry.read();
      expect(valid.status, ProfileRegistryStatus.valid);
      expect(valid.active, InventoryProfile.business);
      expect(valid.created, {
        InventoryProfile.domestic,
        InventoryProfile.business,
      });

      final file = await registryFile();
      for (final content in [
        'pas du json',
        '{"version":1,"active":"office","created":["office"]}',
        '{"version":1,"active":"business","created":["domestic"]}',
        '{"version":2,"active":"domestic","created":["domestic"]}',
        '[]',
      ]) {
        await file.writeAsString(content);
        expect(
          (await registry.read()).status,
          ProfileRegistryStatus.unreadable,
          reason: content,
        );
      }
    });
  });

  group('démarrage', () {
    test('appareil vierge : choix exclusif, aucune base créée avant', () async {
      final c = controller(scheduler());
      await c.start();
      expect(c.phase, ProfilePhase.choosing);
      expect(await baseExists(InventoryProfile.domestic), isFalse);
      expect(await baseExists(InventoryProfile.business), isFalse);

      await c.choose(InventoryProfile.business);
      expect(c.phase, ProfilePhase.ready);
      expect(c.active, InventoryProfile.business);
      expect(await baseExists(InventoryProfile.business), isTrue);
      expect(await baseExists(InventoryProfile.domestic), isFalse);
      final session = c.activeSession!;
      expect(session.environment.contexts, {UsageContext.business});
      expect(
        await rootNames(session.engine, PermanentRoots.stockId),
        ['Entreprise'],
        reason: 'structure de base de son usage seulement (ENV-02)',
      );
      final registry = await ProfileRegistry().read();
      expect(registry.active, InventoryProfile.business);
      expect(registry.created, {InventoryProfile.business});
    });

    test('installation antérieure : la base existante devient Domestique', () async {
      await seedBase(InventoryProfile.domestic, node: 'Grenier');
      final c = controller(scheduler());
      await c.start();
      expect(c.phase, ProfilePhase.ready);
      expect(c.active, InventoryProfile.domestic);
      final session = c.activeSession!;
      expect(
        await rootNames(session.engine, PermanentRoots.goodsId),
        ['Grenier'],
        reason: 'aucune migration ni structure ajoutée à un inventaire commencé',
      );
      expect(session.environment.answered, isFalse);
      expect((await ProfileRegistry().read()).active, InventoryProfile.domestic);
      expect(await baseExists(InventoryProfile.business), isFalse);
    });

    test('registre illisible : aucune base de remplacement', () async {
      await seedBase(InventoryProfile.domestic, node: 'Cave');
      await (await registryFile()).writeAsString('{corrompu');
      final c = controller(scheduler());
      await c.start();
      expect(c.phase, ProfilePhase.unreadableRegistry);
      expect(c.available, {InventoryProfile.domestic});
      expect(await baseExists(InventoryProfile.business), isFalse);

      await c.openAvailable(InventoryProfile.domestic);
      expect(c.phase, ProfilePhase.ready);
      expect(
        await rootNames(c.activeSession!.engine, PermanentRoots.goodsId),
        ['Cave'],
      );
      expect(
        (await ProfileRegistry().read()).status,
        ProfileRegistryStatus.valid,
      );
    });

    test('base active disparue : échec signalé, rien n’est recréé', () async {
      await seedBase(InventoryProfile.domestic);
      await ProfileRegistry().write(
        active: InventoryProfile.business,
        created: {InventoryProfile.domestic, InventoryProfile.business},
      );
      final c = controller(scheduler());
      await c.start();
      expect(c.phase, ProfilePhase.failed);
      expect(c.missing, InventoryProfile.business);
      expect(c.available, {InventoryProfile.domestic});
      expect(await baseExists(InventoryProfile.business), isFalse);
    });
  });

  group('changement de profil', () {
    test('création à la première activation, isolation, refus pendant une '
        'saisie, profil enregistré mais disparu', () async {
      final c = controller(scheduler());
      await c.start();
      await c.choose(InventoryProfile.domestic);
      final domestic = c.activeSession!;
      await domestic.engine.createUnderRoot(
        name: 'Atelier',
        type: NodeType.location,
      );
      expect(ProfileStorage.active, InventoryProfile.domestic);

      var formOpen = true;
      bool probe() => formOpen;
      c.registerWorkProbe(probe);
      expect(
        await c.activate(InventoryProfile.business),
        ProfileActivation.workInProgress,
      );
      expect(c.active, InventoryProfile.domestic);
      expect(await baseExists(InventoryProfile.business), isFalse);

      formOpen = false;
      expect(
        await c.activate(InventoryProfile.business),
        ProfileActivation.activated,
      );
      expect(c.active, InventoryProfile.business);
      expect(ProfileStorage.active, InventoryProfile.business);
      final business = c.activeSession!;
      expect(business.environment.contexts, {UsageContext.business});
      expect(
        await rootNames(business.engine, PermanentRoots.goodsId),
        isNot(contains('Atelier')),
        reason: 'aucune donnée propagée entre profils',
      );
      expect(
        await rootNames(domestic.engine, PermanentRoots.goodsId),
        contains('Atelier'),
      );
      expect(c.takePendingMessage(InventoryProfile.domestic), isNull);
      expect(c.takePendingMessage(InventoryProfile.business), isNotNull);

      expect(
        await c.activate(InventoryProfile.domestic),
        ProfileActivation.activated,
      );
      expect(c.activeSession, same(domestic), reason: 'session conservée');
      final registry = await ProfileRegistry().read();
      expect(registry.active, InventoryProfile.domestic);
      expect(registry.created, InventoryProfile.values.toSet());
    });

    test('profil enregistré dont la base a disparu : jamais recréé', () async {
      await seedBase(InventoryProfile.domestic);
      await ProfileRegistry().write(
        active: InventoryProfile.domestic,
        created: {InventoryProfile.domestic, InventoryProfile.business},
      );
      final c = controller(scheduler());
      await c.start();
      expect(c.phase, ProfilePhase.ready);
      expect(
        await c.activate(InventoryProfile.business),
        ProfileActivation.missing,
      );
      expect(c.active, InventoryProfile.domestic);
      expect(await baseExists(InventoryProfile.business), isFalse);
    });
  });

  group('rappels transversaux', () {
    late DateTime now;

    /// Same ids in both bases: one backup restored in each profile.
    String Function() sequence() {
      var n = 0;
      return () {
        n++;
        return '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';
      };
    }

    Future<({InventoryEngine engine, String reminderId})> seedReminder(
      ReminderScheduler s,
      InventoryProfile profile,
    ) async {
      final engine = InventoryEngine(
        openBase(profile),
        clock: () => now,
        generateId: sequence(),
        onReminderSchedule: s.handlerFor(profile.storageValue),
      );
      s.attachEngine(engine, profileId: profile.storageValue);
      await engine.goodsRoot();
      final place = await engine.createUnderRoot(
        name: 'Atelier',
        type: NodeType.location,
      );
      final action = await engine.createAction(
        targetNodeId: place.id,
        title: 'Vérifier',
      );
      final reminder = await engine.configureActionReminder(
        action.id,
        intervalDays: 7,
      );
      return (engine: engine, reminderId: reminder.id);
    }

    test('clés natives par profil, annulation et Vu sans effet sur l’autre '
        'profil malgré des identifiants identiques', () async {
      now = DateTime(2026, 3, 3, 12);
      final s = scheduler();
      s.profileLabel = (id) => id == 'business' ? 'Entreprise' : 'Domestique';
      final home = await seedReminder(s, InventoryProfile.domestic);
      final work = await seedReminder(s, InventoryProfile.business);
      expect(home.reminderId, work.reminderId);
      final id = home.reminderId;
      nativeStore.add({'reminderId': id}); // armed before profiles
      nativeStore.add({'reminderId': 'settings-presentation-trial'});

      await s.reconcileAll();
      final keys = {for (final e in nativeStore) e['reminderId']};
      expect(keys, {
        'domestic:$id',
        'business:$id',
        'settings-presentation-trial',
      }, reason: 'entrée non préfixée retirée, essai conservé');
      final businessEntry = nativeStore.singleWhere(
        (e) => e['reminderId'] == 'business:$id',
      );
      expect(businessEntry['tag'], 'business:$id');
      expect(
        businessEntry['notificationId'],
        ReminderPolicy.notificationIdFor('business:$id'),
      );
      expect(businessEntry['body'] as String, startsWith('Entreprise · '));

      await s.cancelProfile('business');
      expect({for (final e in nativeStore) e['reminderId']}, {
        'domestic:$id',
        'settings-presentation-trial',
      });

      now = DateTime(2026, 3, 12, 12);
      pendingInterventions.add({
        'kind': 'vu',
        'reminderId': ReminderNativeKey.scoped('business', id),
        'sqliteApplied': false,
        'occurrenceEpochMillis':
            DateTime(2026, 3, 11, 8).millisecondsSinceEpoch,
      });
      await s.applyPendingNativeInterventions();
      expect(
        (await work.engine.getReminder(id))!.acknowledgedOccurrenceAt,
        isNotNull,
      );
      expect(
        (await home.engine.getReminder(id))!.acknowledgedOccurrenceAt,
        isNull,
        reason: 'le rappel homonyme de Domestique reste en attente',
      );
      expect(await home.engine.listBellReminders(), hasLength(1));
    });

    test('clé native : analyse et entrées antérieures', () {
      final parsed = ReminderNativeKey.parse('business:abc');
      expect(parsed.profileId, 'business');
      expect(parsed.reminderId, 'abc');
      expect(ReminderNativeKey.parse('abc').profileId, isNull);
      expect(
        ReminderNativeKey.isLegacyBusinessKey(
          '00000000-0000-4000-8000-000000000001',
        ),
        isTrue,
      );
      expect(
        ReminderNativeKey.isLegacyBusinessKey('settings-presentation-trial'),
        isFalse,
      );
      expect(
        ReminderNativeKey.isLegacyBusinessKey(
          'domestic:00000000-0000-4000-8000-000000000001',
        ),
        isFalse,
      );
    });
  });
}
