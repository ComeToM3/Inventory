import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/app/backup_protection_store.dart';
import 'package:inventory/core/backup/backup_file_name.dart';
import 'package:inventory/core/backup/backup_protection.dart';
import 'package:inventory/core/profiles/inventory_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('noms courts, profil et jour ; unicité sans écrasement', () {
    final day = DateTime(2026, 12, 20);
    expect(
      BackupFileName.suggested(when: day, profileLabel: 'Domestique'),
      'Inventory-Domestique-2026-12-20.invbackup',
    );
    expect(
      BackupFileName.suggested(when: day, profileLabel: 'Entreprise'),
      'Inventory-Entreprise-2026-12-20.invbackup',
    );
    expect(
      BackupFileName.unique(
        when: day,
        profileLabel: 'Domestique',
        existingNames: const ['Inventory-Domestique-2026-12-20.invbackup'],
      ),
      'Inventory-Domestique-2026-12-20-2.invbackup',
    );
  });

  test('protection : fichier requis, jamais l’historique seul', () {
    final record = BackupProtectionRecord(
      savedAt: DateTime.utc(2026, 12, 20),
      uri: 'content://backup',
      displayName: 'Inventory-Domestique-2026-12-20.invbackup',
      fingerprint: 'abc',
      onDevice: true,
    );
    expect(
      evaluateBackupProtection(
        record: null,
        fileAvailable: false,
        currentFingerprint: 'abc',
      ).kind,
      BackupProtectionKind.none,
    );
    expect(
      evaluateBackupProtection(
        record: record,
        fileAvailable: false,
        currentFingerprint: 'abc',
      ).kind,
      BackupProtectionKind.inaccessible,
    );
    expect(
      evaluateBackupProtection(
        record: record,
        fileAvailable: true,
        currentFingerprint: 'changed',
      ).kind,
      BackupProtectionKind.stale,
    );
    expect(
      evaluateBackupProtection(
        record: record,
        fileAvailable: true,
        currentFingerprint: 'abc',
      ).kind,
      BackupProtectionKind.current,
    );
    expect(
      evaluateBackupProtection(
        record: record,
        fileAvailable: false,
        currentFingerprint: 'abc',
      ).needsBackup,
      isTrue,
    );
  });

  test(
    'historique local distinct par profil, hors fichier de sauvegarde',
    () async {
      SharedPreferences.setMockInitialValues({});
      final store = BackupProtectionStore();
      await store.saveFolder(
        const BackupFolder(
          uri: 'content://tree',
          folderUri: 'content://tree/sauvegardes',
          label: 'Documents/Inventory/Sauvegardes',
          onDevice: true,
        ),
      );
      await store.saveRecord(
        InventoryProfile.domestic,
        BackupProtectionRecord(
          savedAt: DateTime.utc(2026, 12, 20, 15),
          uri: 'content://file',
          displayName: 'Inventory-Domestique-2026-12-20.invbackup',
          fingerprint: 'fp-d',
          onDevice: true,
        ),
      );
      final folder = await store.folder();
      expect(folder?.label, 'Documents/Inventory/Sauvegardes');
      expect(folder?.onDevice, isTrue);
      expect(
        (await store.record(InventoryProfile.domestic))?.fingerprint,
        'fp-d',
      );
      expect(await store.record(InventoryProfile.business), isNull);
      await store.markInvited(InventoryProfile.domestic, 'fp-d');
      expect(await store.invitedFingerprint(InventoryProfile.domestic), 'fp-d');
      expect(await store.invitedFingerprint(InventoryProfile.business), isNull);
    },
  );
}
