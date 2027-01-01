import 'dart:async';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftriq/app/bootstrap.dart';
import 'package:liftriq/core/database/app_database.dart';
import 'package:liftriq/core/di/app_dependencies.dart';
import 'package:liftriq/features/backup/data/database/backup_dao.dart';
import 'package:liftriq/features/cardio/data/database/cardio_dao.dart';
import 'package:liftriq/features/exercise_library/data/database/exercise_library_dao.dart';
import 'package:liftriq/features/media/data/database/media_dao.dart';
import 'package:liftriq/features/media/domain/repositories/media_repository.dart';
import 'package:liftriq/features/media/domain/entities/media_blob.dart'
    as media_domain;
import 'package:liftriq/features/media/domain/value_objects/media_integrity_status.dart';
import 'package:liftriq/features/nutrition/data/database/nutrition_dao.dart';
import 'package:liftriq/features/profile/data/database/profile_dao.dart';
import 'package:liftriq/features/profile/domain/repositories/profile_repository.dart';
import 'package:liftriq/features/progress_analytics/data/database/progress_dao.dart';
import 'package:liftriq/features/recovery/data/database/recovery_dao.dart';
import 'package:liftriq/features/timers/data/database/timer_dao.dart';
import 'package:liftriq/features/training_programs/data/database/program_dao.dart';
import 'package:liftriq/features/workout_sessions/data/database/workout_dao.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test(
    'AppDependencies initializes one database and registers all DAOs',
    () async {
      final database = AppDatabase.forTesting();
      final dependencies = await AppDependencies.create(database: database);
      addTearDown(dependencies.close);

      expect(dependencies.database, same(database));
      expect(dependencies.profileDao, same(database.profileDao));
      expect(dependencies.profileRepository, isA<ProfileRepository>());
      expect(
        dependencies.exerciseLibraryDao,
        same(database.exerciseLibraryDao),
      );
      expect(dependencies.programDao, same(database.programDao));
      expect(dependencies.workoutDao, same(database.workoutDao));
      expect(dependencies.progressDao, same(database.progressDao));
      expect(dependencies.cardioDao, same(database.cardioDao));
      expect(dependencies.timerDao, same(database.timerDao));
      expect(dependencies.nutritionDao, same(database.nutritionDao));
      expect(dependencies.recoveryDao, same(database.recoveryDao));
      expect(dependencies.mediaDao, same(database.mediaDao));
      expect(dependencies.mediaRepository, isA<MediaRepository>());
      expect(dependencies.backupDao, same(database.backupDao));

      final blob = media_domain.MediaBlob(
        id: '123e4567-e89b-42d3-a456-426614174100',
        contentHash: 'di-media-dependency',
        relativePath: 'media/di-media-dependency.jpg',
        mimeType: 'image/jpeg',
        codec: null,
        width: null,
        height: null,
        durationMs: null,
        fileSizeBytes: 10,
        integrityStatus: MediaIntegrityStatus.verified,
        createdAt: 1,
        updatedAt: 1,
        deletedAt: null,
      );
      await dependencies.mediaRepository.createBlob(blob);
      expect(await dependencies.mediaDao.getBlob(blob.id), isNotNull);
    },
  );

  test(
    'AppDependencies closes a partially initialized database on failure',
    () async {
      final database = _FailingDatabase();

      await expectLater(
        AppDependencies.create(database: database),
        throwsA(isA<StateError>()),
      );
      expect(database.closeCalls, 1);
    },
  );

  testWidgets(
    'AppDependencies provides database and DAOs through the Flutter scope',
    (tester) async {
      final database = AppDatabase.forTesting();
      final dependencies = await AppDependencies.create(database: database);
      addTearDown(dependencies.close);

      await tester.pumpWidget(
        dependencies.provide(
          Builder(
            builder: (context) {
              expect(
                RepositoryProvider.of<AppDatabase>(context),
                same(database),
              );
              expect(
                RepositoryProvider.of<ProfileDao>(context),
                same(database.profileDao),
              );
              expect(
                RepositoryProvider.of<ProfileRepository>(context),
                same(dependencies.profileRepository),
              );
              expect(
                RepositoryProvider.of<ExerciseLibraryDao>(context),
                same(database.exerciseLibraryDao),
              );
              expect(
                RepositoryProvider.of<ProgramDao>(context),
                same(database.programDao),
              );
              expect(
                RepositoryProvider.of<WorkoutDao>(context),
                same(database.workoutDao),
              );
              expect(
                RepositoryProvider.of<ProgressDao>(context),
                same(database.progressDao),
              );
              expect(
                RepositoryProvider.of<CardioDao>(context),
                same(database.cardioDao),
              );
              expect(
                RepositoryProvider.of<TimerDao>(context),
                same(database.timerDao),
              );
              expect(
                RepositoryProvider.of<NutritionDao>(context),
                same(database.nutritionDao),
              );
              expect(
                RepositoryProvider.of<RecoveryDao>(context),
                same(database.recoveryDao),
              );
              expect(
                RepositoryProvider.of<MediaDao>(context),
                same(database.mediaDao),
              );
              expect(
                RepositoryProvider.of<MediaRepository>(context),
                same(dependencies.mediaRepository),
              );
              expect(
                RepositoryProvider.of<BackupDao>(context),
                same(database.backupDao),
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      );
    },
  );

  testWidgets('LiftriqBootstrap closes dependencies when removed', (
    tester,
  ) async {
    final database = _TrackingDatabase();
    final dependencies = await AppDependencies.create(database: database);

    await tester.pumpWidget(LiftriqBootstrap(dependencies: dependencies));
    await tester.pumpAndSettle();
    expect(dependencies.isClosed, isFalse);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    expect(dependencies.isClosed, isTrue);
    expect(database.closeCalls, 1);
  });

  test(
    'database disposal is idempotent and completes before reporting closed',
    () async {
      final database = _TrackingDatabase();
      final dependencies = await AppDependencies.create(database: database);

      await dependencies.close();
      await dependencies.close();

      expect(dependencies.isClosed, isTrue);
      expect(database.closeCalls, 1);
    },
  );

  test(
    'concurrent disposal awaits the same database close operation',
    () async {
      final closeCompleter = Completer<void>();
      final database = _TrackingDatabase(closeCompleter: closeCompleter);
      final dependencies = await AppDependencies.create(database: database);

      final first = dependencies.close();
      final second = dependencies.close();
      final third = dependencies.close();

      expect(first, same(second));
      expect(second, same(third));
      expect(database.closeCalls, 1);
      expect(dependencies.isClosed, isFalse);

      closeCompleter.complete();
      await Future.wait([first, second, third]);

      expect(database.closeCalls, 1);
      expect(dependencies.isClosed, isTrue);
    },
  );

  testWidgets('LiftriqBootstrap closes replaced dependencies', (tester) async {
    final firstDatabase = _TrackingDatabase();
    final secondDatabase = _TrackingDatabase();
    final firstDependencies = await AppDependencies.create(
      database: firstDatabase,
    );
    final secondDependencies = await AppDependencies.create(
      database: secondDatabase,
    );

    await tester.pumpWidget(LiftriqBootstrap(dependencies: firstDependencies));
    await tester.pumpAndSettle();
    await tester.pumpWidget(LiftriqBootstrap(dependencies: secondDependencies));
    await tester.pumpAndSettle();

    expect(firstDependencies.isClosed, isTrue);
    expect(firstDatabase.closeCalls, 1);
    expect(secondDependencies.isClosed, isFalse);
    expect(secondDatabase.closeCalls, 0);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    expect(secondDependencies.isClosed, isTrue);
    expect(secondDatabase.closeCalls, 1);
  });
}

class _TrackingDatabase extends AppDatabase {
  _TrackingDatabase({Completer<void>? closeCompleter})
    : _closeCompleter = closeCompleter,
      super.forTesting();

  final Completer<void>? _closeCompleter;
  int closeCalls = 0;

  @override
  Future<void> close() async {
    closeCalls++;
    await _closeCompleter?.future;
    await super.close();
  }
}

class _FailingDatabase extends _TrackingDatabase {
  @override
  Future<void> initialize() async {
    throw StateError('Initialization failed.');
  }
}
