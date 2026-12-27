// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recovery_dao.dart';

// ignore_for_file: type=lint
mixin _$RecoveryDaoMixin on DatabaseAccessor<AppDatabase> {
  $AppProfilesTable get appProfiles => attachedDatabase.appProfiles;
  $SleepRecordsTable get sleepRecords => attachedDatabase.sleepRecords;
  $RecoveryRecordsTable get recoveryRecords => attachedDatabase.recoveryRecords;
  RecoveryDaoManager get managers => RecoveryDaoManager(this);
}

class RecoveryDaoManager {
  final _$RecoveryDaoMixin _db;
  RecoveryDaoManager(this._db);
  $$AppProfilesTableTableManager get appProfiles =>
      $$AppProfilesTableTableManager(_db.attachedDatabase, _db.appProfiles);
  $$SleepRecordsTableTableManager get sleepRecords =>
      $$SleepRecordsTableTableManager(_db.attachedDatabase, _db.sleepRecords);
  $$RecoveryRecordsTableTableManager get recoveryRecords =>
      $$RecoveryRecordsTableTableManager(
        _db.attachedDatabase,
        _db.recoveryRecords,
      );
}
