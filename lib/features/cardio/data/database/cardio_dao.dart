import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/uuid.dart';

part 'cardio_dao.g.dart';

@DriftAccessor(
  tables: [
    AppProfiles,
    CardioGuidedTemplates,
    CardioGuidedPhases,
    WorkoutSessions,
    MediaAssets,
    VirtualJourneys,
    JourneyCheckpoints,
    CardioSessions,
    TreadmillSegments,
    AudioCueReferences,
  ],
)
class CardioDao extends DatabaseAccessor<AppDatabase> with _$CardioDaoMixin {
  CardioDao(super.db);

  Future<int> createGuidedTemplate(CardioGuidedTemplatesCompanion template) =>
      transaction(() async {
        _validateOptionalId(template.id);
        await _requireProfile(template.profileId.value);
        return into(cardioGuidedTemplates).insert(template);
      });

  Future<CardioGuidedTemplate?> getGuidedTemplate(String id) => (select(
    cardioGuidedTemplates,
  )..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<List<CardioGuidedTemplate>> getGuidedTemplatesForProfile(
    String profileId,
  ) =>
      (select(cardioGuidedTemplates)
            ..where(
              (row) => row.profileId.equals(profileId) & row.deletedAt.isNull(),
            )
            ..orderBy([
              (row) => OrderingTerm.desc(row.createdAt),
              (row) => OrderingTerm.asc(row.name),
            ]))
          .get();

  Future<bool> updateGuidedTemplate(CardioGuidedTemplate template) =>
      transaction(() async {
        requireCanonicalUuidV4(template.id, 'id');
        final previous = await (select(
          cardioGuidedTemplates,
        )..where((row) => row.id.equals(template.id))).getSingleOrNull();
        if (previous == null) return false;
        _requireTimestampNotBefore(template.updatedAt, previous.updatedAt);
        await _requireProfile(template.profileId);
        return update(cardioGuidedTemplates).replace(template);
      });

  Future<int> softDeleteGuidedTemplate(String id, int deletedAt) =>
      transaction(() async {
        final template = await _requireActiveTemplate(id);
        _requireTimestampNotBefore(deletedAt, template.updatedAt);
        return (update(
          cardioGuidedTemplates,
        )..where((row) => row.id.equals(id))).write(
          CardioGuidedTemplatesCompanion(
            updatedAt: Value(deletedAt),
            deletedAt: Value(deletedAt),
          ),
        );
      });

  Future<int> restoreGuidedTemplate(String id, int updatedAt) =>
      transaction(() async {
        requireCanonicalUuidV4(id, 'id');
        final template = await (select(
          cardioGuidedTemplates,
        )..where((row) => row.id.equals(id))).getSingleOrNull();
        if (template == null || template.deletedAt == null) return 0;
        _requireTimestampNotBefore(updatedAt, template.updatedAt);
        await _requireProfile(template.profileId);
        return (update(
          cardioGuidedTemplates,
        )..where((row) => row.id.equals(id))).write(
          CardioGuidedTemplatesCompanion(
            updatedAt: Value(updatedAt),
            deletedAt: const Value(null),
          ),
        );
      });

  Future<int> addGuidedPhase(CardioGuidedPhasesCompanion phase) =>
      transaction(() async {
        _validateOptionalId(phase.id);
        await _requireActiveTemplate(phase.templateId.value);
        return into(cardioGuidedPhases).insert(phase);
      });

  Future<CardioGuidedPhase?> getGuidedPhase(String id) => (select(
    cardioGuidedPhases,
  )..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<List<CardioGuidedPhase>> getGuidedPhases(String templateId) async {
    await _requireActiveTemplate(templateId);
    return (select(cardioGuidedPhases)
          ..where(
            (row) => row.templateId.equals(templateId) & row.deletedAt.isNull(),
          )
          ..orderBy([(row) => OrderingTerm.asc(row.phaseNumber)]))
        .get();
  }

  Future<bool> updateGuidedPhase(CardioGuidedPhase phase) =>
      transaction(() async {
        requireCanonicalUuidV4(phase.id, 'id');
        final previous = await (select(
          cardioGuidedPhases,
        )..where((row) => row.id.equals(phase.id))).getSingleOrNull();
        if (previous == null) return false;
        _requireTimestampNotBefore(phase.updatedAt, previous.updatedAt);
        await _requireActiveTemplate(phase.templateId);
        return update(cardioGuidedPhases).replace(phase);
      });

  Future<int> softDeleteGuidedPhase(String id, int deletedAt) =>
      transaction(() async {
        final phase = await _requireActivePhase(id);
        _requireTimestampNotBefore(deletedAt, phase.updatedAt);
        return (update(
          cardioGuidedPhases,
        )..where((row) => row.id.equals(id))).write(
          CardioGuidedPhasesCompanion(
            updatedAt: Value(deletedAt),
            deletedAt: Value(deletedAt),
          ),
        );
      });

  Future<int> restoreGuidedPhase(String id, int updatedAt) =>
      transaction(() async {
        requireCanonicalUuidV4(id, 'id');
        final phase = await (select(
          cardioGuidedPhases,
        )..where((row) => row.id.equals(id))).getSingleOrNull();
        if (phase == null || phase.deletedAt == null) return 0;
        _requireTimestampNotBefore(updatedAt, phase.updatedAt);
        await _requireActiveTemplate(phase.templateId);
        return (update(
          cardioGuidedPhases,
        )..where((row) => row.id.equals(id))).write(
          CardioGuidedPhasesCompanion(
            updatedAt: Value(updatedAt),
            deletedAt: const Value(null),
          ),
        );
      });

  Future<int> createVirtualJourney(VirtualJourneysCompanion journey) =>
      transaction(() async {
        _validateOptionalId(journey.id);
        await _requireProfile(journey.profileId.value);
        if (journey.mediaAssetId.present &&
            journey.mediaAssetId.value != null) {
          await _requireActiveMediaAsset(journey.mediaAssetId.value!);
        }
        return into(virtualJourneys).insert(journey);
      });

  Future<VirtualJourney?> getVirtualJourney(String id) => (select(
    virtualJourneys,
  )..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<List<VirtualJourney>> getJourneysForProfile(String profileId) =>
      (select(virtualJourneys)
            ..where(
              (row) => row.profileId.equals(profileId) & row.deletedAt.isNull(),
            )
            ..orderBy([
              (row) => OrderingTerm.desc(row.createdAt),
              (row) => OrderingTerm.asc(row.name),
            ]))
          .get();

  Future<bool> updateVirtualJourney(VirtualJourney journey) =>
      transaction(() async {
        requireCanonicalUuidV4(journey.id, 'id');
        final previous = await (select(
          virtualJourneys,
        )..where((row) => row.id.equals(journey.id))).getSingleOrNull();
        if (previous == null) return false;
        _requireTimestampNotBefore(journey.updatedAt, previous.updatedAt);
        await _requireProfile(journey.profileId);
        if (journey.mediaAssetId != null) {
          await _requireActiveMediaAsset(journey.mediaAssetId!);
        }
        return update(virtualJourneys).replace(journey);
      });

  Future<int> softDeleteVirtualJourney(String id, int deletedAt) =>
      _softDeleteVirtualJourney(id, deletedAt);

  Future<int> restoreVirtualJourney(String id, int updatedAt) =>
      _restoreVirtualJourney(id, updatedAt);

  Future<int> addJourneyCheckpoint(JourneyCheckpointsCompanion checkpoint) =>
      transaction(() async {
        _validateOptionalId(checkpoint.id);
        await _requireActiveJourney(checkpoint.journeyId.value);
        if (checkpoint.mediaAssetId.present &&
            checkpoint.mediaAssetId.value != null) {
          await _requireActiveMediaAsset(checkpoint.mediaAssetId.value!);
        }
        return into(journeyCheckpoints).insert(checkpoint);
      });

  Future<JourneyCheckpoint?> getJourneyCheckpoint(String id) => (select(
    journeyCheckpoints,
  )..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<List<JourneyCheckpoint>> getJourneyCheckpoints(String journeyId) =>
      (select(journeyCheckpoints)
            ..where(
              (row) => row.journeyId.equals(journeyId) & row.deletedAt.isNull(),
            )
            ..orderBy([(row) => OrderingTerm.asc(row.checkpointNumber)]))
          .get();

  Future<bool> updateJourneyCheckpoint(JourneyCheckpoint checkpoint) =>
      transaction(() async {
        requireCanonicalUuidV4(checkpoint.id, 'id');
        final previous = await (select(
          journeyCheckpoints,
        )..where((row) => row.id.equals(checkpoint.id))).getSingleOrNull();
        if (previous == null) return false;
        _requireTimestampNotBefore(checkpoint.updatedAt, previous.updatedAt);
        await _requireActiveJourney(checkpoint.journeyId);
        if (checkpoint.mediaAssetId != null) {
          await _requireActiveMediaAsset(checkpoint.mediaAssetId!);
        }
        return update(journeyCheckpoints).replace(checkpoint);
      });

  Future<int> softDeleteJourneyCheckpoint(String id, int deletedAt) =>
      transaction(() async {
        requireCanonicalUuidV4(id, 'id');
        final checkpoint =
            await (select(journeyCheckpoints)
                  ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
                .getSingleOrNull();
        if (checkpoint == null) return 0;
        _requireTimestampNotBefore(deletedAt, checkpoint.updatedAt);
        return (update(
          journeyCheckpoints,
        )..where((row) => row.id.equals(id))).write(
          JourneyCheckpointsCompanion(
            updatedAt: Value(deletedAt),
            deletedAt: Value(deletedAt),
          ),
        );
      });

  Future<int> restoreJourneyCheckpoint(String id, int updatedAt) => transaction(
    () async {
      requireCanonicalUuidV4(id, 'id');
      final checkpoint =
          await (select(journeyCheckpoints)
                ..where((row) => row.id.equals(id) & row.deletedAt.isNotNull()))
              .getSingleOrNull();
      if (checkpoint == null) return 0;
      _requireTimestampNotBefore(updatedAt, checkpoint.updatedAt);
      await _requireActiveJourney(checkpoint.journeyId);
      return (update(
        journeyCheckpoints,
      )..where((row) => row.id.equals(id))).write(
        JourneyCheckpointsCompanion(
          updatedAt: Value(updatedAt),
          deletedAt: const Value(null),
        ),
      );
    },
  );

  Future<int> createCardioSession(CardioSessionsCompanion session) =>
      transaction(() async {
        _validateOptionalId(session.id);
        await _requireProfile(session.profileId.value);
        await _validateCardioSessionLinks(
          profileId: session.profileId.value,
          workoutSessionId: session.workoutSessionId.present
              ? session.workoutSessionId.value
              : null,
          guidedTemplateId: session.guidedTemplateId.present
              ? session.guidedTemplateId.value
              : null,
          journeyId: session.journeyId.present ? session.journeyId.value : null,
        );
        return into(cardioSessions).insert(session);
      });

  Future<CardioSession?> getCardioSession(String id) => (select(
    cardioSessions,
  )..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<List<CardioSession>> getCardioSessionsForProfile(String profileId) =>
      (select(cardioSessions)
            ..where(
              (row) => row.profileId.equals(profileId) & row.deletedAt.isNull(),
            )
            ..orderBy([
              (row) => OrderingTerm.desc(row.startedAt),
              (row) => OrderingTerm.desc(row.createdAt),
            ]))
          .get();

  Future<bool> updateCardioSession(CardioSession session) =>
      transaction(() async {
        requireCanonicalUuidV4(session.id, 'id');
        final previous = await (select(
          cardioSessions,
        )..where((row) => row.id.equals(session.id))).getSingleOrNull();
        if (previous == null) return false;
        _requireTimestampNotBefore(session.updatedAt, previous.updatedAt);
        await _validateCardioSessionLinks(
          profileId: session.profileId,
          workoutSessionId: session.workoutSessionId,
          guidedTemplateId: session.guidedTemplateId,
          journeyId: session.journeyId,
        );
        return update(cardioSessions).replace(session);
      });

  Future<int> softDeleteCardioSession(String id, int deletedAt) =>
      _softDeleteCardioSession(id, deletedAt);

  Future<int> restoreCardioSession(String id, int updatedAt) =>
      _restoreCardioSession(id, updatedAt);

  Future<int> addTreadmillSegment(TreadmillSegmentsCompanion segment) =>
      transaction(() async {
        _validateOptionalId(segment.id);
        await _requireActiveCardioSession(segment.cardioSessionId.value);
        return into(treadmillSegments).insert(segment);
      });

  Future<TreadmillSegment?> getTreadmillSegment(String id) => (select(
    treadmillSegments,
  )..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<List<TreadmillSegment>> getTreadmillSegments(String cardioSessionId) =>
      (select(treadmillSegments)
            ..where(
              (row) =>
                  row.cardioSessionId.equals(cardioSessionId) &
                  row.deletedAt.isNull(),
            )
            ..orderBy([(row) => OrderingTerm.asc(row.segmentNumber)]))
          .get();

  Future<bool> updateTreadmillSegment(TreadmillSegment segment) =>
      transaction(() async {
        requireCanonicalUuidV4(segment.id, 'id');
        final previous = await (select(
          treadmillSegments,
        )..where((row) => row.id.equals(segment.id))).getSingleOrNull();
        if (previous == null) return false;
        _requireTimestampNotBefore(segment.updatedAt, previous.updatedAt);
        await _requireActiveCardioSession(segment.cardioSessionId);
        return update(treadmillSegments).replace(segment);
      });

  Future<int> softDeleteTreadmillSegment(String id, int deletedAt) =>
      transaction(() async {
        requireCanonicalUuidV4(id, 'id');
        final segment =
            await (select(treadmillSegments)
                  ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
                .getSingleOrNull();
        if (segment == null) return 0;
        _requireTimestampNotBefore(deletedAt, segment.updatedAt);
        return (update(
          treadmillSegments,
        )..where((row) => row.id.equals(id))).write(
          TreadmillSegmentsCompanion(
            updatedAt: Value(deletedAt),
            deletedAt: Value(deletedAt),
          ),
        );
      });

  Future<int> restoreTreadmillSegment(
    String id,
    int updatedAt,
  ) => transaction(() async {
    requireCanonicalUuidV4(id, 'id');
    final segment =
        await (select(treadmillSegments)
              ..where((row) => row.id.equals(id) & row.deletedAt.isNotNull()))
            .getSingleOrNull();
    if (segment == null) return 0;
    _requireTimestampNotBefore(updatedAt, segment.updatedAt);
    await _requireActiveCardioSession(segment.cardioSessionId);
    return (update(treadmillSegments)..where((row) => row.id.equals(id))).write(
      TreadmillSegmentsCompanion(
        updatedAt: Value(updatedAt),
        deletedAt: const Value(null),
      ),
    );
  });

  Future<int> createAudioCueReference(AudioCueReferencesCompanion cue) =>
      transaction(() async {
        _validateOptionalId(cue.id);
        await _requireActiveMediaAsset(cue.mediaAssetId.value);
        final guided = cue.guidedPhaseId.present
            ? cue.guidedPhaseId.value
            : null;
        final checkpoint = cue.journeyCheckpointId.present
            ? cue.journeyCheckpointId.value
            : null;
        if ((guided == null) == (checkpoint == null)) {
          throw ArgumentError('Audio cue must reference exactly one parent.');
        }
        if (guided != null) await _requireActiveGuidedPhase(guided);
        if (checkpoint != null) await _requireActiveCheckpoint(checkpoint);
        return into(audioCueReferences).insert(cue);
      });

  Future<AudioCueReference?> getAudioCueReference(String id) => (select(
    audioCueReferences,
  )..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<bool> updateAudioCueReference(AudioCueReference cue) =>
      transaction(() async {
        requireCanonicalUuidV4(cue.id, 'id');
        final previous = await (select(
          audioCueReferences,
        )..where((row) => row.id.equals(cue.id))).getSingleOrNull();
        if (previous == null) return false;
        _requireTimestampNotBefore(cue.updatedAt, previous.updatedAt);
        if ((cue.guidedPhaseId == null) == (cue.journeyCheckpointId == null)) {
          throw ArgumentError('Audio cue must reference exactly one parent.');
        }
        await _requireActiveMediaAsset(cue.mediaAssetId);
        if (cue.guidedPhaseId != null) {
          await _requireActiveGuidedPhase(cue.guidedPhaseId!);
        }
        if (cue.journeyCheckpointId != null) {
          await _requireActiveCheckpoint(cue.journeyCheckpointId!);
        }
        return update(audioCueReferences).replace(cue);
      });

  Future<int> softDeleteAudioCueReference(String id, int deletedAt) =>
      transaction(() async {
        requireCanonicalUuidV4(id, 'id');
        final cue =
            await (select(audioCueReferences)
                  ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
                .getSingleOrNull();
        if (cue == null) return 0;
        _requireTimestampNotBefore(deletedAt, cue.updatedAt);
        return (update(
          audioCueReferences,
        )..where((row) => row.id.equals(id))).write(
          AudioCueReferencesCompanion(
            updatedAt: Value(deletedAt),
            deletedAt: Value(deletedAt),
          ),
        );
      });

  Future<int> restoreAudioCueReference(String id, int updatedAt) => transaction(
    () async {
      requireCanonicalUuidV4(id, 'id');
      final cue =
          await (select(audioCueReferences)
                ..where((row) => row.id.equals(id) & row.deletedAt.isNotNull()))
              .getSingleOrNull();
      if (cue == null) return 0;
      _requireTimestampNotBefore(updatedAt, cue.updatedAt);
      await _requireActiveMediaAsset(cue.mediaAssetId);
      if (cue.guidedPhaseId != null) {
        await _requireActiveGuidedPhase(cue.guidedPhaseId!);
      }
      if (cue.journeyCheckpointId != null) {
        await _requireActiveCheckpoint(cue.journeyCheckpointId!);
      }
      return (update(
        audioCueReferences,
      )..where((row) => row.id.equals(id))).write(
        AudioCueReferencesCompanion(
          updatedAt: Value(updatedAt),
          deletedAt: const Value(null),
        ),
      );
    },
  );

  Future<VirtualJourney> _requireActiveJourney(String id) async {
    requireCanonicalUuidV4(id, 'journeyId');
    final journey =
        await (select(virtualJourneys)
              ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
            .getSingleOrNull();
    if (journey == null) {
      throw StateError('Virtual journey $id does not exist or is deleted.');
    }
    return journey;
  }

  Future<int> _softDeleteVirtualJourney(String id, int deletedAt) =>
      transaction(() async {
        requireCanonicalUuidV4(id, 'id');
        final journey =
            await (select(virtualJourneys)
                  ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
                .getSingleOrNull();
        if (journey == null) return 0;
        _requireTimestampNotBefore(deletedAt, journey.updatedAt);
        return (update(
          virtualJourneys,
        )..where((row) => row.id.equals(id))).write(
          VirtualJourneysCompanion(
            updatedAt: Value(deletedAt),
            deletedAt: Value(deletedAt),
          ),
        );
      });

  Future<int> _restoreVirtualJourney(String id, int updatedAt) => transaction(
    () async {
      requireCanonicalUuidV4(id, 'id');
      final journey =
          await (select(virtualJourneys)
                ..where((row) => row.id.equals(id) & row.deletedAt.isNotNull()))
              .getSingleOrNull();
      if (journey == null) return 0;
      _requireTimestampNotBefore(updatedAt, journey.updatedAt);
      await _requireProfile(journey.profileId);
      return (update(virtualJourneys)..where((row) => row.id.equals(id))).write(
        VirtualJourneysCompanion(
          updatedAt: Value(updatedAt),
          deletedAt: const Value(null),
        ),
      );
    },
  );

  Future<CardioSession> _requireActiveCardioSession(String id) async {
    requireCanonicalUuidV4(id, 'cardioSessionId');
    final session =
        await (select(cardioSessions)
              ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
            .getSingleOrNull();
    if (session == null) {
      throw StateError('Cardio session $id does not exist or is deleted.');
    }
    return session;
  }

  Future<int> _softDeleteCardioSession(String id, int deletedAt) => transaction(
    () async {
      requireCanonicalUuidV4(id, 'id');
      final session =
          await (select(cardioSessions)
                ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
              .getSingleOrNull();
      if (session == null) return 0;
      _requireTimestampNotBefore(deletedAt, session.updatedAt);
      return (update(cardioSessions)..where((row) => row.id.equals(id))).write(
        CardioSessionsCompanion(
          updatedAt: Value(deletedAt),
          deletedAt: Value(deletedAt),
        ),
      );
    },
  );

  Future<int> _restoreCardioSession(String id, int updatedAt) => transaction(
    () async {
      requireCanonicalUuidV4(id, 'id');
      final session =
          await (select(cardioSessions)
                ..where((row) => row.id.equals(id) & row.deletedAt.isNotNull()))
              .getSingleOrNull();
      if (session == null) return 0;
      _requireTimestampNotBefore(updatedAt, session.updatedAt);
      await _validateCardioSessionLinks(
        profileId: session.profileId,
        workoutSessionId: session.workoutSessionId,
        guidedTemplateId: session.guidedTemplateId,
        journeyId: session.journeyId,
      );
      return (update(cardioSessions)..where((row) => row.id.equals(id))).write(
        CardioSessionsCompanion(
          updatedAt: Value(updatedAt),
          deletedAt: const Value(null),
        ),
      );
    },
  );

  Future<void> _validateCardioSessionLinks({
    required String profileId,
    required String? workoutSessionId,
    required String? guidedTemplateId,
    required String? journeyId,
  }) async {
    if (workoutSessionId != null) {
      final session = await (select(
        workoutSessions,
      )..where((row) => row.id.equals(workoutSessionId))).getSingleOrNull();
      if (session == null) throw StateError('Workout session does not exist.');
      if (session.profileId != profileId) {
        throw StateError('Cardio session must match workout session owner.');
      }
    }
    if (guidedTemplateId != null) {
      final template = await (select(
        cardioGuidedTemplates,
      )..where((row) => row.id.equals(guidedTemplateId))).getSingleOrNull();
      if (template == null) {
        throw StateError('Guided template does not exist.');
      }
      if (template.profileId != profileId) {
        throw StateError('Cardio session must match guided template owner.');
      }
    }
    if (journeyId != null) {
      final journey = await (select(
        virtualJourneys,
      )..where((row) => row.id.equals(journeyId))).getSingleOrNull();
      if (journey == null) throw StateError('Virtual journey does not exist.');
      if (journey.profileId != profileId) {
        throw StateError('Cardio session must match virtual journey owner.');
      }
    }
  }

  Future<void> _requireActiveMediaAsset(String id) async {
    requireCanonicalUuidV4(id, 'mediaAssetId');
    final asset =
        await (select(mediaAssets)
              ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
            .getSingleOrNull();
    if (asset == null) {
      throw StateError('Media asset $id does not exist or is deleted.');
    }
  }

  Future<void> _requireActiveGuidedPhase(String id) async {
    requireCanonicalUuidV4(id, 'guidedPhaseId');
    final phase =
        await (select(cardioGuidedPhases)
              ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
            .getSingleOrNull();
    if (phase == null) {
      throw StateError('Guided phase $id does not exist or is deleted.');
    }
  }

  Future<void> _requireActiveCheckpoint(String id) async {
    requireCanonicalUuidV4(id, 'journeyCheckpointId');
    final checkpoint =
        await (select(journeyCheckpoints)
              ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
            .getSingleOrNull();
    if (checkpoint == null) {
      throw StateError('Journey checkpoint $id does not exist or is deleted.');
    }
  }

  Future<void> _requireProfile(String id) async {
    final profile = await (select(
      appProfiles,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    if (profile == null) throw StateError('Profile $id does not exist.');
  }

  Future<CardioGuidedTemplate> _requireActiveTemplate(String id) async {
    requireCanonicalUuidV4(id, 'templateId');
    final template =
        await (select(cardioGuidedTemplates)
              ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
            .getSingleOrNull();
    if (template == null) {
      throw StateError('Guided template $id does not exist or is deleted.');
    }
    return template;
  }

  Future<CardioGuidedPhase> _requireActivePhase(String id) async {
    requireCanonicalUuidV4(id, 'id');
    final phase =
        await (select(cardioGuidedPhases)
              ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
            .getSingleOrNull();
    if (phase == null) {
      throw StateError('Guided phase $id does not exist or is deleted.');
    }
    await _requireActiveTemplate(phase.templateId);
    return phase;
  }
}

void _validateOptionalId(Value<String> id) {
  if (id.present) requireCanonicalUuidV4(id.value, 'id');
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
