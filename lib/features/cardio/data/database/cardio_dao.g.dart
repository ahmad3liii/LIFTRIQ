// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cardio_dao.dart';

// ignore_for_file: type=lint
mixin _$CardioDaoMixin on DatabaseAccessor<AppDatabase> {
  $AppProfilesTable get appProfiles => attachedDatabase.appProfiles;
  $CardioGuidedTemplatesTable get cardioGuidedTemplates =>
      attachedDatabase.cardioGuidedTemplates;
  $CardioGuidedPhasesTable get cardioGuidedPhases =>
      attachedDatabase.cardioGuidedPhases;
  $TrainingProgramsTable get trainingPrograms =>
      attachedDatabase.trainingPrograms;
  $WorkoutTemplatesTable get workoutTemplates =>
      attachedDatabase.workoutTemplates;
  $ProgramWeeksTable get programWeeks => attachedDatabase.programWeeks;
  $ProgramDaysTable get programDays => attachedDatabase.programDays;
  $TrainingSchedulesTable get trainingSchedules =>
      attachedDatabase.trainingSchedules;
  $WorkoutSessionsTable get workoutSessions => attachedDatabase.workoutSessions;
  $MediaBlobsTable get mediaBlobs => attachedDatabase.mediaBlobs;
  $MediaAssetsTable get mediaAssets => attachedDatabase.mediaAssets;
  $VirtualJourneysTable get virtualJourneys => attachedDatabase.virtualJourneys;
  $JourneyCheckpointsTable get journeyCheckpoints =>
      attachedDatabase.journeyCheckpoints;
  $CardioSessionsTable get cardioSessions => attachedDatabase.cardioSessions;
  $TreadmillSegmentsTable get treadmillSegments =>
      attachedDatabase.treadmillSegments;
  $AudioCueReferencesTable get audioCueReferences =>
      attachedDatabase.audioCueReferences;
  CardioDaoManager get managers => CardioDaoManager(this);
}

class CardioDaoManager {
  final _$CardioDaoMixin _db;
  CardioDaoManager(this._db);
  $$AppProfilesTableTableManager get appProfiles =>
      $$AppProfilesTableTableManager(_db.attachedDatabase, _db.appProfiles);
  $$CardioGuidedTemplatesTableTableManager get cardioGuidedTemplates =>
      $$CardioGuidedTemplatesTableTableManager(
        _db.attachedDatabase,
        _db.cardioGuidedTemplates,
      );
  $$CardioGuidedPhasesTableTableManager get cardioGuidedPhases =>
      $$CardioGuidedPhasesTableTableManager(
        _db.attachedDatabase,
        _db.cardioGuidedPhases,
      );
  $$TrainingProgramsTableTableManager get trainingPrograms =>
      $$TrainingProgramsTableTableManager(
        _db.attachedDatabase,
        _db.trainingPrograms,
      );
  $$WorkoutTemplatesTableTableManager get workoutTemplates =>
      $$WorkoutTemplatesTableTableManager(
        _db.attachedDatabase,
        _db.workoutTemplates,
      );
  $$ProgramWeeksTableTableManager get programWeeks =>
      $$ProgramWeeksTableTableManager(_db.attachedDatabase, _db.programWeeks);
  $$ProgramDaysTableTableManager get programDays =>
      $$ProgramDaysTableTableManager(_db.attachedDatabase, _db.programDays);
  $$TrainingSchedulesTableTableManager get trainingSchedules =>
      $$TrainingSchedulesTableTableManager(
        _db.attachedDatabase,
        _db.trainingSchedules,
      );
  $$WorkoutSessionsTableTableManager get workoutSessions =>
      $$WorkoutSessionsTableTableManager(
        _db.attachedDatabase,
        _db.workoutSessions,
      );
  $$MediaBlobsTableTableManager get mediaBlobs =>
      $$MediaBlobsTableTableManager(_db.attachedDatabase, _db.mediaBlobs);
  $$MediaAssetsTableTableManager get mediaAssets =>
      $$MediaAssetsTableTableManager(_db.attachedDatabase, _db.mediaAssets);
  $$VirtualJourneysTableTableManager get virtualJourneys =>
      $$VirtualJourneysTableTableManager(
        _db.attachedDatabase,
        _db.virtualJourneys,
      );
  $$JourneyCheckpointsTableTableManager get journeyCheckpoints =>
      $$JourneyCheckpointsTableTableManager(
        _db.attachedDatabase,
        _db.journeyCheckpoints,
      );
  $$CardioSessionsTableTableManager get cardioSessions =>
      $$CardioSessionsTableTableManager(
        _db.attachedDatabase,
        _db.cardioSessions,
      );
  $$TreadmillSegmentsTableTableManager get treadmillSegments =>
      $$TreadmillSegmentsTableTableManager(
        _db.attachedDatabase,
        _db.treadmillSegments,
      );
  $$AudioCueReferencesTableTableManager get audioCueReferences =>
      $$AudioCueReferencesTableTableManager(
        _db.attachedDatabase,
        _db.audioCueReferences,
      );
}
