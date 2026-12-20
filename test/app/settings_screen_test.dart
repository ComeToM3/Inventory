import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/app_strings.dart';
import 'package:inventory/app/appearance/appearance_scope.dart';
import 'package:inventory/app/environment/environment_scope.dart';
import 'package:inventory/app/profiles/profile_controller.dart';
import 'package:inventory/app/settings/reminders_settings_page.dart';
import 'package:inventory/app/settings_screen.dart';
import 'package:inventory/core/database/inventory_database.dart';
import 'package:inventory/core/environment/environment_catalog.dart';
import 'package:inventory/core/profiles/inventory_profile.dart';
import 'package:inventory/core/reminders/reminder_scheduler.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakePaths extends PathProviderPlatform {
  _FakePaths(this.root);
  final Directory root;

  @override
  Future<String?> getApplicationSupportPath() async => root.path;

  @override
  Future<String?> getTemporaryPath() async => p.join(root.path, 'tmp');
}

/// PAR-01 — accueil des Paramètres, pages dédiées, résumés d'état, retour
/// refusé pendant une sauvegarde ; page Profil (ENV-01).
void main() {
  late InventoryDatabase database;
  late ProfileController profiles;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    database = InventoryDatabase(NativeDatabase.memory());
    profiles = ProfileController(
      scheduler: ReminderScheduler(android: false),
      fixedDatabase: database,
    );
  });

  tearDown(() async {
    profiles.dispose();
  });

  Future<void> pumpFrames(WidgetTester tester, [int count = 12]) async {
    for (var i = 0; i < count; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> pumpSettings(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 1.5;
    addTearDown(tester.view.reset);
    await tester.runAsync(profiles.start);
    final session = profiles.activeSession!;
    await tester.pumpWidget(
      AppearanceScope(
        controller: session.appearance,
        child: EnvironmentScope(
          controller: session.environment,
          child: MaterialApp(
            home: SettingsScreen(
              database: database,
              engine: session.engine,
              reminderScheduler: ReminderScheduler(),
              profiles: profiles,
            ),
          ),
        ),
      ),
    );
    await pumpFrames(tester, 12);
  }

  Future<void> dispose(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpFrames(tester, 4);
  }

  testWidgets('accueil : groupes, rubriques, résumés ; aucune commande', (
    tester,
  ) async {
    await pumpSettings(tester);

    for (final label in [
      AppStrings.settingsGroupPreferences,
      AppStrings.profileSection,
      AppStrings.appearanceSection,
      AppStrings.remindersPresentationSection,
      AppStrings.settingsGroupData,
      AppStrings.backupSection,
      AppStrings.settingsGroupAssistance,
      AppStrings.help,
      AppStrings.about,
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(find.text(AppStrings.profileDomestic), findsOneWidget);
    expect(find.text(AppStrings.remindersSummaryAllAvailable), findsOneWidget);
    expect(find.text(AppStrings.restoreInventory), findsNothing);
    expect(find.text(AppStrings.profileOpen), findsNothing);
    expect(find.byType(FilledButton), findsNothing);
    await dispose(tester);
  });

  testWidgets('Profil : deux profils, l’actif marqué ; échec d’activation '
      'sans perte du profil ouvert', (tester) async {
    await pumpSettings(tester);
    expect(
      profiles.activeSession!.environment.contexts,
      {UsageContext.personal},
      reason: 'base vierge constituée pour son profil (ENV-02)',
    );
    await tester.tap(find.text(AppStrings.profileSection));
    await pumpFrames(tester, 20);
    expect(find.text(AppStrings.profileHelp), findsOneWidget);
    expect(find.text(AppStrings.profileDomestic), findsOneWidget);
    expect(find.text(AppStrings.profileBusiness), findsOneWidget);
    expect(find.textContaining(AppStrings.profileActive), findsOneWidget);
    expect(find.textContaining(AppStrings.profileNotCreated), findsOneWidget);
    expect(find.text('Orientation'), findsNothing);

    // No profile root on the test host: the activation fails.
    await tester.tap(find.text(AppStrings.profileOpen));
    await pumpFrames(tester, 20);
    expect(profiles.active, InventoryProfile.domestic);
    expect(find.text(AppStrings.profileActivationFailed), findsOneWidget);
    await dispose(tester);
  });

  testWidgets('pages Rappels et Apparence atteignables ; plein écran absent', (
    tester,
  ) async {
    await pumpSettings(tester);
    await tester.tap(find.text(AppStrings.remindersPresentationSection));
    await pumpFrames(tester, 20);
    expect(find.text(AppStrings.remindersGroupEssential), findsOneWidget);
    expect(find.text(AppStrings.remindersPreviewAction), findsOneWidget);
    expect(find.text(AppStrings.remindersPreviewGood), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(AppStrings.remindersTrialTitle),
      300,
    );
    expect(find.text(AppStrings.remindersGroupContext), findsOneWidget);
    expect(find.textContaining('plein écran'), findsNothing);
    await tester.pageBack();
    await pumpFrames(tester, 20);

    await tester.tap(find.text(AppStrings.appearanceSection));
    await pumpFrames(tester, 20);
    expect(find.text(AppStrings.chromaticHarmony), findsOneWidget);
    await dispose(tester);
  });

  testWidgets('sauvegarde : retour refusé tant que l’export est en cours', (
    tester,
  ) async {
    final support = Directory.systemTemp.createTempSync('inventory_backup_ui_');
    final previousPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _FakePaths(support);
    addTearDown(() {
      PathProviderPlatform.instance = previousPaths;
      if (support.existsSync()) support.deleteSync(recursive: true);
    });
    const channel = MethodChannel('io.github.cometom3.inventory/documents');
    final pick = Completer<Object?>();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) {
      if (call.method == 'createDocument') return pick.future;
      if (call.method == 'pickBackupFolder') return null;
      if (call.method == 'documentAvailable') return Future<bool>.value(false);
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    await pumpSettings(tester);
    await tester.tap(find.text(AppStrings.backupSection));
    await pumpFrames(tester, 20);

    final save = find.widgetWithText(FilledButton, AppStrings.saveInventory);
    expect(save, findsOneWidget);
    expect(
      tester.getTopLeft(find.text(AppStrings.backupPrivacyMessage)).dy,
      lessThan(tester.getTopLeft(save).dy),
      reason: 'explication au-dessus de sa commande',
    );
    await tester.tap(save);
    await pumpFrames(tester, 4);
    await tester.tap(find.text(AppStrings.backupContinue));
    await pumpFrames(tester, 4);
    expect(find.text(AppStrings.backupExporting), findsOneWidget);

    await tester.pageBack();
    await pumpFrames(tester, 4);
    expect(find.text(AppStrings.backupSection), findsOneWidget);
    expect(find.text(AppStrings.backupOperationInProgress), findsOneWidget);

    pick.complete(null);
    await pumpFrames(tester, 8);
    expect(find.text(AppStrings.backupExporting), findsNothing);
    await tester.pump(const Duration(seconds: 4));
    await tester.pageBack();
    await pumpFrames(tester, 20);
    expect(find.text(AppStrings.settingsGroupData), findsOneWidget);
    await dispose(tester);
  });

  group('résumé des rappels', () {
    const allAvailable = {
      'notificationsStatus': 'available',
      'exactAlarmStatus': 'available',
      'backgroundStatus': 'available',
      'nativeBannerStatus': 'available',
      'soundStatus': 'available',
      'vibrationStatus': 'available',
      'lockscreenStatus': 'unknown',
      'persistentBannerStatus': 'available',
      'dndStatus': 'available',
      'contextualUsageStatus': 'available',
    };

    test('tout disponible ; « à vérifier » n’est pas une insuffisance', () {
      expect(
        ReminderCapabilities.summary(allAvailable),
        AppStrings.remindersSummaryAllAvailable,
      );
    });

    test('options seules : essentiel disponible', () {
      expect(
        ReminderCapabilities.summary({
          ...allAvailable,
          'persistentBannerStatus': 'disabled',
          'contextualUsageStatus': 'disabled',
        }),
        'Essentiel disponible · 2 options limitées ou désactivées',
      );
    });

    test('insuffisance essentielle distinguée des options', () {
      expect(
        ReminderCapabilities.summary({
          ...allAvailable,
          'exactAlarmStatus': 'disabled',
          'backgroundStatus': 'limited',
          'dndStatus': 'limited',
        }),
        '2 points essentiels à vérifier · 1 option limitée ou désactivée',
      );
    });
  });
}
