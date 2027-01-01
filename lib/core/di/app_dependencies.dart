import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/backup/data/database/backup_dao.dart';
import '../../features/cardio/data/database/cardio_dao.dart';
import '../../features/exercise_library/data/database/exercise_library_dao.dart';
import '../../features/media/data/database/media_dao.dart';
import '../../features/media/data/repositories/drift_media_repository.dart';
import '../../features/media/domain/repositories/media_repository.dart';
import '../../features/nutrition/data/database/nutrition_dao.dart';
import '../../features/profile/data/database/profile_dao.dart';
import '../../features/profile/data/repositories/drift_profile_repository.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/progress_analytics/data/database/progress_dao.dart';
import '../../features/recovery/data/database/recovery_dao.dart';
import '../../features/timers/data/database/timer_dao.dart';
import '../../features/training_programs/data/database/program_dao.dart';
import '../../features/workout_sessions/data/database/workout_dao.dart';
import '../database/app_database.dart';

class AppDependencies {
  AppDependencies._({
    required this.database,
    required this.profileDao,
    required this.profileRepository,
    required this.exerciseLibraryDao,
    required this.programDao,
    required this.workoutDao,
    required this.progressDao,
    required this.cardioDao,
    required this.timerDao,
    required this.nutritionDao,
    required this.recoveryDao,
    required this.mediaDao,
    required this.mediaRepository,
    required this.backupDao,
  });

  final AppDatabase database;
  final ProfileDao profileDao;
  final ProfileRepository profileRepository;
  final ExerciseLibraryDao exerciseLibraryDao;
  final ProgramDao programDao;
  final WorkoutDao workoutDao;
  final ProgressDao progressDao;
  final CardioDao cardioDao;
  final TimerDao timerDao;
  final NutritionDao nutritionDao;
  final RecoveryDao recoveryDao;
  final MediaDao mediaDao;
  final MediaRepository mediaRepository;
  final BackupDao backupDao;

  bool _closed = false;
  Future<void>? _closeFuture;

  bool get isClosed => _closed;

  static Future<AppDependencies> create({AppDatabase? database}) async {
    final managedDatabase = database ?? AppDatabase();
    try {
      await managedDatabase.initialize();
    } catch (_) {
      try {
        await managedDatabase.close();
      } catch (_) {
        // Preserve the initialization error while making cleanup best-effort.
      }
      rethrow;
    }
    final profileDao = managedDatabase.profileDao;
    final mediaDao = managedDatabase.mediaDao;
    return AppDependencies._(
      database: managedDatabase,
      profileDao: profileDao,
      profileRepository: DriftProfileRepository(profileDao: profileDao),
      exerciseLibraryDao: managedDatabase.exerciseLibraryDao,
      programDao: managedDatabase.programDao,
      workoutDao: managedDatabase.workoutDao,
      progressDao: managedDatabase.progressDao,
      cardioDao: managedDatabase.cardioDao,
      timerDao: managedDatabase.timerDao,
      nutritionDao: managedDatabase.nutritionDao,
      recoveryDao: managedDatabase.recoveryDao,
      mediaDao: mediaDao,
      mediaRepository: DriftMediaRepository(mediaDao: mediaDao),
      backupDao: managedDatabase.backupDao,
    );
  }

  Widget provide(Widget child) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider<AppDatabase>.value(value: database),
      RepositoryProvider<ProfileDao>.value(value: profileDao),
      RepositoryProvider<ProfileRepository>.value(value: profileRepository),
      RepositoryProvider<ExerciseLibraryDao>.value(value: exerciseLibraryDao),
      RepositoryProvider<ProgramDao>.value(value: programDao),
      RepositoryProvider<WorkoutDao>.value(value: workoutDao),
      RepositoryProvider<ProgressDao>.value(value: progressDao),
      RepositoryProvider<CardioDao>.value(value: cardioDao),
      RepositoryProvider<TimerDao>.value(value: timerDao),
      RepositoryProvider<NutritionDao>.value(value: nutritionDao),
      RepositoryProvider<RecoveryDao>.value(value: recoveryDao),
      RepositoryProvider<MediaDao>.value(value: mediaDao),
      RepositoryProvider<MediaRepository>.value(value: mediaRepository),
      RepositoryProvider<BackupDao>.value(value: backupDao),
    ],
    child: child,
  );

  Future<void> close() {
    final closeFuture = _closeFuture;
    if (closeFuture != null) return closeFuture;

    _closeFuture = () async {
      await database.close();
      _closed = true;
    }();
    return _closeFuture!;
  }
}
