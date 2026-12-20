import 'package:uuid/uuid.dart';

const Uuid _uuid = Uuid();

/// Fixed namespace used only to derive stable ids for rows created before
/// records switched from integer primary keys to UUIDs.
const String _legacyNamespace = '6d2c4e1a-9f3b-4a7c-8e5d-1b2a3c4d5e6f';

/// Time-ordered UUIDv7 id for a new persisted record.
///
/// v7 keeps the creation time in the leading bits, so primary-key indexes stay
/// sensible and future multi-device sync can merge by id order.
String newRecordId() => _uuid.v7();

/// Deterministic UUIDv5 for a record that had an integer id before schema v3.
///
/// The database migration and the SharedPreferences migration derive the same
/// value from `(table, oldId)`, which keeps cross-references (subtask subject
/// ids, reminder subject ids, session logs) intact without sharing a runtime
/// map.
String legacyRecordId(String table, int oldId) =>
    _uuid.v5(_legacyNamespace, 'mero_focus/$table/$oldId');
