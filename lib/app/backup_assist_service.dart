import 'dart:io';

import '../core/backup/backup_contract.dart';
import '../core/backup/backup_exporter.dart';
import '../core/backup/backup_fingerprint.dart';
import '../core/backup/backup_protection.dart';
import '../core/database/inventory_database.dart';
import '../core/profiles/inventory_profile.dart';
import 'android_document_store.dart';
import 'app_strings.dart';
import 'backup_folder_service.dart';
import 'backup_protection_store.dart';
import 'profiles/profile_controller.dart';

class BackupProfileTarget {
  const BackupProfileTarget({
    required this.profile,
    required this.database,
    required this.mediaRoot,
    required this.label,
    this.owned = false,
  });

  final InventoryProfile? profile;
  final InventoryDatabase database;
  final Directory mediaRoot;
  final String label;
  final bool owned;

  Future<void> closeIfOwned() async {
    if (!owned) return;
    await database.close();
  }
}

class BackupProfileStatus {
  const BackupProfileStatus({
    required this.target,
    required this.protection,
    required this.fingerprint,
  });

  final BackupProfileTarget target;
  final BackupProtectionStatus protection;
  final String fingerprint;
}

class BackupProfileOutcome {
  const BackupProfileOutcome({required this.label, required this.result});

  final String label;
  final BackupExportResult result;
}

/// Protection state, folder writes and one-file-per-profile export.
class BackupAssistService {
  BackupAssistService({
    BackupProtectionStore? store,
    BackupFolderService? folders,
    AndroidDocumentStore? documents,
    DateTime Function()? clock,
  }) : _store = store ?? BackupProtectionStore(),
       _folders =
           folders ?? BackupFolderService(store: store, documents: documents),
       _documents = documents ?? AndroidDocumentStore(),
       _clock = clock ?? DateTime.now;

  final BackupProtectionStore _store;
  final BackupFolderService _folders;
  final AndroidDocumentStore _documents;
  final DateTime Function() _clock;

  BackupFolderService get folders => _folders;

  Future<List<BackupProfileTarget>> existingTargets({
    required InventoryDatabase activeDatabase,
    ProfileController? profiles,
    InventoryProfile? activeProfile,
  }) async {
    if (profiles == null) {
      return [
        BackupProfileTarget(
          profile: activeProfile,
          database: activeDatabase,
          mediaRoot: await ProfileStorage.rootFor(
            activeProfile ?? InventoryProfile.domestic,
          ),
          label: activeProfile == null
              ? 'Inventaire'
              : AppStrings.profileLabel(activeProfile),
        ),
      ];
    }
    final existing = <InventoryProfile>{
      ...profiles.createdProfiles,
      for (final profile in InventoryProfile.values)
        if (profiles.sessionFor(profile) != null) profile,
    };
    final targets = <BackupProfileTarget>[];
    for (final profile in InventoryProfile.values) {
      if (!existing.contains(profile)) continue;
      final session = profiles.sessionFor(profile);
      InventoryDatabase? database = session?.database;
      var owned = false;
      if (database == null) {
        final file = await ProfileStorage.databaseFile(profile);
        if (!await file.exists()) continue;
        database = InventoryDatabase.forProfile(profile);
        owned = true;
      }
      targets.add(
        BackupProfileTarget(
          profile: profile,
          database: database,
          mediaRoot: await ProfileStorage.rootFor(profile),
          label: AppStrings.profileLabel(profile),
          owned: owned,
        ),
      );
    }
    if (targets.isEmpty) {
      targets.add(
        BackupProfileTarget(
          profile: activeProfile ?? profiles.active,
          database: activeDatabase,
          mediaRoot: await ProfileStorage.rootFor(
            activeProfile ?? profiles.active ?? InventoryProfile.domestic,
          ),
          label: AppStrings.profileLabel(
            activeProfile ?? profiles.active ?? InventoryProfile.domestic,
          ),
        ),
      );
    }
    return targets;
  }

  Future<void> release(List<BackupProfileTarget> targets) async {
    for (final target in targets) {
      await target.closeIfOwned();
    }
  }

