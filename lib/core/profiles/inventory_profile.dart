import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../environment/environment_catalog.dart';

/// The two fixed, independent inventories of the application (ENV-01).
///
/// Each profile owns its own SQLite base and media files under its own
/// storage root; nothing is shared between them except the application.
/// [storageValue] is persisted (registry, native reminder keys): never
/// rename it.
enum InventoryProfile {
  domestic('domestic', UsageContext.personal),
  business('business', UsageContext.business);

  const InventoryProfile(this.storageValue, this.usageContext);

  final String storageValue;

  /// Orientation given to the profile's base structures (ENV-02).
  final UsageContext usageContext;

  static InventoryProfile? tryParse(String raw) {
    for (final value in values) {
      if (value.storageValue == raw) return value;
    }
    return null;
  }
}

/// Storage roots per profile.
///
/// Domestique keeps the application support directory itself, so an
/// inventory created before profiles is the Domestique inventory without
/// any file being moved. Entreprise lives under `profiles/business/`.
/// The native reminder bridge resolves the same paths
/// (`ReminderSqliteBridge.resolve`): keep both in step.
abstract final class ProfileStorage {
  static const databaseName = 'inventory';
  static const databaseFileName = '$databaseName.sqlite';
  static const _profilesDirName = 'profiles';

  static Future<Directory> Function() _supportDirectory =
      getApplicationSupportDirectory;

  static InventoryProfile _active = InventoryProfile.domestic;

  /// Profile whose media files the media stores and backups address.
  static InventoryProfile get active => _active;

  static void activate(InventoryProfile profile) => _active = profile;

  static Future<Directory> supportDirectory() => _supportDirectory();

  static Future<Directory> rootFor(
    InventoryProfile profile, {
    bool create = false,
  }) async {
    final support = await _supportDirectory();
    final dir = switch (profile) {
      InventoryProfile.domestic => support,
      _ => Directory(
        p.join(support.path, _profilesDirName, profile.storageValue),
      ),
    };
    if (create && !await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Root of the active profile (created on demand).
  static Future<Directory> activeRoot() => rootFor(_active, create: true);

  static Future<File> databaseFile(InventoryProfile profile) async =>
      File(p.join((await rootFor(profile)).path, databaseFileName));

  @visibleForTesting
  static void overrideSupportDirectory(Future<Directory> Function()? resolve) {
    _supportDirectory = resolve ?? getApplicationSupportDirectory;
    _active = InventoryProfile.domestic;
  }
}
