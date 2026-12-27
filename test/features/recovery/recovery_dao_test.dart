import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:liftriq/core/database/app_database.dart';
import 'package:liftriq/core/database/uuid.dart';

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
    'sleep CRUD supports nullable fields, checks and history ordering',
    () async {
      final olderId = newUuidV4();
      final newerId = newUuidV4();
      await database.recoveryDao.createSleepRecord(
        SleepRecordsCompanion.insert(
          id: Value(olderId),
          profileId: profileId,
          sleepDate: '2026-01-09',
          startedAt: 100,
          createdAt: 10,
          updatedAt: 10,
        ),
      );
      var older = (await database.recoveryDao.getSleepRecord(olderId))!;
      expect(older.endedAt, isNull);
      expect(older.durationMs, isNull);
      expect(older.quality, isNull);
      expect(older.awakeCount, isNull);
      expect(older.notes, isNull);
      expect(
        await database.recoveryDao.updateSleepRecord(
          older.copyWith(
            endedAt: const Value(500),
            durationMs: const Value(400),
            quality: const Value(8),
            awakeCount: const Value(1),
            notes: const Value('Restful'),
            updatedAt: 20,
          ),
        ),
        isTrue,
      );

      await database.recoveryDao.createSleepRecord(
        SleepRecordsCompanion.insert(
          id: Value(newerId),
          profileId: profileId,
          sleepDate: '2026-01-10',
          startedAt: 200,
          quality: const Value(7),
          createdAt: 20,
          updatedAt: 20,
        ),
      );
      expect(
        (await database.recoveryDao.getSleepRecordsForProfile(
          profileId,
        )).map((row) => row.id),
        [newerId, olderId],
      );

      await expectLater(
        database.recoveryDao.createSleepRecord(
          SleepRecordsCompanion.insert(
            profileId: profileId,
            sleepDate: '2026-01-10',
            startedAt: 200,
            quality: const Value(11),
            createdAt: 21,
            updatedAt: 21,
          ),
        ),
        throwsA(anything),
      );
    },
  );

  test(
    'sleep uniqueness, date validation, profile ownership and restore',
    () async {
      await expectLater(
        database.recoveryDao.createSleepRecord(
          SleepRecordsCompanion.insert(
            profileId: profileId,
            sleepDate: '2026-2-01',
            startedAt: 100,
            createdAt: 10,
            updatedAt: 10,
          ),
        ),
        throwsA(isA<ArgumentError>()),
      );
      await expectLater(
        database.recoveryDao.createSleepRecord(
          SleepRecordsCompanion.insert(
            profileId: newUuidV4(),
            sleepDate: '2026-02-01',
            startedAt: 100,
            createdAt: 10,
            updatedAt: 10,
          ),
        ),
        throwsA(isA<StateError>()),
      );

      final id = newUuidV4();
      await database.recoveryDao.createSleepRecord(
        SleepRecordsCompanion.insert(
          id: Value(id),
          profileId: profileId,
          sleepDate: '2026-02-01',
          startedAt: 100,
          createdAt: 10,
          updatedAt: 10,
        ),
      );
      await expectLater(
        database.recoveryDao.createSleepRecord(
          SleepRecordsCompanion.insert(
            profileId: profileId,
            sleepDate: '2026-02-02',
            startedAt: 100,
            createdAt: 11,
            updatedAt: 11,
          ),
        ),
        throwsA(anything),
      );
      expect(await database.recoveryDao.softDeleteSleepRecord(id, 20), 1);
      final replacement = await database.recoveryDao.createSleepRecord(
        SleepRecordsCompanion.insert(
          profileId: profileId,
          sleepDate: '2026-02-02',
          startedAt: 100,
          createdAt: 21,
          updatedAt: 21,
        ),
      );
      expect(replacement, greaterThan(0));
      final replacementId = (await (database.select(
        database.sleepRecords,
      )..where((row) => row.sleepDate.equals('2026-02-02'))).getSingle()).id;
      await database.recoveryDao.softDeleteSleepRecord(replacementId, 25);
      expect(await database.recoveryDao.restoreSleepRecord(id, 30), 1);
    },
  );

  test('recovery CRUD, score checks, ordering and tombstones', () async {
    final olderId = newUuidV4();
    final newerId = newUuidV4();
    await database.recoveryDao.createRecoveryRecord(
      RecoveryRecordsCompanion.insert(
        id: Value(olderId),
        profileId: profileId,
        recordedAt: 100,
        createdAt: 10,
        updatedAt: 10,
      ),
    );
    var older = (await database.recoveryDao.getRecoveryRecord(olderId))!;
    expect(older.fatigueScore, isNull);
    expect(older.sorenessScore, isNull);
    expect(older.stressScore, isNull);
    expect(older.moodScore, isNull);
    expect(older.notes, isNull);

    expect(
      await database.recoveryDao.updateRecoveryRecord(
        older.copyWith(
          fatigueScore: const Value(6),
          sorenessScore: const Value(4),
          stressScore: const Value(3),
          moodScore: const Value(8),
          notes: const Value('Good'),
          updatedAt: 20,
        ),
      ),
      isTrue,
    );
    await database.recoveryDao.createRecoveryRecord(
      RecoveryRecordsCompanion.insert(
        id: Value(newerId),
        profileId: profileId,
        recordedAt: 200,
        fatigueScore: const Value(5),
        createdAt: 20,
        updatedAt: 20,
      ),
    );
    expect(
      (await database.recoveryDao.getRecoveryRecordsForProfile(
        profileId,
      )).map((row) => row.id),
      [newerId, olderId],
    );

    for (final companion in [
      RecoveryRecordsCompanion.insert(
        profileId: profileId,
        recordedAt: 300,
        fatigueScore: const Value(0),
        createdAt: 30,
        updatedAt: 30,
      ),
      RecoveryRecordsCompanion.insert(
        profileId: profileId,
        recordedAt: 301,
        sorenessScore: const Value(11),
        createdAt: 30,
        updatedAt: 30,
      ),
      RecoveryRecordsCompanion.insert(
        profileId: profileId,
        recordedAt: 302,
        stressScore: const Value(-1),
        createdAt: 30,
        updatedAt: 30,
      ),
      RecoveryRecordsCompanion.insert(
        profileId: profileId,
        recordedAt: 303,
        moodScore: const Value(12),
        createdAt: 30,
        updatedAt: 30,
      ),
    ]) {
      await expectLater(
        database.recoveryDao.createRecoveryRecord(companion),
        throwsA(anything),
      );
    }

    expect(await database.recoveryDao.softDeleteRecoveryRecord(olderId, 30), 1);
    expect(
      (await database.recoveryDao.getRecoveryRecordsForProfile(
        profileId,
      )).map((row) => row.id),
      [newerId],
    );
    expect(await database.recoveryDao.restoreRecoveryRecord(olderId, 40), 1);
  });
}
