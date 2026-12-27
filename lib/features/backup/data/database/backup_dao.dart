import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/uuid.dart';

part 'backup_dao.g.dart';

enum BackupMergeDecision {
  uuidOnlyLocal,
  uuidOnlyImported,
  identicalPayload,
  keepLocal,
  keepImported,
  keepLocalTombstone,
  keepImportedTombstone,
  conflict,
}

@DriftAccessor(
  tables: [AppProfiles, BackupOperations, ImportConflicts, RecoverySnapshots],
)
class BackupDao extends DatabaseAccessor<AppDatabase> with _$BackupDaoMixin {
  BackupDao(super.db);

  Future<int> createOperation(BackupOperationsCompanion operation) =>
      transaction(() async {
        _validateOptionalId(operation.id);
        await _requireProfile(operation.profileId.value);
        if (operation.archiveRelativePath.present &&
            operation.archiveRelativePath.value != null) {
          validateAppRelativePath(operation.archiveRelativePath.value!);
        }
        return into(backupOperations).insert(operation);
      });

  Future<BackupOperation?> getOperation(String id) => (select(
    backupOperations,
  )..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<List<BackupOperation>> getOperationsForProfile(String profileId) =>
      (select(backupOperations)
            ..where(
              (row) => row.profileId.equals(profileId) & row.deletedAt.isNull(),
            )
            ..orderBy([
              (row) => OrderingTerm.desc(row.startedAt),
              (row) => OrderingTerm.desc(row.createdAt),
            ]))
          .get();

  Future<bool> updateOperation(BackupOperation operation) =>
      transaction(() async {
        requireCanonicalUuidV4(operation.id, 'id');
        final previous = await (select(
          backupOperations,
        )..where((row) => row.id.equals(operation.id))).getSingleOrNull();
        if (previous == null) return false;
        _requireTimestampNotBefore(operation.updatedAt, previous.updatedAt);
        await _requireProfile(operation.profileId);
        if (operation.archiveRelativePath != null) {
          validateAppRelativePath(operation.archiveRelativePath!);
        }
        return update(backupOperations).replace(operation);
      });

  Future<int> softDeleteOperation(String id, int deletedAt) =>
      transaction(() async {
        requireCanonicalUuidV4(id, 'id');
        final operation =
            await (select(backupOperations)
                  ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
                .getSingleOrNull();
        if (operation == null) return 0;
        _requireTimestampNotBefore(deletedAt, operation.updatedAt);
        return (update(
          backupOperations,
        )..where((row) => row.id.equals(id))).write(
          BackupOperationsCompanion(
            updatedAt: Value(deletedAt),
            deletedAt: Value(deletedAt),
          ),
        );
      });

  Future<int> restoreOperation(
    String id,
    int updatedAt,
  ) => transaction(() async {
    requireCanonicalUuidV4(id, 'id');
    final operation =
        await (select(backupOperations)
              ..where((row) => row.id.equals(id) & row.deletedAt.isNotNull()))
            .getSingleOrNull();
    if (operation == null) return 0;
    _requireTimestampNotBefore(updatedAt, operation.updatedAt);
    await _requireProfile(operation.profileId);
    return (update(backupOperations)..where((row) => row.id.equals(id))).write(
      BackupOperationsCompanion(
        updatedAt: Value(updatedAt),
        deletedAt: const Value(null),
      ),
    );
  });

  Future<int> stageConflict({
    required String operationId,
    required String entityType,
    required String entityId,
    required String candidateSource,
    required String candidatePayloadJson,
    required String payloadHash,
    required String localResolutionStatus,
    int? liveRecordUpdatedAt,
    int? tombstoneDeletedAt,
    required int createdAt,
    required int updatedAt,
  }) => transaction(() async {
    await _requireOperation(operationId);
    if (candidateSource != 'local' && candidateSource != 'imported') {
      throw ArgumentError.value(
        candidateSource,
        'candidateSource',
        'Must be local or imported.',
      );
    }
    canonicalPayloadJson(candidatePayloadJson);
    requireCanonicalUuidV4(entityId, 'entityId');
    return into(importConflicts).insert(
      ImportConflictsCompanion.insert(
        operationId: operationId,
        entityType: entityType,
        entityId: entityId,
        candidateSource: candidateSource,
        candidatePayloadJson: candidatePayloadJson,
        liveRecordUpdatedAt: Value(liveRecordUpdatedAt),
        tombstoneDeletedAt: Value(tombstoneDeletedAt),
        payloadHash: payloadHash,
        localResolutionStatus: localResolutionStatus,
        createdAt: createdAt,
        updatedAt: updatedAt,
      ),
    );
  });

  Future<void> stageConflictPair({
    required String operationId,
    required String entityType,
    required String entityId,
    required String localPayloadJson,
    required String importedPayloadJson,
    required String payloadHash,
    int? liveRecordUpdatedAt,
    int? tombstoneDeletedAt,
    required int createdAt,
  }) => transaction(() async {
    await stageConflict(
      operationId: operationId,
      entityType: entityType,
      entityId: entityId,
      candidateSource: 'local',
      candidatePayloadJson: localPayloadJson,
      payloadHash: payloadHash,
      localResolutionStatus: 'pending',
      liveRecordUpdatedAt: liveRecordUpdatedAt,
      tombstoneDeletedAt: tombstoneDeletedAt,
      createdAt: createdAt,
      updatedAt: createdAt,
    );
    await stageConflict(
      operationId: operationId,
      entityType: entityType,
      entityId: entityId,
      candidateSource: 'imported',
      candidatePayloadJson: importedPayloadJson,
      payloadHash: payloadHash,
      localResolutionStatus: 'pending',
      liveRecordUpdatedAt: liveRecordUpdatedAt,
      tombstoneDeletedAt: tombstoneDeletedAt,
      createdAt: createdAt,
      updatedAt: createdAt,
    );
  });

  Future<ImportConflict?> getConflict(String id) => (select(
    importConflicts,
  )..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<List<ImportConflict>> getConflictsForOperation(String operationId) =>
      (select(importConflicts)
            ..where(
              (row) =>
                  row.operationId.equals(operationId) & row.deletedAt.isNull(),
            )
            ..orderBy([
              (row) => OrderingTerm.asc(row.entityType),
              (row) => OrderingTerm.asc(row.entityId),
              (row) => OrderingTerm.asc(row.candidateSource),
            ]))
          .get();

  Future<bool> updateConflict(ImportConflict conflict) => transaction(() async {
    requireCanonicalUuidV4(conflict.id, 'id');
    final previous = await (select(
      importConflicts,
    )..where((row) => row.id.equals(conflict.id))).getSingleOrNull();
    if (previous == null) return false;
    _requireTimestampNotBefore(conflict.updatedAt, previous.updatedAt);
    await _requireOperation(conflict.operationId);
    if (conflict.candidateSource != 'local' &&
        conflict.candidateSource != 'imported') {
      throw ArgumentError.value(
        conflict.candidateSource,
        'candidateSource',
        'Must be local or imported.',
      );
    }
    canonicalPayloadJson(conflict.candidatePayloadJson);
    return update(importConflicts).replace(conflict);
  });

  Future<int> softDeleteConflict(String id, int deletedAt) => transaction(
    () async {
      requireCanonicalUuidV4(id, 'id');
      final conflict =
          await (select(importConflicts)
                ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
              .getSingleOrNull();
      if (conflict == null) return 0;
      _requireTimestampNotBefore(deletedAt, conflict.updatedAt);
      return (update(importConflicts)..where((row) => row.id.equals(id))).write(
        ImportConflictsCompanion(
          updatedAt: Value(deletedAt),
          deletedAt: Value(deletedAt),
        ),
      );
    },
  );

  Future<int> restoreConflict(String id, int updatedAt) => transaction(
    () async {
      requireCanonicalUuidV4(id, 'id');
      final conflict =
          await (select(importConflicts)
                ..where((row) => row.id.equals(id) & row.deletedAt.isNotNull()))
              .getSingleOrNull();
      if (conflict == null) return 0;
      _requireTimestampNotBefore(updatedAt, conflict.updatedAt);
      await _requireOperation(conflict.operationId);
      return (update(importConflicts)..where((row) => row.id.equals(id))).write(
        ImportConflictsCompanion(
          updatedAt: Value(updatedAt),
          deletedAt: const Value(null),
        ),
      );
    },
  );

  Future<int> createSnapshot(RecoverySnapshotsCompanion snapshot) =>
      transaction(() async {
        _validateOptionalId(snapshot.id);
        await _requireOperation(snapshot.operationId.value);
        validateAppRelativePath(snapshot.databaseRelativePath.value);
        return into(recoverySnapshots).insert(snapshot);
      });

  Future<RecoverySnapshot?> getSnapshot(String id) => (select(
    recoverySnapshots,
  )..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<List<RecoverySnapshot>> getSnapshotsForOperation(String operationId) =>
      (select(recoverySnapshots)
            ..where(
              (row) =>
                  row.operationId.equals(operationId) & row.deletedAt.isNull(),
            )
            ..orderBy([(row) => OrderingTerm.desc(row.createdAt)]))
          .get();

  Future<bool> updateSnapshot(RecoverySnapshot snapshot) =>
      transaction(() async {
        requireCanonicalUuidV4(snapshot.id, 'id');
        final previous = await (select(
          recoverySnapshots,
        )..where((row) => row.id.equals(snapshot.id))).getSingleOrNull();
        if (previous == null) return false;
        _requireTimestampNotBefore(snapshot.updatedAt, previous.updatedAt);
        await _requireOperation(snapshot.operationId);
        validateAppRelativePath(snapshot.databaseRelativePath);
        return update(recoverySnapshots).replace(snapshot);
      });

  Future<int> verifySnapshot(String id, int updatedAt) => transaction(() async {
    requireCanonicalUuidV4(id, 'id');
    final snapshot =
        await (select(recoverySnapshots)
              ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
            .getSingleOrNull();
    if (snapshot == null) return 0;
    _requireTimestampNotBefore(updatedAt, snapshot.updatedAt);
    return (update(recoverySnapshots)..where((row) => row.id.equals(id))).write(
      RecoverySnapshotsCompanion(
        verified: const Value(1),
        updatedAt: Value(updatedAt),
      ),
    );
  });

  Future<int> softDeleteSnapshot(String id, int deletedAt) =>
      transaction(() async {
        requireCanonicalUuidV4(id, 'id');
        final snapshot =
            await (select(recoverySnapshots)
                  ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
                .getSingleOrNull();
        if (snapshot == null) return 0;
        _requireTimestampNotBefore(deletedAt, snapshot.updatedAt);
        return (update(
          recoverySnapshots,
        )..where((row) => row.id.equals(id))).write(
          RecoverySnapshotsCompanion(
            updatedAt: Value(deletedAt),
            deletedAt: Value(deletedAt),
          ),
        );
      });

  Future<int> restoreSnapshot(
    String id,
    int updatedAt,
  ) => transaction(() async {
    requireCanonicalUuidV4(id, 'id');
    final snapshot =
        await (select(recoverySnapshots)
              ..where((row) => row.id.equals(id) & row.deletedAt.isNotNull()))
            .getSingleOrNull();
    if (snapshot == null) return 0;
    _requireTimestampNotBefore(updatedAt, snapshot.updatedAt);
    await _requireOperation(snapshot.operationId);
    return (update(recoverySnapshots)..where((row) => row.id.equals(id))).write(
      RecoverySnapshotsCompanion(
        updatedAt: Value(updatedAt),
        deletedAt: const Value(null),
      ),
    );
  });

  String rewriteImportedProfilePayload({
    required String payloadJson,
    required String importedProfileId,
    required String canonicalProfileId,
  }) {
    final decoded = jsonDecode(payloadJson);
    final rewritten = _rewriteProfileValue(
      decoded,
      importedProfileId,
      canonicalProfileId,
    );
    return canonicalPayloadJson(jsonEncode(rewritten));
  }

  String canonicalPayloadJson(String payloadJson) {
    final decoded = jsonDecode(payloadJson);
    if (decoded is! Map<String, dynamic> &&
        decoded is! List &&
        decoded is! String &&
        decoded is! num &&
        decoded is! bool &&
        decoded != null) {
      throw ArgumentError.value(payloadJson, 'payloadJson', 'Invalid JSON.');
    }
    return jsonEncode(_canonicalizeJson(decoded));
  }

  BackupMergeDecision decideMerge({
    String? localPayloadJson,
    String? importedPayloadJson,
    int? localUpdatedAt,
    int? importedUpdatedAt,
    int? localDeletedAt,
    int? importedDeletedAt,
    int? exportTimestamp,
  }) {
    if (localPayloadJson == null && importedPayloadJson == null) {
      throw ArgumentError('At least one merge candidate is required.');
    }
    if (localPayloadJson == null) return BackupMergeDecision.uuidOnlyImported;
    if (importedPayloadJson == null) return BackupMergeDecision.uuidOnlyLocal;

    final localCanonical = canonicalPayloadJson(localPayloadJson);
    final importedCanonical = canonicalPayloadJson(importedPayloadJson);

    if (localDeletedAt != null || importedDeletedAt != null) {
      if (localDeletedAt != null && importedDeletedAt != null) {
        if (localDeletedAt > importedDeletedAt) {
          return BackupMergeDecision.keepLocalTombstone;
        }
        if (importedDeletedAt > localDeletedAt) {
          return BackupMergeDecision.keepImportedTombstone;
        }
        return localCanonical == importedCanonical
            ? BackupMergeDecision.identicalPayload
            : BackupMergeDecision.conflict;
      }
      if (localDeletedAt != null) {
        if (importedUpdatedAt == null) {
          return BackupMergeDecision.keepLocalTombstone;
        }
        if (localDeletedAt > importedUpdatedAt) {
          return BackupMergeDecision.keepLocalTombstone;
        }
        if (importedUpdatedAt > localDeletedAt) {
          return BackupMergeDecision.keepImported;
        }
        return localCanonical == importedCanonical
            ? BackupMergeDecision.identicalPayload
            : BackupMergeDecision.conflict;
      }
      if (importedDeletedAt != null) {
        if (localUpdatedAt == null) {
          return BackupMergeDecision.keepImportedTombstone;
        }
        if (importedDeletedAt > localUpdatedAt) {
          return BackupMergeDecision.keepImportedTombstone;
        }
        if (localUpdatedAt > importedDeletedAt) {
          return BackupMergeDecision.keepLocal;
        }
        return localCanonical == importedCanonical
            ? BackupMergeDecision.identicalPayload
            : BackupMergeDecision.conflict;
      }
    }

    if (localCanonical == importedCanonical) {
      return BackupMergeDecision.identicalPayload;
    }
    if (localUpdatedAt == null && importedUpdatedAt == null) {
      return BackupMergeDecision.conflict;
    }
    if (localUpdatedAt == null) return BackupMergeDecision.keepImported;
    if (importedUpdatedAt == null) return BackupMergeDecision.keepLocal;
    if (localUpdatedAt > importedUpdatedAt) {
      return BackupMergeDecision.keepLocal;
    }
    if (importedUpdatedAt > localUpdatedAt) {
      return BackupMergeDecision.keepImported;
    }
    return BackupMergeDecision.conflict;
  }

  Future<void> _requireProfile(String id) async {
    final profile = await (select(
      appProfiles,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    if (profile == null) throw StateError('Profile $id does not exist.');
  }

  Future<void> _requireOperation(String id) async {
    requireCanonicalUuidV4(id, 'operationId');
    final operation =
        await (select(backupOperations)
              ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
            .getSingleOrNull();
    if (operation == null) {
      throw StateError('Backup operation $id does not exist or is deleted.');
    }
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

void validateAppRelativePath(String path) {
  if (path.isEmpty ||
      path.startsWith('/') ||
      path.startsWith(r'\') ||
      RegExp(r'^[A-Za-z]:').hasMatch(path)) {
    throw ArgumentError.value(path, 'path', 'Must be app-root-relative.');
  }
  final normalized = path.replaceAll(r'\', '/');
  if (normalized.split('/').any((segment) => segment == '..')) {
    throw ArgumentError.value(path, 'path', 'Path traversal is not allowed.');
  }
}

dynamic _canonicalizeJson(dynamic value) {
  if (value is Map) {
    final keys = value.keys.whereType<String>().toList()..sort();
    final result = <String, dynamic>{};
    for (final key in keys) {
      if (_isVolatileMergeTimestampKey(key)) continue;
      result[key] = _canonicalizeJson(value[key]);
    }
    return result;
  }
  if (value is List) {
    return value.map(_canonicalizeJson).toList();
  }
  return value;
}

bool _isVolatileMergeTimestampKey(String key) =>
    key == 'created_at' ||
    key == 'updated_at' ||
    key == 'deleted_at' ||
    key == 'createdAt' ||
    key == 'updatedAt' ||
    key == 'deletedAt';

dynamic _rewriteProfileValue(
  dynamic value,
  String importedProfileId,
  String canonicalProfileId,
) {
  if (value is Map) {
    final result = <String, dynamic>{};
    for (final entry in value.entries) {
      final key = entry.key.toString();
      final nested = _rewriteProfileValue(
        entry.value,
        importedProfileId,
        canonicalProfileId,
      );
      if ((key == 'profileId' ||
              key == 'profile_id' ||
              key.endsWith('_profile_id')) &&
          nested == importedProfileId) {
        result[key] = canonicalProfileId;
      } else {
        result[key] = nested;
      }
    }
    return result;
  }
  if (value is List) {
    return value
        .map(
          (item) =>
              _rewriteProfileValue(item, importedProfileId, canonicalProfileId),
        )
        .toList();
  }
  return value;
}
