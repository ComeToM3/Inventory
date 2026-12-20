import '../profiles/inventory_profile.dart';

/// Identity of a reminder outside its profile base: OS alarms, the native
/// schedule store, notifications, interventions and launch intents.
///
/// Both profiles may hold the same reminder id (one backup restored in
/// each), so the native side always sees `<profileId>:<reminderId>`. A key
/// without prefix was armed before profiles and belongs to Domestique,
/// whose base is the pre-profile one. Must match `ReminderSqliteBridge`.
abstract final class ReminderNativeKey {
  static const _separator = ':';

  static final legacyProfileId = InventoryProfile.domestic.storageValue;

  static String scoped(String profileId, String reminderId) =>
      '$profileId$_separator$reminderId';

  /// [profileId] is null for an unscoped key (legacy or technical id).
  static ({String? profileId, String reminderId}) parse(String key) {
    final index = key.indexOf(_separator);
    if (index < 0) return (profileId: null, reminderId: key);
    return (
      profileId: key.substring(0, index),
      reminderId: key.substring(index + 1),
    );
  }

  static final _uuid = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  /// Unscoped business reminder armed before profiles (not a trial or
  /// demonstration entry, whose ids are not UUIDs).
  static bool isLegacyBusinessKey(String key) =>
      !key.contains(_separator) && _uuid.hasMatch(key);
}
