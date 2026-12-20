/// Protection of one existing profile. A recorded export is never enough:
/// the file must still be readable.
enum BackupProtectionKind { none, current, stale, inaccessible }

class BackupProtectionRecord {
  const BackupProtectionRecord({
    required this.savedAt,
    required this.uri,
    required this.displayName,
    required this.fingerprint,
    required this.onDevice,
  });

  final DateTime savedAt;
  final String uri;
  final String displayName;
  final String fingerprint;

  /// True when the file is kept on this device's accessible storage.
  final bool onDevice;
}

class BackupProtectionStatus {
  const BackupProtectionStatus({
    required this.kind,
    this.record,
    this.fileAvailable = false,
  });

  final BackupProtectionKind kind;
  final BackupProtectionRecord? record;
  final bool fileAvailable;

  bool get needsBackup =>
      kind == BackupProtectionKind.none ||
      kind == BackupProtectionKind.stale ||
      kind == BackupProtectionKind.inaccessible;
}

BackupProtectionStatus evaluateBackupProtection({
  required BackupProtectionRecord? record,
  required bool fileAvailable,
  required String currentFingerprint,
}) {
  if (record == null) {
    return const BackupProtectionStatus(kind: BackupProtectionKind.none);
  }
  if (!fileAvailable) {
    return BackupProtectionStatus(
      kind: BackupProtectionKind.inaccessible,
      record: record,
    );
  }
  if (record.fingerprint != currentFingerprint) {
    return BackupProtectionStatus(
      kind: BackupProtectionKind.stale,
      record: record,
      fileAvailable: true,
    );
  }
  return BackupProtectionStatus(
    kind: BackupProtectionKind.current,
    record: record,
    fileAvailable: true,
  );
}
