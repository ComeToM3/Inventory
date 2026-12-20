import '../core/backup/backup_contract.dart';
import '../core/backup/backup_file_name.dart';
import 'android_document_store.dart';
import 'backup_protection_store.dart';

/// Dedicated backup folder: persist, list, unique names, availability.
class BackupFolderService {
  BackupFolderService({
    BackupProtectionStore? store,
    AndroidDocumentStore? documents,
  }) : _store = store ?? BackupProtectionStore(),
       _documents = documents ?? AndroidDocumentStore();

  final BackupProtectionStore _store;
  final AndroidDocumentStore _documents;

  static const preferredLabel = 'Documents/Inventory/Sauvegardes';

  Future<BackupFolder?> current() async {
    final stored = await _store.folder();
    if (stored == null) return null;
    final described = await _documents.describeBackupFolder(
      uri: stored.uri,
      folderUri: stored.folderUri,
    );
    if (described == null || described['accessible'] != true) {
      return BackupFolder(
        uri: stored.uri,
        folderUri: stored.folderUri,
        label: stored.label,
        onDevice: stored.onDevice,
      );
    }
    final folder = _fromMap(described);
    await _store.saveFolder(folder);
    return folder;
  }

  Future<bool> accessible(BackupFolder folder) async {
    final described = await _documents.describeBackupFolder(
      uri: folder.uri,
      folderUri: folder.folderUri,
    );
    return described?['accessible'] == true;
  }

  /// Lets the user pick or change the folder. Null when cancelled.
  Future<BackupFolder?> choose() async {
    final picked = await _documents.pickBackupFolder();
    if (picked == null) return null;
    final folder = _fromMap(picked);
    await _store.saveFolder(folder);
    return folder;
  }

  Future<List<String>> names(BackupFolder folder) =>
      _documents.listBackupFolder(uri: folder.uri, folderUri: folder.folderUri);

  Future<String> uniqueName({
    required BackupFolder folder,
    required DateTime when,
    required String profileLabel,
  }) async {
    return BackupFileName.unique(
      when: when,
      profileLabel: profileLabel,
      existingNames: await names(folder),
    );
  }

  Future<String> createFile(BackupFolder folder, String name) =>
      _documents.createBackupInFolder(
        uri: folder.uri,
        folderUri: folder.folderUri,
        name: name,
        mimeType: backupMimeType,
      );

  Future<bool> fileAvailable(String uri) => _documents.documentAvailable(uri);

  Future<bool> open(BackupFolder folder) =>
      _documents.openBackupFolder(folder.folderUri);

  BackupFolder _fromMap(Map<String, Object?> map) {
    final uri = '${map['uri'] ?? ''}';
    final folderUri = '${map['folderUri'] ?? uri}';
    return BackupFolder(
      uri: uri,
      folderUri: folderUri,
      label: '${map['label'] ?? preferredLabel}',
      onDevice: map['onDevice'] == true,
    );
  }
}
