import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/app_strings.dart';
import 'package:inventory/app/settings/reminder_notification_preview.dart';
import 'package:inventory/app/settings/reminders_settings_page.dart';
import 'package:inventory/core/reminders/reminder_scheduler.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('io.github.cometom3.inventory/reminders');

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  Future<void> pumpPage(
    WidgetTester tester,
    Map<String, Object?> caps,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 1.5;
    addTearDown(tester.view.reset);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          return switch (call.method) {
            'ensureChannel' => null,
            'getPresentationCapabilities' => caps,
            'startPresentationTrial' => <String, Object?>{},
            'startDeferredPresentationTrial' => <String, Object?>{},
            'cancelPresentationTrial' => <String, Object?>{},
            'requestPermission' => true,
            _ => null,
          };
        });
    await tester.pumpWidget(
      MaterialApp(
        home: RemindersSettingsPage(
          scheduler: ReminderScheduler(android: true, channel: channel),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  test('aperçu : notifications coupées masquent la présentation', () {
    expect(
      ReminderNotificationPreview.effects({
        'notificationsStatus': 'disabled',
        'soundStatus': 'disabled',
      }),
      [AppStrings.remindersPreviewHidden],
    );
  });

  test('aperçu : son et horaires limités restent distincts', () {
    final notes = ReminderNotificationPreview.effects({
      'notificationsStatus': 'available',
      'nativeBannerStatus': 'available',
      'soundStatus': 'disabled',
      'vibrationStatus': 'available',
      'exactAlarmStatus': 'disabled',
      'backgroundStatus': 'available',
      'dndStatus': 'available',
      'lockscreenStatus': 'unknown',
      'persistentBannerStatus': 'available',
    });
    expect(notes, contains(AppStrings.remindersPreviewSilent));
    expect(notes, contains(AppStrings.remindersPreviewExactLimited));
    expect(notes, contains(AppStrings.remindersPreviewLockscreenUnknown));
    expect(notes, isNot(contains(AppStrings.remindersPreviewHidden)));
  });

  testWidgets('page : aperçu, groupes, essai ; plein écran absent', (
    tester,
  ) async {
    await pumpPage(tester, {
      'notificationsStatus': 'available',
      'exactAlarmStatus': 'available',
      'backgroundStatus': 'limited',
      'nativeBannerStatus': 'available',
      'soundStatus': 'available',
      'vibrationStatus': 'disabled',
      'lockscreenStatus': 'unknown',
      'persistentBannerStatus': 'disabled',
      'dndStatus': 'available',
      'contextualUsageStatus': 'disabled',
      'canScheduleExactAlarms': true,
      'canDrawOverlays': false,
      'usageAccessGranted': false,
      'trialActive': false,
    });

    expect(find.text(AppStrings.remindersPreviewAction), findsOneWidget);
    expect(find.text(AppStrings.remindersPreviewGood), findsOneWidget);
    expect(find.text(AppStrings.remindersGroupEssential), findsOneWidget);
    expect(find.text(AppStrings.remindersGroupEssentialHelp), findsOneWidget);
    expect(find.text(AppStrings.remindersPreviewNoVibration), findsOneWidget);
    expect(find.text(AppStrings.remindersCapBackgroundOff), findsOneWidget);
    expect(find.textContaining('plein écran'), findsNothing);

    await tester.scrollUntilVisible(
      find.text(AppStrings.remindersGroupPresentationHelp),
      400,
    );
    expect(find.text(AppStrings.remindersGroupPresentationHelp), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text(AppStrings.remindersTrialStart),
      400,
    );
    expect(find.text(AppStrings.remindersTrialTitle), findsOneWidget);
    expect(find.text(AppStrings.remindersTrialDeferred), findsOneWidget);
  });
}
