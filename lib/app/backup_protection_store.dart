import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/backup/backup_protection.dart';
import '../core/profiles/inventory_profile.dart';

/// Device-local protection history. URIs stay on this device and are not
/// part of a profile backup.
class BackupProtectionStore {
  BackupProtectionStore({SharedPreferences? preferences})
    : _preferences = preferences;

  SharedPreferences? _preferences;

  static const folderUriKey = 'backup.folder.uri';
  static const folderDocumentKey = 'backup.folder.document';
  static const folderLabelKey = 'backup.folder.label';
  static const folderOnDeviceKey = 'backup.folder.on_device';

  Future<SharedPreferences> _prefs() async =>
      _preferences ??= await SharedPreferences.getInstance();

  Future<BackupFolder?> folder() async {
    final prefs = await _prefs();
    final uri = prefs.getString(folderUriKey);
    if (uri == null || uri.isEmpty) return null;
    return BackupFolder(
      uri: uri,
      folderUri: prefs.getString(folderDocumentKey) ?? uri,
      label: prefs.getString(folderLabelKey) ?? uri,
      onDevice: prefs.getBool(folderOnDeviceKey) ?? false,
    );
  }

  Future<void> saveFolder(BackupFolder folder) async {
    final prefs = await _prefs();
    await prefs.setString(folderUriKey, folder.uri);
    await prefs.setString(folderDocumentKey, folder.folderUri);
    await prefs.setString(folderLabelKey, folder.label);
    await prefs.setBool(folderOnDeviceKey, folder.onDevice);
  }

  Future<BackupProtectionRecord?> record(InventoryProfile profile) async {
    final prefs = await _prefs();
    final raw = prefs.getString(_recordKey(profile));
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw);
      if (map is! Map) return null;
      return BackupProtectionRecord(
        savedAt: DateTime.parse('${map['savedAt']}'),
        uri: '${map['uri']}',
        displayName: '${map['displayName']}',
        fingerprint: '${map['fingerprint']}',
        onDevice: map['onDevice'] == true,
      );
    } on Exception {
      return null;
    }
  }

  Future<void> saveRecord(
    InventoryProfile profile,
    BackupProtectionRecord record,
  ) async {
    final prefs = await _prefs();
    await prefs.setString(
      _recordKey(profile),
      jsonEncode({
        'savedAt': record.savedAt.toUtc().toIso8601String(),
        'uri': record.uri,
        'displayName': record.displayName,
        'fingerprint': record.fingerprint,
        'onDevice': record.onDevice,
      }),
    );
  }

  Future<String?> invitedFingerprint(InventoryProfile profile) async {
    final prefs = await _prefs();
    return prefs.getString(_inviteKey(profile));
  }

  Future<void> markInvited(InventoryProfile profile, String fingerprint) async {
    final prefs = await _prefs();
    await prefs.setString(_inviteKey(profile), fingerprint);
  }

  static String _recordKey(InventoryProfile profile) =>
      'backup.protection.${profile.storageValue}';

  static String _inviteKey(InventoryProfile profile) =>
      'backup.invite.${profile.storageValue}';
}

class BackupFolder {
  const BackupFolder({
    required this.uri,
    required this.folderUri,
    required this.label,
    required this.onDevice,
  });

  /// Persistable tree URI granted by the user.
  final String uri;

  /// Document URI of the folder that receives the files.
  final String folderUri;
  final String label;
  final bool onDevice;
}
