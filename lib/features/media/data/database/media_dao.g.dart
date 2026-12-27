// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_dao.dart';

// ignore_for_file: type=lint
mixin _$MediaDaoMixin on DatabaseAccessor<AppDatabase> {
  $MediaBlobsTable get mediaBlobs => attachedDatabase.mediaBlobs;
  $MediaAssetsTable get mediaAssets => attachedDatabase.mediaAssets;
  $MediaThumbnailsTable get mediaThumbnails => attachedDatabase.mediaThumbnails;
  $ExercisesTable get exercises => attachedDatabase.exercises;
  $ExerciseMediaTable get exerciseMedia => attachedDatabase.exerciseMedia;
  $AppProfilesTable get appProfiles => attachedDatabase.appProfiles;
  $BodyMeasurementsTable get bodyMeasurements =>
      attachedDatabase.bodyMeasurements;
  $ProgressPhotosTable get progressPhotos => attachedDatabase.progressPhotos;
  $VirtualJourneysTable get virtualJourneys => attachedDatabase.virtualJourneys;
  $JourneyCheckpointsTable get journeyCheckpoints =>
      attachedDatabase.journeyCheckpoints;
  $CardioGuidedTemplatesTable get cardioGuidedTemplates =>
      attachedDatabase.cardioGuidedTemplates;
  $CardioGuidedPhasesTable get cardioGuidedPhases =>
      attachedDatabase.cardioGuidedPhases;
  $AudioCueReferencesTable get audioCueReferences =>
      attachedDatabase.audioCueReferences;
  MediaDaoManager get managers => MediaDaoManager(this);
}

class MediaDaoManager {
  final _$MediaDaoMixin _db;
  MediaDaoManager(this._db);
  $$MediaBlobsTableTableManager get mediaBlobs =>
      $$MediaBlobsTableTableManager(_db.attachedDatabase, _db.mediaBlobs);
  $$MediaAssetsTableTableManager get mediaAssets =>
      $$MediaAssetsTableTableManager(_db.attachedDatabase, _db.mediaAssets);
  $$MediaThumbnailsTableTableManager get mediaThumbnails =>
      $$MediaThumbnailsTableTableManager(
        _db.attachedDatabase,
        _db.mediaThumbnails,
      );
  $$ExercisesTableTableManager get exercises =>
      $$ExercisesTableTableManager(_db.attachedDatabase, _db.exercises);
  $$ExerciseMediaTableTableManager get exerciseMedia =>
      $$ExerciseMediaTableTableManager(_db.attachedDatabase, _db.exerciseMedia);
  $$AppProfilesTableTableManager get appProfiles =>
      $$AppProfilesTableTableManager(_db.attachedDatabase, _db.appProfiles);
  $$BodyMeasurementsTableTableManager get bodyMeasurements =>
      $$BodyMeasurementsTableTableManager(
        _db.attachedDatabase,
        _db.bodyMeasurements,
      );
  $$ProgressPhotosTableTableManager get progressPhotos =>
      $$ProgressPhotosTableTableManager(
        _db.attachedDatabase,
        _db.progressPhotos,
      );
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
  $$AudioCueReferencesTableTableManager get audioCueReferences =>
      $$AudioCueReferencesTableTableManager(
        _db.attachedDatabase,
        _db.audioCueReferences,
      );
}
