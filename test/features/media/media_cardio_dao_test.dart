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
    'media blobs, assets and thumbnails enforce metadata constraints',
    () async {
      final originalId = newUuidV4();
      await database.mediaDao.createBlob(
        MediaBlobsCompanion.insert(
          id: Value(originalId),
          contentHash: 'sha256-original',
          relativePath: 'media/original.jpg',
          mimeType: 'image/jpeg',
          fileSizeBytes: 100,
          integrityStatus: 'verified',
          createdAt: 10,
          updatedAt: 10,
        ),
      );
      await expectLater(
        database.mediaDao.createBlob(
          MediaBlobsCompanion.insert(
            contentHash: 'sha256-original',
            relativePath: 'media/duplicate.jpg',
            mimeType: 'image/jpeg',
            fileSizeBytes: 200,
            integrityStatus: 'pending',
            createdAt: 11,
            updatedAt: 11,
          ),
        ),
        throwsA(anything),
      );
      await expectLater(
        database.mediaDao.createBlob(
          MediaBlobsCompanion.insert(
            contentHash: 'sha256-negative',
            relativePath: 'media/negative.jpg',
            mimeType: 'image/jpeg',
            fileSizeBytes: -1,
            integrityStatus: 'pending',
            createdAt: 12,
            updatedAt: 12,
          ),
        ),
        throwsA(anything),
      );
      await expectLater(
        database.mediaDao.createBlob(
          MediaBlobsCompanion.insert(
            contentHash: 'sha256-relative',
            relativePath: 'media/original.jpg',
            mimeType: 'image/jpeg',
            fileSizeBytes: 30,
            integrityStatus: 'pending',
            createdAt: 12,
            updatedAt: 12,
          ),
        ),
        throwsA(anything),
      );

      final tombstoneBlobId = newUuidV4();
      await database.mediaDao.createBlob(
        MediaBlobsCompanion.insert(
          id: Value(tombstoneBlobId),
          contentHash: 'sha256-tombstone',
          relativePath: 'media/tombstone.jpg',
          mimeType: 'image/jpeg',
          fileSizeBytes: 30,
          integrityStatus: 'pending',
          createdAt: 14,
          updatedAt: 14,
        ),
      );
      expect(await database.mediaDao.softDeleteBlob(tombstoneBlobId, 15), 1);
      await expectLater(
        database.mediaDao.createBlob(
          MediaBlobsCompanion.insert(
            contentHash: 'sha256-tombstone',
            relativePath: 'media/tombstone-replacement.jpg',
            mimeType: 'image/jpeg',
            fileSizeBytes: 31,
            integrityStatus: 'pending',
            createdAt: 16,
            updatedAt: 16,
          ),
        ),
        throwsA(anything),
      );
      await expectLater(
        database.mediaDao.createBlob(
          MediaBlobsCompanion.insert(
            contentHash: 'sha256-tombstone-replacement',
            relativePath: 'media/tombstone.jpg',
            mimeType: 'image/jpeg',
            fileSizeBytes: 31,
            integrityStatus: 'pending',
            createdAt: 17,
            updatedAt: 17,
          ),
        ),
        throwsA(anything),
      );

      final compressedId = newUuidV4();
      await database.mediaDao.createBlob(
        MediaBlobsCompanion.insert(
          id: Value(compressedId),
          contentHash: 'sha256-compressed',
          relativePath: 'media/compressed.jpg',
          mimeType: 'image/jpeg',
          fileSizeBytes: 50,
          integrityStatus: 'verified',
          createdAt: 13,
          updatedAt: 13,
        ),
      );
      final assetId = newUuidV4();
      await database.mediaDao.createAsset(
        MediaAssetsCompanion.insert(
          id: Value(assetId),
          mediaKind: 'photo',
          originalBlobId: originalId,
          compressedBlobId: const Value(null),
          compressionStatus: 'none',
          createdAt: 20,
          updatedAt: 20,
        ),
      );
      final sharedAssetId = newUuidV4();
      await database.mediaDao.createAsset(
        MediaAssetsCompanion.insert(
          id: Value(sharedAssetId),
          mediaKind: 'photo',
          originalBlobId: originalId,
          compressedBlobId: const Value(null),
          compressionStatus: 'none',
          createdAt: 21,
          updatedAt: 21,
        ),
      );
      expect((await database.mediaDao.getActiveAssets()).length, 2);

      await expectLater(
        database.mediaDao.createAsset(
          MediaAssetsCompanion.insert(
            mediaKind: 'photo',
            originalBlobId: originalId,
            compressedBlobId: Value(originalId),
            compressionStatus: 'completed',
            createdAt: 22,
            updatedAt: 22,
          ),
        ),
        throwsA(isA<ArgumentError>()),
      );

      final thumbnailId = newUuidV4();
      await database.mediaDao.createThumbnail(
        MediaThumbnailsCompanion.insert(
          id: Value(thumbnailId),
          mediaAssetId: assetId,
          blobId: compressedId,
          createdAt: 30,
          updatedAt: 30,
        ),
      );
      await expectLater(
        database.mediaDao.createThumbnail(
          MediaThumbnailsCompanion.insert(
            mediaAssetId: assetId,
            blobId: compressedId,
            createdAt: 31,
            updatedAt: 31,
          ),
        ),
        throwsA(anything),
      );
      expect(await database.mediaDao.softDeleteThumbnail(thumbnailId, 40), 1);
      await database.mediaDao.createThumbnail(
        MediaThumbnailsCompanion.insert(
          mediaAssetId: assetId,
          blobId: compressedId,
          createdAt: 41,
          updatedAt: 41,
        ),
      );
      final replacementThumbnailId =
          (await database.mediaDao.getThumbnailsForAsset(
            assetId,
          )).singleWhere((row) => row.deletedAt == null).id;
      await database.mediaDao.softDeleteThumbnail(replacementThumbnailId, 45);
      expect(await database.mediaDao.restoreThumbnail(thumbnailId, 50), 1);

      await expectLater(
        database.mediaDao.softDeleteBlob(originalId, 60),
        throwsA(isA<StateError>()),
      );
    },
  );

  test(
    'exercise media and progress photos validate owners and ordering',
    () async {
      final blobId = newUuidV4();
      await database.mediaDao.createBlob(
        MediaBlobsCompanion.insert(
          id: Value(blobId),
          contentHash: 'sha256-exercise',
          relativePath: 'media/exercise.jpg',
          mimeType: 'image/jpeg',
          fileSizeBytes: 10,
          integrityStatus: 'verified',
          createdAt: 10,
          updatedAt: 10,
        ),
      );
      final assetId = newUuidV4();
      await database.mediaDao.createAsset(
        MediaAssetsCompanion.insert(
          id: Value(assetId),
          mediaKind: 'photo',
          originalBlobId: blobId,
          compressionStatus: 'none',
          createdAt: 20,
          updatedAt: 20,
        ),
      );
      final exerciseId = newUuidV4();
      await database.exerciseLibraryDao.insertExercise(
        ExercisesCompanion.insert(
          id: Value(exerciseId),
          name: 'Test',
          nameNormalized: 'test',
          exerciseType: 'strength',
          defaultMeasureType: 'weight_reps',
          isCustom: false,
          source: 'test',
          createdAt: 10,
          updatedAt: 10,
        ),
      );
      await database.exerciseLibraryDao.replaceExerciseMedia(
        exerciseId: exerciseId,
        links: [
          ExerciseMediaCompanion.insert(
            exerciseId: exerciseId,
            mediaAssetId: assetId,
            sortOrder: 1,
            createdAt: 30,
          ),
        ],
        updatedAt: 31,
      );
      expect(
        (await database.exerciseLibraryDao.getExerciseMedia(exerciseId)).length,
        1,
      );

      final measurementId = newUuidV4();
      await database.progressDao.createBodyMeasurement(
        BodyMeasurementsCompanion.insert(
          id: Value(measurementId),
          profileId: profileId,
          measuredAt: 100,
          createdAt: 100,
          updatedAt: 100,
        ),
      );
      final photoId = newUuidV4();
      await database.progressDao.createProgressPhoto(
        ProgressPhotosCompanion.insert(
          id: Value(photoId),
          profileId: profileId,
          measurementId: Value(measurementId),
          mediaAssetId: assetId,
          capturedAt: 110,
          createdAt: 110,
          updatedAt: 110,
        ),
      );
      await expectLater(
        database.progressDao.createProgressPhoto(
          ProgressPhotosCompanion.insert(
            profileId: profileId,
            measurementId: Value(measurementId),
            mediaAssetId: assetId,
            capturedAt: 111,
            createdAt: 111,
            updatedAt: 111,
          ),
        ),
        throwsA(anything),
      );
    },
  );

  test(
    'journeys, checkpoints, cardio sessions, segments and audio cues',
    () async {
      final blobId = newUuidV4();
      await database.mediaDao.createBlob(
        MediaBlobsCompanion.insert(
          id: Value(blobId),
          contentHash: 'sha256-cardio',
          relativePath: 'media/cardio.jpg',
          mimeType: 'image/jpeg',
          fileSizeBytes: 10,
          integrityStatus: 'verified',
          createdAt: 10,
          updatedAt: 10,
        ),
      );
      final assetId = newUuidV4();
      await database.mediaDao.createAsset(
        MediaAssetsCompanion.insert(
          id: Value(assetId),
          mediaKind: 'image',
          originalBlobId: blobId,
          compressionStatus: 'none',
          createdAt: 20,
          updatedAt: 20,
        ),
      );
      final journeyId = newUuidV4();
      await database.cardioDao.createVirtualJourney(
        VirtualJourneysCompanion.insert(
          id: Value(journeyId),
          profileId: profileId,
          name: 'Park loop',
          totalDistanceM: 5000,
          mediaAssetId: Value(assetId),
          createdAt: 30,
          updatedAt: 30,
        ),
      );
      final checkpointId = newUuidV4();
      await database.cardioDao.addJourneyCheckpoint(
        JourneyCheckpointsCompanion.insert(
          id: Value(checkpointId),
          journeyId: journeyId,
          checkpointNumber: 1,
          distanceM: 1000,
          mediaAssetId: Value(assetId),
          createdAt: 40,
          updatedAt: 40,
        ),
      );
      await expectLater(
        database.cardioDao.addJourneyCheckpoint(
          JourneyCheckpointsCompanion.insert(
            journeyId: journeyId,
            checkpointNumber: 2,
            distanceM: -1,
            createdAt: 41,
            updatedAt: 41,
          ),
        ),
        throwsA(anything),
      );

      final sessionId = newUuidV4();
      await database.cardioDao.createCardioSession(
        CardioSessionsCompanion.insert(
          id: Value(sessionId),
          profileId: profileId,
          journeyId: Value(journeyId),
          activityType: 'walk',
          status: 'completed',
          startedAt: 100,
          createdAt: 100,
          updatedAt: 100,
        ),
      );
      final segmentId = newUuidV4();
      await database.cardioDao.addTreadmillSegment(
        TreadmillSegmentsCompanion.insert(
          id: Value(segmentId),
          cardioSessionId: sessionId,
          segmentNumber: 1,
          startedAt: 100,
          durationMs: 60000,
          createdAt: 100,
          updatedAt: 100,
        ),
      );
      await expectLater(
        database.cardioDao.addTreadmillSegment(
          TreadmillSegmentsCompanion.insert(
            cardioSessionId: sessionId,
            segmentNumber: 1,
            startedAt: 200,
            durationMs: 60000,
            createdAt: 200,
            updatedAt: 200,
          ),
        ),
        throwsA(anything),
      );

      await expectLater(
        database.cardioDao.createCardioSession(
          CardioSessionsCompanion.insert(
            profileId: newUuidV4(),
            journeyId: Value(journeyId),
            activityType: 'walk',
            status: 'active',
            startedAt: 300,
            createdAt: 300,
            updatedAt: 300,
          ),
        ),
        throwsA(isA<StateError>()),
      );

      final cueId = newUuidV4();
      await expectLater(
        database.cardioDao.createAudioCueReference(
          AudioCueReferencesCompanion.insert(
            id: Value(cueId),
            locale: 'en',
            triggerType: 'distance',
            mediaAssetId: assetId,
            guidedPhaseId: const Value(null),
            journeyCheckpointId: Value(checkpointId),
            createdAt: 200,
            updatedAt: 200,
          ),
        ),
        completion(equals(1)),
      );
      expect(
        (await database.cardioDao.getAudioCueReference(
          cueId,
        ))!.journeyCheckpointId,
        checkpointId,
      );
      await expectLater(
        database.cardioDao.createAudioCueReference(
          AudioCueReferencesCompanion.insert(
            locale: 'en',
            triggerType: 'distance',
            mediaAssetId: assetId,
            guidedPhaseId: const Value(null),
            journeyCheckpointId: const Value(null),
            createdAt: 201,
            updatedAt: 201,
          ),
        ),
        throwsA(isA<ArgumentError>()),
      );

      expect(
        await database.cardioDao.softDeleteTreadmillSegment(segmentId, 400),
        1,
      );
      await database.cardioDao.addTreadmillSegment(
        TreadmillSegmentsCompanion.insert(
          cardioSessionId: sessionId,
          segmentNumber: 1,
          startedAt: 500,
          durationMs: 60000,
          createdAt: 500,
          updatedAt: 500,
        ),
      );
      final replacementSegmentId =
          (await database.cardioDao.getTreadmillSegments(sessionId))
              .singleWhere(
                (row) => row.deletedAt == null && row.id != segmentId,
              )
              .id;
      await database.cardioDao.softDeleteTreadmillSegment(
        replacementSegmentId,
        550,
      );
      expect(
        await database.cardioDao.restoreTreadmillSegment(segmentId, 600),
        1,
      );
    },
  );

  test(
    'exercise media preserves multiple-item order and rolls back duplicate order',
    () async {
      final exerciseId = newUuidV4();
      await database.exerciseLibraryDao.insertExercise(
        ExercisesCompanion.insert(
          id: Value(exerciseId),
          name: 'Ordered exercise',
          nameNormalized: 'ordered exercise',
          exerciseType: 'strength',
          defaultMeasureType: 'weight_reps',
          isCustom: false,
          source: 'test',
          createdAt: 10,
          updatedAt: 10,
        ),
      );
      final firstAssetId = await _createMediaAsset(database, 'exercise-first');
      final secondAssetId = await _createMediaAsset(
        database,
        'exercise-second',
      );

      await database.exerciseLibraryDao.replaceExerciseMedia(
        exerciseId: exerciseId,
        links: [
          ExerciseMediaCompanion.insert(
            exerciseId: exerciseId,
            mediaAssetId: firstAssetId,
            sortOrder: 1,
            createdAt: 20,
          ),
          ExerciseMediaCompanion.insert(
            exerciseId: exerciseId,
            mediaAssetId: secondAssetId,
            sortOrder: 2,
            createdAt: 20,
          ),
        ],
        updatedAt: 21,
      );
      expect(
        (await database.exerciseLibraryDao.getExerciseMedia(
          exerciseId,
        )).map((link) => link.mediaAssetId),
        [firstAssetId, secondAssetId],
      );

      await expectLater(
        database.exerciseLibraryDao.replaceExerciseMedia(
          exerciseId: exerciseId,
          links: [
            ExerciseMediaCompanion.insert(
              exerciseId: exerciseId,
              mediaAssetId: firstAssetId,
              sortOrder: 1,
              createdAt: 22,
            ),
            ExerciseMediaCompanion.insert(
              exerciseId: exerciseId,
              mediaAssetId: secondAssetId,
              sortOrder: 1,
              createdAt: 22,
            ),
          ],
          updatedAt: 23,
        ),
        throwsA(anything),
      );

      expect(
        (await database.exerciseLibraryDao.getExerciseMedia(
          exerciseId,
        )).map((link) => link.mediaAssetId),
        [firstAssetId, secondAssetId],
      );
    },
  );

  test(
    'progress photos reject profile mismatch and enforce unassociated uniqueness',
    () async {
      final assetId = await _createMediaAsset(database, 'progress-photo');
      final secondProfileId = await _insertExtraProfile(database);
      final secondMeasurementId = newUuidV4();
      await database.progressDao.createBodyMeasurement(
        BodyMeasurementsCompanion.insert(
          id: Value(secondMeasurementId),
          profileId: secondProfileId,
          measuredAt: 100,
          createdAt: 100,
          updatedAt: 100,
        ),
      );
      await expectLater(
        database.progressDao.createProgressPhoto(
          ProgressPhotosCompanion.insert(
            profileId: profileId,
            measurementId: Value(secondMeasurementId),
            mediaAssetId: assetId,
            capturedAt: 110,
            createdAt: 110,
            updatedAt: 110,
          ),
        ),
        throwsA(isA<StateError>()),
      );

      final unassociatedId = newUuidV4();
      await database.progressDao.createProgressPhoto(
        ProgressPhotosCompanion.insert(
          id: Value(unassociatedId),
          profileId: profileId,
          mediaAssetId: assetId,
          capturedAt: 120,
          createdAt: 120,
          updatedAt: 120,
        ),
      );
      await expectLater(
        database.progressDao.createProgressPhoto(
          ProgressPhotosCompanion.insert(
            profileId: profileId,
            mediaAssetId: assetId,
            capturedAt: 121,
            createdAt: 121,
            updatedAt: 121,
          ),
        ),
        throwsA(anything),
      );

      expect(
        await database.progressDao.softDeleteProgressPhoto(unassociatedId, 130),
        1,
      );
      expect(
        await database.progressDao.getProgressPhotosForProfile(profileId),
        isEmpty,
      );
      expect(
        await database.progressDao.restoreProgressPhoto(unassociatedId, 140),
        1,
      );
      expect(
        (await database.progressDao.getProgressPhotosForProfile(
          profileId,
        )).single.id,
        unassociatedId,
      );
    },
  );

  test(
    'cardio sessions independently reject mismatched workout and template owners',
    () async {
      final secondProfileId = await _insertExtraProfile(database);
      final workoutSessionId = await database.workoutDao.startSession(
        profileId: secondProfileId,
        startedAt: 100,
      );
      final templateId = newUuidV4();
      await database.cardioDao.createGuidedTemplate(
        CardioGuidedTemplatesCompanion.insert(
          id: Value(templateId),
          profileId: secondProfileId,
          name: 'Second-profile template',
          activityType: 'walk',
          configurationVersion: 1,
          createdAt: 110,
          updatedAt: 110,
        ),
      );

      await expectLater(
        database.cardioDao.createCardioSession(
          CardioSessionsCompanion.insert(
            profileId: profileId,
            workoutSessionId: Value(workoutSessionId),
            activityType: 'walk',
            status: 'active',
            startedAt: 120,
            createdAt: 120,
            updatedAt: 120,
          ),
        ),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        database.cardioDao.createCardioSession(
          CardioSessionsCompanion.insert(
            profileId: profileId,
            guidedTemplateId: Value(templateId),
            activityType: 'walk',
            status: 'active',
            startedAt: 121,
            createdAt: 121,
            updatedAt: 121,
          ),
        ),
        throwsA(isA<StateError>()),
      );
    },
  );

  test(
    'journey checkpoints reject duplicate number and distance and preserve order',
    () async {
      final assetId = await _createMediaAsset(database, 'journey');
      final journeyId = newUuidV4();
      await database.cardioDao.createVirtualJourney(
        VirtualJourneysCompanion.insert(
          id: Value(journeyId),
          profileId: profileId,
          name: 'Ordered journey',
          totalDistanceM: 1000,
          mediaAssetId: Value(assetId),
          createdAt: 100,
          updatedAt: 100,
        ),
      );
      final firstId = newUuidV4();
      await database.cardioDao.addJourneyCheckpoint(
        JourneyCheckpointsCompanion.insert(
          id: Value(firstId),
          journeyId: journeyId,
          checkpointNumber: 1,
          distanceM: 100,
          createdAt: 110,
          updatedAt: 110,
        ),
      );
      await expectLater(
        database.cardioDao.addJourneyCheckpoint(
          JourneyCheckpointsCompanion.insert(
            journeyId: journeyId,
            checkpointNumber: 1,
            distanceM: 200,
            createdAt: 111,
            updatedAt: 111,
          ),
        ),
        throwsA(anything),
      );
      await expectLater(
        database.cardioDao.addJourneyCheckpoint(
          JourneyCheckpointsCompanion.insert(
            journeyId: journeyId,
            checkpointNumber: 2,
            distanceM: 100,
            createdAt: 112,
            updatedAt: 112,
          ),
        ),
        throwsA(anything),
      );
      final secondId = newUuidV4();
      await database.cardioDao.addJourneyCheckpoint(
        JourneyCheckpointsCompanion.insert(
          id: Value(secondId),
          journeyId: journeyId,
          checkpointNumber: 2,
          distanceM: 200,
          createdAt: 113,
          updatedAt: 113,
        ),
      );
      final thirdId = newUuidV4();
      await database.cardioDao.addJourneyCheckpoint(
        JourneyCheckpointsCompanion.insert(
          id: Value(thirdId),
          journeyId: journeyId,
          checkpointNumber: 3,
          distanceM: 300,
          createdAt: 114,
          updatedAt: 114,
        ),
      );
      expect(
        (await database.cardioDao.getJourneyCheckpoints(
          journeyId,
        )).map((checkpoint) => checkpoint.id),
        [firstId, secondId, thirdId],
      );

      expect(
        await database.cardioDao.softDeleteJourneyCheckpoint(firstId, 120),
        1,
      );
      expect(
        (await database.cardioDao.getJourneyCheckpoints(
          journeyId,
        )).map((checkpoint) => checkpoint.id),
        [secondId, thirdId],
      );
      expect(
        await database.cardioDao.restoreJourneyCheckpoint(firstId, 130),
        1,
      );

      expect(
        await database.cardioDao.softDeleteVirtualJourney(journeyId, 140),
        1,
      );
      expect(
        await database.cardioDao.getJourneysForProfile(profileId),
        isEmpty,
      );
      expect(await database.cardioDao.restoreVirtualJourney(journeyId, 150), 1);
      expect(
        (await database.cardioDao.getJourneysForProfile(profileId)).single.id,
        journeyId,
      );
    },
  );

  test(
    'audio cue rejects both guided-phase and journey-checkpoint parents',
    () async {
      final assetId = await _createMediaAsset(database, 'audio-both');
      final templateId = newUuidV4();
      await database.cardioDao.createGuidedTemplate(
        CardioGuidedTemplatesCompanion.insert(
          id: Value(templateId),
          profileId: profileId,
          name: 'Cue template',
          activityType: 'walk',
          configurationVersion: 1,
          createdAt: 100,
          updatedAt: 100,
        ),
      );
      final phaseId = newUuidV4();
      await database.cardioDao.addGuidedPhase(
        CardioGuidedPhasesCompanion.insert(
          id: Value(phaseId),
          templateId: templateId,
          phaseNumber: 1,
          phaseType: 'warmup',
          createdAt: 110,
          updatedAt: 110,
        ),
      );
      final journeyId = newUuidV4();
      await database.cardioDao.createVirtualJourney(
        VirtualJourneysCompanion.insert(
          id: Value(journeyId),
          profileId: profileId,
          name: 'Cue journey',
          totalDistanceM: 100,
          createdAt: 120,
          updatedAt: 120,
        ),
      );
      final checkpointId = newUuidV4();
      await database.cardioDao.addJourneyCheckpoint(
        JourneyCheckpointsCompanion.insert(
          id: Value(checkpointId),
          journeyId: journeyId,
          checkpointNumber: 1,
          distanceM: 100,
          createdAt: 130,
          updatedAt: 130,
        ),
      );

      await expectLater(
        database.cardioDao.createAudioCueReference(
          AudioCueReferencesCompanion.insert(
            locale: 'en',
            triggerType: 'distance',
            mediaAssetId: assetId,
            guidedPhaseId: Value(phaseId),
            journeyCheckpointId: Value(checkpointId),
            createdAt: 140,
            updatedAt: 140,
          ),
        ),
        throwsA(anything),
      );
    },
  );

  test(
    'treadmill segments preserve order and cascade on physical session deletion',
    () async {
      final sessionId = newUuidV4();
      await database.cardioDao.createCardioSession(
        CardioSessionsCompanion.insert(
          id: Value(sessionId),
          profileId: profileId,
          activityType: 'run',
          status: 'completed',
          startedAt: 100,
          createdAt: 100,
          updatedAt: 100,
        ),
      );
      final firstId = newUuidV4();
      final secondId = newUuidV4();
      await database.cardioDao.addTreadmillSegment(
        TreadmillSegmentsCompanion.insert(
          id: Value(firstId),
          cardioSessionId: sessionId,
          segmentNumber: 1,
          startedAt: 100,
          durationMs: 60000,
          createdAt: 100,
          updatedAt: 100,
        ),
      );
      await database.cardioDao.addTreadmillSegment(
        TreadmillSegmentsCompanion.insert(
          id: Value(secondId),
          cardioSessionId: sessionId,
          segmentNumber: 2,
          startedAt: 160,
          durationMs: 60000,
          createdAt: 160,
          updatedAt: 160,
        ),
      );
      expect(
        (await database.cardioDao.getTreadmillSegments(
          sessionId,
        )).map((segment) => segment.id),
        [firstId, secondId],
      );

      await database.customStatement(
        'DELETE FROM cardio_sessions WHERE id = ?',
        [sessionId],
      );
      expect(await database.cardioDao.getTreadmillSegments(sessionId), isEmpty);
      expect(await database.cardioDao.getTreadmillSegment(firstId), isNull);
      expect(await database.cardioDao.getTreadmillSegment(secondId), isNull);
    },
  );

  test(
    'media assets and cardio sessions support soft delete and restore',
    () async {
      final assetId = await _createMediaAsset(database, 'unreferenced-asset');
      expect(await database.mediaDao.softDeleteAsset(assetId, 100), 1);
      expect((await database.mediaDao.getAsset(assetId))!.deletedAt, 100);
      expect(await database.mediaDao.restoreAsset(assetId, 110), 1);
      expect((await database.mediaDao.getAsset(assetId))!.deletedAt, isNull);

      final sessionId = newUuidV4();
      await database.cardioDao.createCardioSession(
        CardioSessionsCompanion.insert(
          id: Value(sessionId),
          profileId: profileId,
          activityType: 'walk',
          status: 'completed',
          startedAt: 200,
          createdAt: 200,
          updatedAt: 200,
        ),
      );
      expect(
        await database.cardioDao.softDeleteCardioSession(sessionId, 210),
        1,
      );
      expect(
        await database.cardioDao.getCardioSessionsForProfile(profileId),
        isEmpty,
      );
      expect(await database.cardioDao.restoreCardioSession(sessionId, 220), 1);
      expect(
        (await database.cardioDao.getCardioSessionsForProfile(
          profileId,
        )).single.id,
        sessionId,
      );
    },
  );
}