  Future<List<BackupProfileStatus>> evaluate(
    List<BackupProfileTarget> targets,
  ) async {
    final statuses = <BackupProfileStatus>[];
    for (final target in targets) {
      final fingerprint = await backupFingerprint(
        target.database,
        mediaRoot: target.mediaRoot,
      );
      final profile = target.profile;
      final record = profile == null ? null : await _store.record(profile);
      final available = record == null
          ? false
          : await _folders.fileAvailable(record.uri);
      statuses.add(
        BackupProfileStatus(
          target: target,
          fingerprint: fingerprint,
          protection: evaluateBackupProtection(
            record: record,
            fileAvailable: available,
            currentFingerprint: fingerprint,
          ),
        ),
      );
    }
    return statuses;
  }

  Future<BackupFolder?> ensureFolder({required bool chooseIfMissing}) async {
    final current = await _folders.current();
    if (current != null && await _folders.accessible(current)) return current;
    if (!chooseIfMissing) return current;
    return _folders.choose();
  }

  Future<BackupProfileOutcome> saveToFolder({
    required BackupProfileTarget target,
    required BackupFolder folder,
  }) async {
    try {
      final name = await _folders.uniqueName(
        folder: folder,
        when: _clock(),
        profileLabel: target.label,
      );
      final uri = await _folders.createFile(folder, name);
      final exporter = BackupExporter(
        target.database,
        fileLabel: target.label,
        mediaRoot: target.mediaRoot,
        clock: _clock,
      );
      final result = await exporter.exportToUri(
        uri: uri,
        displayName: name,
        writeDestinationFile: ({required String uri, required String path}) =>
            _documents.writeDocumentFromPath(uri: uri, path: path),
        readDestination: _documents.readDocument,
      );
      await _recordIfWritten(target, result, uri: uri, folder: folder);
      return BackupProfileOutcome(label: target.label, result: result);
    } on BackupException catch (error) {
      return BackupProfileOutcome(
        label: target.label,
        result: BackupExportResult(
          outcome: BackupExportOutcome.failed,
          errorCode: error.code,
        ),
      );
    } on Exception {
      return BackupProfileOutcome(
        label: target.label,
        result: const BackupExportResult(
          outcome: BackupExportOutcome.failed,
          errorCode: BackupErrorCode.writeFailed,
        ),
      );
    }
  }

  Future<BackupProfileOutcome> saveWithPicker({
    required BackupProfileTarget target,
  }) async {
    String? writtenUri;
    final exporter = BackupExporter(
      target.database,
      fileLabel: target.label,
      mediaRoot: target.mediaRoot,
      clock: _clock,
    );
    final result = await exporter.export(
      pickDestination: ({required suggestedName, required mimeType}) async {
        writtenUri = await _documents.createDocument(
          suggestedName: suggestedName,
          mimeType: mimeType,
        );
        return writtenUri;
      },
      writeDestinationFile: ({required String uri, required String path}) =>
          _documents.writeDocumentFromPath(uri: uri, path: path),
      readDestination: _documents.readDocument,
    );
    final uri = writtenUri;
    if (uri != null) {
      await _recordIfWritten(target, result, uri: uri, folder: null);
    }
    return BackupProfileOutcome(label: target.label, result: result);
  }

  Future<void> _recordIfWritten(
    BackupProfileTarget target,
    BackupExportResult result, {
    required String uri,
    required BackupFolder? folder,
  }) async {
    final profile = target.profile;
    if (profile == null) return;
    if (result.outcome != BackupExportOutcome.verified &&
        result.outcome != BackupExportOutcome.writtenUnverified) {
      return;
    }
    final fingerprint = await backupFingerprint(
      target.database,
      mediaRoot: target.mediaRoot,
    );
    await _store.saveRecord(
      profile,
      BackupProtectionRecord(
        savedAt: _clock().toUtc(),
        uri: uri,
        displayName: result.displayName ?? '',
        fingerprint: fingerprint,
        onDevice: folder?.onDevice ?? false,
      ),
    );
  }

  /// Invitation once per stale fingerprint. Null when nothing to say.
  Future<String?> invitation(List<BackupProfileStatus> statuses) async {
    final pending = [
      for (final status in statuses)
        if (status.protection.needsBackup) status,
    ];
    if (pending.isEmpty) return null;
    final due = <BackupProfileStatus>[];
    for (final status in pending) {
      final profile = status.target.profile;
      if (profile == null) continue;
      final invited = await _store.invitedFingerprint(profile);
      if (invited == status.fingerprint) continue;
      due.add(status);
    }
    if (due.isEmpty) return null;
    for (final status in due) {
      final profile = status.target.profile;
      if (profile != null) {
        await _store.markInvited(profile, status.fingerprint);
      }
    }
    return AppStrings.backupInvite;
  }
}
