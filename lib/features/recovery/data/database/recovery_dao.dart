import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/uuid.dart';

part 'recovery_dao.g.dart';

@DriftAccessor(tables: [AppProfiles, SleepRecords, RecoveryRecords])
class RecoveryDao extends DatabaseAccessor<AppDatabase>
    with _$RecoveryDaoMixin {
  RecoveryDao(super.db);

  Future<int> createSleepRecord(SleepRecordsCompanion record) =>
      transaction(() async {
        _validateOptionalId(record.id);
        _validateDate(record.sleepDate.value);
        await _requireProfile(record.profileId.value);
        return into(sleepRecords).insert(record);
      });

  Future<SleepRecord?> getSleepRecord(String id) => (select(
    sleepRecords,
  )..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<List<SleepRecord>> getSleepRecordsForProfile(String profileId) =>
      (select(sleepRecords)
            ..where(
              (row) => row.profileId.equals(profileId) & row.deletedAt.isNull(),
            )
            ..orderBy([
              (row) => OrderingTerm.desc(row.sleepDate),
              (row) => OrderingTerm.desc(row.startedAt),
            ]))
          .get();

  Future<bool> updateSleepRecord(SleepRecord record) => transaction(() async {
    requireCanonicalUuidV4(record.id, 'id');
    _validateDate(record.sleepDate);
    final previous = await (select(
      sleepRecords,
    )..where((row) => row.id.equals(record.id))).getSingleOrNull();
    if (previous == null) return false;
    _requireTimestampNotBefore(record.updatedAt, previous.updatedAt);
    await _requireProfile(record.profileId);
    return update(sleepRecords).replace(record);
  });

  Future<int> softDeleteSleepRecord(String id, int deletedAt) =>
      transaction(() async {
        requireCanonicalUuidV4(id, 'id');
        final record =
            await (select(sleepRecords)
                  ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
                .getSingleOrNull();
        if (record == null) return 0;
        _requireTimestampNotBefore(deletedAt, record.updatedAt);
        return (update(sleepRecords)..where((row) => row.id.equals(id))).write(
          SleepRecordsCompanion(
            updatedAt: Value(deletedAt),
            deletedAt: Value(deletedAt),
          ),
        );
      });

  Future<int> restoreSleepRecord(String id, int updatedAt) => transaction(
    () async {
      requireCanonicalUuidV4(id, 'id');
      final record =
          await (select(sleepRecords)
                ..where((row) => row.id.equals(id) & row.deletedAt.isNotNull()))
              .getSingleOrNull();
      if (record == null) return 0;
      _requireTimestampNotBefore(updatedAt, record.updatedAt);
      await _requireProfile(record.profileId);
      return (update(sleepRecords)..where((row) => row.id.equals(id))).write(
        SleepRecordsCompanion(
          updatedAt: Value(updatedAt),
          deletedAt: const Value(null),
        ),
      );
    },
  );

  Future<int> createRecoveryRecord(RecoveryRecordsCompanion record) =>
      transaction(() async {
        _validateOptionalId(record.id);
        await _requireProfile(record.profileId.value);
        return into(recoveryRecords).insert(record);
      });

  Future<RecoveryRecord?> getRecoveryRecord(String id) => (select(
    recoveryRecords,
  )..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<List<RecoveryRecord>> getRecoveryRecordsForProfile(String profileId) =>
      (select(recoveryRecords)
            ..where(
              (row) => row.profileId.equals(profileId) & row.deletedAt.isNull(),
            )
            ..orderBy([
              (row) => OrderingTerm.desc(row.recordedAt),
              (row) => OrderingTerm.desc(row.createdAt),
            ]))
          .get();

  Future<bool> updateRecoveryRecord(RecoveryRecord record) =>
      transaction(() async {
        requireCanonicalUuidV4(record.id, 'id');
        final previous = await (select(
          recoveryRecords,
        )..where((row) => row.id.equals(record.id))).getSingleOrNull();
        if (previous == null) return false;
        _requireTimestampNotBefore(record.updatedAt, previous.updatedAt);
        await _requireProfile(record.profileId);
        return update(recoveryRecords).replace(record);
      });

  Future<int> softDeleteRecoveryRecord(String id, int deletedAt) => transaction(
    () async {
      requireCanonicalUuidV4(id, 'id');
      final record =
          await (select(recoveryRecords)
                ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
              .getSingleOrNull();
      if (record == null) return 0;
      _requireTimestampNotBefore(deletedAt, record.updatedAt);
      return (update(recoveryRecords)..where((row) => row.id.equals(id))).write(
        RecoveryRecordsCompanion(
          updatedAt: Value(deletedAt),
          deletedAt: Value(deletedAt),
        ),
      );
    },
  );

  Future<int> restoreRecoveryRecord(String id, int updatedAt) => transaction(
    () async {
      requireCanonicalUuidV4(id, 'id');
      final record =
          await (select(recoveryRecords)
                ..where((row) => row.id.equals(id) & row.deletedAt.isNotNull()))
              .getSingleOrNull();
      if (record == null) return 0;
      _requireTimestampNotBefore(updatedAt, record.updatedAt);
      await _requireProfile(record.profileId);
      return (update(recoveryRecords)..where((row) => row.id.equals(id))).write(
        RecoveryRecordsCompanion(
          updatedAt: Value(updatedAt),
          deletedAt: const Value(null),
        ),
      );
    },
  );

  Future<void> _requireProfile(String id) async {
    final profile = await (select(
      appProfiles,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    if (profile == null) throw StateError('Profile $id does not exist.');
  }
}

void _validateOptionalId(Value<String> id) {
  if (id.present) requireCanonicalUuidV4(id.value, 'id');
}

void _validateDate(String value) {
  if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
    throw ArgumentError.value(value, 'date', 'Must use YYYY-MM-DD.');
  }
  final parts = value.split('-').map(int.parse).toList();
  final date = DateTime(parts[0], parts[1], parts[2]);
  if (date.year != parts[0] || date.month != parts[1] || date.day != parts[2]) {
    throw ArgumentError.value(value, 'date', 'Must be a valid calendar date.');
  }
}

void _requireTimestampNotBefore(int timestamp, int previous) {
  if (timestamp < previous) {
    throw ArgumentError.value(
      timestamp,
      'timestamp',
      'Must not precede $previous.',
    );
  }
}
