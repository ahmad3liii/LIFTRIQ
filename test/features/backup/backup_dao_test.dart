import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:liftriq/core/database/app_database.dart';
import 'package:liftriq/core/database/uuid.dart';
import 'package:liftriq/features/backup/data/database/backup_dao.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase database;
  late String profileId;

  setUp(() async {
    database = AppDatabase.forTesting();
    await database.initialize();
    await database.profileDao.insertProfile(
      AppProfilesCompanion.insert(
        singletonKey: 1,
        displayName: 'LIFTRIQ User',
        preferredLanguage: 'en',
        preferredWeightUnit: 'kg',
        preferredDistanceUnit: 'km',
        createdAt: 1,
        updatedAt: 1,
      ),
    );
    profileId = (await database.profileDao.getCanonicalProfile())!.id;
  });

  tearDown(() => database.close());

  test(
    'backup operations support lifecycle, history and path validation',
    () async {
      final operationId = newUuidV4();
      await database.backupDao.createOperation(
        BackupOperationsCompanion.insert(
          id: Value(operationId),
          profileId: profileId,
          operationType: 'export',
          mode: const Value('replace'),
          status: 'completed',
          archiveRelativePath: const Value('backups/liftriq.zip'),
          manifestHash: const Value('manifest-hash'),
          schemaVersion: 10,
          appVersion: '1.0.0+1',
          exportedAt: const Value(50),
          startedAt: 40,
          completedAt: const Value(50),
          summaryJson: const Value('{"exported":1}'),
          createdAt: 40,
          updatedAt: 40,
        ),
      );
      expect(
        (await database.backupDao.getOperation(
          operationId,
        ))!.archiveRelativePath,
        'backups/liftriq.zip',
      );
      expect(
        (await database.backupDao.getOperationsForProfile(profileId)).single.id,
        operationId,
      );

      expect(
        await database.backupDao.updateOperation(
          (await database.backupDao.getOperation(
            operationId,
          ))!.copyWith(status: 'verified', updatedAt: 60),
        ),
        isTrue,
      );
      expect(await database.backupDao.softDeleteOperation(operationId, 70), 1);
      expect(
        await database.backupDao.getOperationsForProfile(profileId),
        isEmpty,
      );
      expect(await database.backupDao.restoreOperation(operationId, 80), 1);

      await expectLater(
        database.backupDao.createOperation(
          BackupOperationsCompanion.insert(
            profileId: profileId,
            operationType: 'import',
            status: 'started',
            archiveRelativePath: const Value('../outside.zip'),
            schemaVersion: 10,
            appVersion: '1.0.0+1',
            startedAt: 90,
            createdAt: 90,
            updatedAt: 90,
          ),
        ),
        throwsA(isA<ArgumentError>()),
      );
    },
  );

  test(
    'import conflicts preserve complete candidates and partial uniqueness',
    () async {
      final operationId = await _createOperation(database, profileId);
      final entityId = newUuidV4();
      await database.backupDao.stageConflict(
        operationId: operationId,
        entityType: 'body_measurements',
        entityId: entityId,
        candidateSource: 'local',
        candidatePayloadJson:
            '{"id":"$entityId","profileId":"$profileId","weightKg":72}',
        payloadHash: 'local-payload-hash',
        localResolutionStatus: 'pending',
        liveRecordUpdatedAt: 100,
        createdAt: 100,
        updatedAt: 100,
      );
      await database.backupDao.stageConflict(
        operationId: operationId,
        entityType: 'body_measurements',
        entityId: entityId,
        candidateSource: 'imported',
        candidatePayloadJson:
            '{"id":"$entityId","profileId":"imported-profile","weightKg":75}',
        payloadHash: 'imported-payload-hash',
        localResolutionStatus: 'pending',
        liveRecordUpdatedAt: 100,
        createdAt: 100,
        updatedAt: 100,
      );
      final conflicts = await database.backupDao.getConflictsForOperation(
        operationId,
      );
      expect(conflicts, hasLength(2));
      expect(
        conflicts.map((conflict) => conflict.candidateSource),
        containsAll(['local', 'imported']),
      );
      expect(
        conflicts
            .firstWhere((conflict) => conflict.candidateSource == 'imported')
            .candidatePayloadJson,
        contains('imported-profile'),
      );
      expect(
        conflicts
            .firstWhere((conflict) => conflict.candidateSource == 'imported')
            .tombstoneDeletedAt,
        isNull,
      );

      final importedConflict = conflicts.firstWhere(
        (conflict) => conflict.candidateSource == 'imported',
      );
      await expectLater(
        database.backupDao.stageConflict(
          operationId: operationId,
          entityType: 'body_measurements',
          entityId: entityId,
          candidateSource: 'imported',
          candidatePayloadJson:
              '{"id":"$entityId","profileId":"imported-profile","weightKg":75}',
          payloadHash: 'imported-payload-hash',
          localResolutionStatus: 'pending',
          createdAt: 101,
          updatedAt: 101,
        ),
        throwsA(anything),
      );

      expect(
        await database.backupDao.softDeleteConflict(importedConflict.id, 110),
        1,
      );
      await database.backupDao.stageConflict(
        operationId: operationId,
        entityType: 'body_measurements',
        entityId: entityId,
        candidateSource: 'imported',
        candidatePayloadJson:
            '{"id":"$entityId","profileId":"imported-profile","weightKg":75}',
        payloadHash: 'imported-payload-hash',
        localResolutionStatus: 'pending',
        createdAt: 111,
        updatedAt: 111,
      );
      final replacementConflict =
          (await database.backupDao.getConflictsForOperation(
            operationId,
          )).firstWhere(
            (conflict) =>
                conflict.candidateSource == 'imported' &&
                conflict.deletedAt == null &&
                conflict.id != importedConflict.id,
          );
      await database.backupDao.softDeleteConflict(replacementConflict.id, 115);
      expect(
        await database.backupDao.restoreConflict(importedConflict.id, 120),
        1,
      );
    },
  );

  test(
    'merge decisions cover UUID, payload, timestamp and tombstone rules',
    () {
      final dao = database.backupDao;
      expect(
        dao.decideMerge(
          localPayloadJson: null,
          importedPayloadJson: '{"name":"Imported"}',
        ),
        BackupMergeDecision.uuidOnlyImported,
      );
      expect(
        dao.decideMerge(
          localPayloadJson: '{"name":"Local"}',
          importedPayloadJson: null,
        ),
        BackupMergeDecision.uuidOnlyLocal,
      );
      expect(
        dao.decideMerge(
          localPayloadJson: '{"name":"Same","value":1}',
          importedPayloadJson: '{"value":1,"name":"Same"}',
          localUpdatedAt: 100,
          importedUpdatedAt: 100,
          exportTimestamp: 999,
        ),
        BackupMergeDecision.identicalPayload,
      );
      expect(
        dao.decideMerge(
          localPayloadJson: '{"value":"local"}',
          importedPayloadJson: '{"value":"imported"}',
          localUpdatedAt: 200,
          importedUpdatedAt: 100,
        ),
        BackupMergeDecision.keepLocal,
      );
      expect(
        dao.decideMerge(
          localPayloadJson: '{"value":"local"}',
          importedPayloadJson: '{"value":"imported"}',
          localUpdatedAt: 100,
          importedUpdatedAt: 200,
          exportTimestamp: 1,
        ),
        BackupMergeDecision.keepImported,
      );
      expect(
        dao.decideMerge(
          localPayloadJson: '{"value":"local"}',
          importedPayloadJson: '{"value":"imported"}',
          localUpdatedAt: 300,
          importedUpdatedAt: 300,
          exportTimestamp: 999,
        ),
        BackupMergeDecision.conflict,
      );

      expect(
        dao.decideMerge(
          localPayloadJson: '{"deleted":true}',
          importedPayloadJson: '{"deleted":true}',
          localDeletedAt: 400,
          importedDeletedAt: 300,
        ),
        BackupMergeDecision.keepLocalTombstone,
      );
      expect(
        dao.decideMerge(
          localPayloadJson: '{"deleted":true}',
          importedPayloadJson: '{"deleted":false}',
          localDeletedAt: 500,
          importedUpdatedAt: 600,
        ),
        BackupMergeDecision.keepImported,
      );
      expect(
        dao.decideMerge(
          localPayloadJson: '{"value":"local"}',
          importedPayloadJson: '{"value":"imported"}',
          localDeletedAt: 700,
          importedUpdatedAt: 700,
        ),
        BackupMergeDecision.conflict,
      );

      expect(
        dao.decideMerge(
          localPayloadJson: '{"value":"local"}',
          importedPayloadJson: '{"value":"imported"}',
          localUpdatedAt: 500,
          importedUpdatedAt: 500,
          exportTimestamp: 100,
        ),
        dao.decideMerge(
          localPayloadJson: '{"value":"local"}',
          importedPayloadJson: '{"value":"imported"}',
          localUpdatedAt: 500,
          importedUpdatedAt: 500,
          exportTimestamp: 900,
        ),
      );
    },
  );

  test('canonical profile mapping rewrites profile references', () {
    final importedProfileId = newUuidV4();
    final canonicalProfileId = profileId;
    final rewritten = database.backupDao.rewriteImportedProfilePayload(
      payloadJson:
          '{"profileId":"$importedProfileId","nested":{"profile_id":"$importedProfileId"},"name":"User"}',
      importedProfileId: importedProfileId,
      canonicalProfileId: canonicalProfileId,
    );
    expect(rewritten, contains('"profileId":"$canonicalProfileId"'));
    expect(rewritten, contains('"profile_id":"$canonicalProfileId"'));
  });

  test('canonical payloads exclude volatile timestamps recursively', () {
    final dao = database.backupDao;
    final withDifferentTimestamps = dao.canonicalPayloadJson(
      '{"id":"entity","created_at":100,"updated_at":200,"deleted_at":null,"name":"Bench press"}',
    );
    final withOtherTimestamps = dao.canonicalPayloadJson(
      '{"deletedAt":300,"updatedAt":400,"createdAt":500,"name":"Bench press","id":"entity"}',
    );
    expect(withDifferentTimestamps, withOtherTimestamps);

    final differentContent = dao.canonicalPayloadJson(
      '{"id":"entity","updated_at":200,"name":"Incline press"}',
    );
    expect(differentContent, isNot(withDifferentTimestamps));

    final nestedWithoutTimestamps = dao.canonicalPayloadJson(
      '{"id":"entity","nested":{"created_at":10,"updated_at":20,"deleted_at":30,"value":"keep"}}',
    );
    final nestedWithDifferentTimestamps = dao.canonicalPayloadJson(
      '{"nested":{"value":"keep","deleted_at":300,"updated_at":400,"created_at":500},"id":"entity"}',
    );
    expect(nestedWithoutTimestamps, nestedWithDifferentTimestamps);

    final nestedDifferentContent = dao.canonicalPayloadJson(
      '{"id":"entity","nested":{"updated_at":20,"value":"change"}}',
    );
    expect(nestedWithDifferentTimestamps, isNot(nestedDifferentContent));
  });

  test('invalid conflict references and traversal paths roll back', () async {
    final operationId = await _createOperation(database, profileId);
    await expectLater(
      database.backupDao.stageConflict(
        operationId: newUuidV4(),
        entityType: 'body_measurements',
        entityId: newUuidV4(),
        candidateSource: 'imported',
        candidatePayloadJson: '{"value":1}',
        payloadHash: 'payload',
        localResolutionStatus: 'pending',
        createdAt: 100,
        updatedAt: 100,
      ),
      throwsA(isA<StateError>()),
    );
    await expectLater(
      database.backupDao.createSnapshot(
        RecoverySnapshotsCompanion.insert(
          operationId: operationId,
          databaseRelativePath: '../snapshot.db',
          verified: 0,
          createdAt: 100,
          updatedAt: 100,
        ),
      ),
      throwsA(isA<ArgumentError>()),
    );
  });

  test(
    'recovery snapshots support creation, verification and restoration',
    () async {
      final operationId = await _createOperation(database, profileId);
      final snapshotId = newUuidV4();
      await database.backupDao.createSnapshot(
        RecoverySnapshotsCompanion.insert(
          id: Value(snapshotId),
          operationId: operationId,
          databaseRelativePath: 'backups/recovery/liftriq.sqlite',
          mediaManifestHash: const Value('media-manifest-hash'),
          verified: 0,
          createdAt: 100,
          updatedAt: 100,
        ),
      );
      expect((await database.backupDao.getSnapshot(snapshotId))!.verified, 0);
      expect(await database.backupDao.verifySnapshot(snapshotId, 110), 1);
      expect((await database.backupDao.getSnapshot(snapshotId))!.verified, 1);
      expect(await database.backupDao.softDeleteSnapshot(snapshotId, 120), 1);
      expect(
        await database.backupDao.getSnapshotsForOperation(operationId),
        isEmpty,
      );
      expect(await database.backupDao.restoreSnapshot(snapshotId, 130), 1);
    },
  );
}

Future<String> _createOperation(AppDatabase database, String profileId) async {
  final id = newUuidV4();
  await database.backupDao.createOperation(
    BackupOperationsCompanion.insert(
      id: Value(id),
      profileId: profileId,
      operationType: 'import',
      mode: const Value('merge'),
      status: 'started',
      schemaVersion: 10,
      appVersion: '1.0.0+1',
      startedAt: 10,
      createdAt: 10,
      updatedAt: 10,
    ),
  );
  return id;
}
