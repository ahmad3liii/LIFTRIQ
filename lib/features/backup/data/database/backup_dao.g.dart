// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_dao.dart';

// ignore_for_file: type=lint
mixin _$BackupDaoMixin on DatabaseAccessor<AppDatabase> {
  $AppProfilesTable get appProfiles => attachedDatabase.appProfiles;
  $BackupOperationsTable get backupOperations =>
      attachedDatabase.backupOperations;
  $ImportConflictsTable get importConflicts => attachedDatabase.importConflicts;
  $RecoverySnapshotsTable get recoverySnapshots =>
      attachedDatabase.recoverySnapshots;
  BackupDaoManager get managers => BackupDaoManager(this);
}

class BackupDaoManager {
  final _$BackupDaoMixin _db;
  BackupDaoManager(this._db);
  $$AppProfilesTableTableManager get appProfiles =>
      $$AppProfilesTableTableManager(_db.attachedDatabase, _db.appProfiles);
  $$BackupOperationsTableTableManager get backupOperations =>
      $$BackupOperationsTableTableManager(
        _db.attachedDatabase,
        _db.backupOperations,
      );
  $$ImportConflictsTableTableManager get importConflicts =>
      $$ImportConflictsTableTableManager(
        _db.attachedDatabase,
        _db.importConflicts,
      );
  $$RecoverySnapshotsTableTableManager get recoverySnapshots =>
      $$RecoverySnapshotsTableTableManager(
        _db.attachedDatabase,
        _db.recoverySnapshots,
      );
}
