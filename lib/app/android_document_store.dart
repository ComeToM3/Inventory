import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../core/backup/backup_contract.dart';

/// Thin SAF bridge: create a document URI, write bytes, optionally re-read.
class AndroidDocumentStore {
  AndroidDocumentStore({MethodChannel? channel})
    : _channel =
          channel ??
          const MethodChannel('io.github.cometom3.inventory/documents');

  final MethodChannel _channel;

  Future<String?> createDocument({
    required String suggestedName,
    required String mimeType,
  }) async {
    try {
      final uri = await _channel.invokeMethod<String>('createDocument', {
        'suggestedName': suggestedName,
        'mimeType': mimeType,
      });
      return uri;
    } on PlatformException {
      throw const BackupException(BackupErrorCode.destinationUnavailable);
    }
  }

  /// Opens an existing document; returns null when the user cancels.
  Future<String?> openDocument({required List<String> mimeTypes}) async {
    try {
      final uri = await _channel.invokeMethod<String>('openDocument', {
        'mimeTypes': mimeTypes,
      });
      return uri;
    } on PlatformException {
      throw const BackupException(BackupErrorCode.sourceUnavailable);
    }
  }

  /// Reads a document with a hard size limit matching the backup contract.
  Future<List<int>> readDocumentLimited(
    String uri, {
    int maxBytes = backupMaxFileBytes,
  }) async {
    try {
      final result = await _channel.invokeMethod<dynamic>(
        'readDocumentLimited',
        {'uri': uri, 'maxBytes': maxBytes},
      );
      if (result is Uint8List) return result;
      if (result is List) return List<int>.from(result);
      throw const BackupException(BackupErrorCode.sourceUnavailable);
    } on PlatformException catch (error) {
      if (error.code == 'TOO_LARGE') {
        throw const BackupException(BackupErrorCode.limitExceeded);
      }
      if (error.code == 'UNREADABLE') {
        throw const BackupException(BackupErrorCode.sourceUnavailable);
      }
      throw const BackupException(BackupErrorCode.sourceUnavailable);
    }
  }

  /// Streams a SAF document into a private temp file; returns the absolute path.
  Future<String> copyDocumentToTemp(
    String uri, {
    int maxBytes = backupMaxFileBytes,
  }) async {
    try {
      final directory = await getTemporaryDirectory();
      final path = p.join(
        directory.path,
        'inventory_import_${DateTime.now().microsecondsSinceEpoch}.$backupFileExtension',
      );
      final result = await _channel.invokeMethod<String>('copyDocumentToPath', {
        'uri': uri,
        'path': path,
        'maxBytes': maxBytes,
      });
      if (result == null || result.isEmpty) {
        throw const BackupException(BackupErrorCode.sourceUnavailable);
      }
      return result;
    } on PlatformException catch (error) {
      if (error.code == 'TOO_LARGE') {
        throw const BackupException(BackupErrorCode.limitExceeded);
      }
      throw const BackupException(BackupErrorCode.sourceUnavailable);
    }
  }

  Future<void> writeDocument({
    required String uri,
    required List<int> bytes,
  }) async {
    try {
      await _channel.invokeMethod<void>('writeDocument', {
        'uri': uri,
        'bytes': Uint8List.fromList(bytes),
      });
    } on PlatformException {
      throw const BackupException(BackupErrorCode.writeFailed);
    }
  }

  /// Streams a local file to the SAF destination without a Dart byte copy.
  Future<void> writeDocumentFromPath({
    required String uri,
    required String path,
  }) async {
    try {
      await _channel.invokeMethod<void>('writeDocumentFromPath', {
        'uri': uri,
        'path': path,
      });
    } on PlatformException {
      throw const BackupException(BackupErrorCode.writeFailed);
    }
  }

  /// Asks the user for a persistable backup folder. Null when cancelled.
  Future<Map<String, Object?>?> pickBackupFolder() async {
    try {
      final result = await _channel.invokeMethod<dynamic>('pickBackupFolder');
      return _asMap(result);
    } on PlatformException {
      throw const BackupException(BackupErrorCode.destinationUnavailable);
    }
  }

  Future<Map<String, Object?>?> describeBackupFolder({
    required String uri,
    String? folderUri,
  }) async {
    try {
      final result = await _channel.invokeMethod<dynamic>(
        'describeBackupFolder',
        {'uri': uri, 'folderUri': folderUri},
      );
      return _asMap(result);
    } on PlatformException {
      return null;
    }
  }

  Future<List<String>> listBackupFolder({
    required String uri,
    required String folderUri,
  }) async {
    try {
      final result = await _channel.invokeMethod<dynamic>('listBackupFolder', {
        'uri': uri,
        'folderUri': folderUri,
      });
      if (result is List) return [for (final name in result) '$name'];
      return const [];
    } on PlatformException {
      throw const BackupException(BackupErrorCode.destinationUnavailable);
    }
  }

  Future<String> createBackupInFolder({
    required String uri,
    required String folderUri,
    required String name,
    required String mimeType,
  }) async {
    try {
      final created = await _channel.invokeMethod<String>(
        'createBackupInFolder',
        {
          'uri': uri,
          'folderUri': folderUri,
          'name': name,
          'mimeType': mimeType,
        },
      );
      if (created == null || created.isEmpty) {
        throw const BackupException(BackupErrorCode.writeFailed);
      }
      return created;
    } on PlatformException {
      throw const BackupException(BackupErrorCode.writeFailed);
    }
  }

  Future<bool> documentAvailable(String uri) async {
    try {
      return await _channel.invokeMethod<bool>('documentAvailable', {
            'uri': uri,
          }) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> openBackupFolder(String folderUri) async {
    try {
      return await _channel.invokeMethod<bool>('openBackupFolder', {
            'folderUri': folderUri,
          }) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Map<String, Object?>? _asMap(Object? result) {
    if (result is! Map) return null;
    return {for (final entry in result.entries) '${entry.key}': entry.value};
  }

  /// Returns null when the provider refuses or cannot reopen the document.
  Future<List<int>?> readDocument(String uri) async {
    try {
      final result = await _channel.invokeMethod<dynamic>('readDocument', {
        'uri': uri,
      });
      if (result == null) return null;
      if (result is Uint8List) return result;
      if (result is List) return List<int>.from(result);
      return null;
    } on PlatformException catch (error) {
      if (error.code == 'UNREADABLE') return null;
      throw const BackupException(BackupErrorCode.verificationFailed);
    }
  }
}