Future<String> _createMediaAsset(AppDatabase database, String identity) async {
  final blobId = newUuidV4();
  await database.mediaDao.createBlob(
    MediaBlobsCompanion.insert(
      id: Value(blobId),
      contentHash: 'sha256-$identity',
      relativePath: 'media/$identity.jpg',
      mimeType: 'image/jpeg',
      fileSizeBytes: 100,
      integrityStatus: 'verified',
      createdAt: 10,
      updatedAt: 10,
    ),
  );
  final assetId = newUuidV4();
  await database.mediaDao.createAsset(
    MediaAssetsCompanion.insert(
      id: Value(assetId),
      mediaKind: 'photo',
      originalBlobId: blobId,
      compressionStatus: 'none',
      createdAt: 20,
      updatedAt: 20,
    ),
  );
  return assetId;
}

Future<String> _insertExtraProfile(AppDatabase database) async {
  await database.customStatement('PRAGMA ignore_check_constraints = ON');
  final id = newUuidV4();
  await database.profileDao.insertProfile(
    AppProfilesCompanion.insert(
      id: Value(id),
      singletonKey: 2,
      displayName: 'Second profile',
      preferredLanguage: 'en',
      preferredWeightUnit: 'kg',
      preferredDistanceUnit: 'km',
      createdAt: 1,
      updatedAt: 1,
    ),
  );
  await database.customStatement('PRAGMA ignore_check_constraints = OFF');
  return id;
}
