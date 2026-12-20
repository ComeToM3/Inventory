import 'backup_contract.dart';

/// Short, recognisable backup file names (SAU-02). Technical metadata stays
/// inside the file.
abstract final class BackupFileName {
  static String suggested({required DateTime when, String? profileLabel}) {
    final day = _day(when);
    final profile = (profileLabel == null || profileLabel.isEmpty)
        ? 'Inventory'
        : 'Inventory-$profileLabel';
    return '$profile-$day.$backupFileExtension';
  }

  /// Next unused name for [when], without silent overwrite.
  static String unique({
    required DateTime when,
    required String profileLabel,
    required Iterable<String> existingNames,
  }) {
    final taken = existingNames.map((name) => name.toLowerCase()).toSet();
    final first = suggested(when: when, profileLabel: profileLabel);
    if (!taken.contains(first.toLowerCase())) return first;
    var index = 2;
    while (true) {
      final candidate = first.replaceFirst(
        '.$backupFileExtension',
        '-$index.$backupFileExtension',
      );
      if (!taken.contains(candidate.toLowerCase())) return candidate;
      index += 1;
    }
  }

  static String _day(DateTime when) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${when.year}-${two(when.month)}-${two(when.day)}';
  }
}
