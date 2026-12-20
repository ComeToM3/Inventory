import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'inventory_profile.dart';

enum ProfileRegistryStatus {
  /// No registry file: first use, or an install that predates profiles.
  absent,
  valid,

  /// A registry file exists but cannot be trusted. Nothing is created
  /// from it: the user chooses among the bases actually present.
  unreadable,
}

class ProfileRegistryState {
  const ProfileRegistryState._(this.status, this.active, this.created);

  const ProfileRegistryState.absent()
    : this._(ProfileRegistryStatus.absent, null, const {});

  const ProfileRegistryState.unreadable()
    : this._(ProfileRegistryStatus.unreadable, null, const {});

  const ProfileRegistryState.valid(
    InventoryProfile active,
    Set<InventoryProfile> created,
  ) : this._(ProfileRegistryStatus.valid, active, created);

  final ProfileRegistryStatus status;
  final InventoryProfile? active;
  final Set<InventoryProfile> created;
}

/// Device-level record of the created profiles and of the active one.
///
/// Stored outside every profile base (`profiles.json` in the support
/// directory) so that no inventory carries the other's existence, and so
/// that backups — which are profile content — never include it.
class ProfileRegistry {
  ProfileRegistry();

  static const fileName = 'profiles.json';
  static const _version = 1;

  Future<File> _file() async =>
      File(p.join((await ProfileStorage.supportDirectory()).path, fileName));

  Future<ProfileRegistryState> read() async {
    final file = await _file();
    if (!await file.exists()) return const ProfileRegistryState.absent();
    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map || decoded['version'] != _version) {
        return const ProfileRegistryState.unreadable();
      }
      final active = InventoryProfile.tryParse('${decoded['active']}');
      final rawCreated = decoded['created'];
      if (active == null || rawCreated is! List) {
        return const ProfileRegistryState.unreadable();
      }
      final created = <InventoryProfile>{};
      for (final raw in rawCreated) {
        final profile = InventoryProfile.tryParse('$raw');
        if (profile == null) return const ProfileRegistryState.unreadable();
        created.add(profile);
      }
      if (!created.contains(active)) {
        return const ProfileRegistryState.unreadable();
      }
      return ProfileRegistryState.valid(active, Set.unmodifiable(created));
    } on Exception {
      return const ProfileRegistryState.unreadable();
    }
  }

  /// Replaces the registry atomically (temporary file then rename).
  Future<void> write({
    required InventoryProfile active,
    required Set<InventoryProfile> created,
  }) async {
    assert(created.contains(active));
    final file = await _file();
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(
      jsonEncode({
        'version': _version,
        'active': active.storageValue,
        'created': [
          for (final profile in InventoryProfile.values)
            if (created.contains(profile)) profile.storageValue,
        ],
      }),
      flush: true,
    );
    await temp.rename(file.path);
  }

  /// Profiles whose base file is present on the device.
  Future<Set<InventoryProfile>> existingBases() async => {
    for (final profile in InventoryProfile.values)
      if (await (await ProfileStorage.databaseFile(profile)).exists()) profile,
  };
}
