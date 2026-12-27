import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/uuid.dart';

part 'media_dao.g.dart';

@DriftAccessor(
  tables: [
    MediaBlobs,
    MediaAssets,
    MediaThumbnails,
    ExerciseMedia,
    ProgressPhotos,
    VirtualJourneys,
    JourneyCheckpoints,
    AudioCueReferences,
  ],
)
class MediaDao extends DatabaseAccessor<AppDatabase> with _$MediaDaoMixin {
  MediaDao(super.db);

  Future<int> createBlob(MediaBlobsCompanion blob) => transaction(() async {
    _validateOptionalId(blob.id);
    return into(mediaBlobs).insert(blob);
  });

  Future<MediaBlob?> getBlob(String id) =>
      (select(mediaBlobs)..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<MediaBlob?> getBlobByContentHash(String contentHash) => (select(
    mediaBlobs,
  )..where((row) => row.contentHash.equals(contentHash))).getSingleOrNull();

  Future<bool> updateBlob(MediaBlob blob) => transaction(() async {
    requireCanonicalUuidV4(blob.id, 'id');
    final previous = await (select(
      mediaBlobs,
    )..where((row) => row.id.equals(blob.id))).getSingleOrNull();
    if (previous == null) return false;
    _requireTimestampNotBefore(blob.updatedAt, previous.updatedAt);
    return update(mediaBlobs).replace(blob);
  });

  Future<int> softDeleteBlob(String id, int deletedAt) => transaction(() async {
    requireCanonicalUuidV4(id, 'id');
    await _requireBlobUnreferenced(id);
    final blob =
        await (select(mediaBlobs)
              ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
            .getSingleOrNull();
    if (blob == null) return 0;
    _requireTimestampNotBefore(deletedAt, blob.updatedAt);
    return (update(mediaBlobs)..where((row) => row.id.equals(id))).write(
      MediaBlobsCompanion(
        updatedAt: Value(deletedAt),
        deletedAt: Value(deletedAt),
      ),
    );
  });

  Future<int> restoreBlob(String id, int updatedAt) => transaction(() async {
    requireCanonicalUuidV4(id, 'id');
    final blob =
        await (select(mediaBlobs)
              ..where((row) => row.id.equals(id) & row.deletedAt.isNotNull()))
            .getSingleOrNull();
    if (blob == null) return 0;
    _requireTimestampNotBefore(updatedAt, blob.updatedAt);
    return (update(mediaBlobs)..where((row) => row.id.equals(id))).write(
      MediaBlobsCompanion(
        updatedAt: Value(updatedAt),
        deletedAt: const Value(null),
      ),
    );
  });

  Future<int> createAsset(MediaAssetsCompanion asset) => transaction(() async {
    _validateOptionalId(asset.id);
    await _requireActiveBlob(asset.originalBlobId.value);
    if (asset.compressedBlobId.present &&
        asset.compressedBlobId.value != null) {
      final compressed = asset.compressedBlobId.value!;
      if (compressed == asset.originalBlobId.value) {
        throw ArgumentError('Compressed and original blobs must differ.');
      }
      await _requireActiveBlob(compressed);
    }
    return into(mediaAssets).insert(asset);
  });

  Future<MediaAsset?> getAsset(String id) => (select(
    mediaAssets,
  )..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<List<MediaAsset>> getActiveAssets() =>
      (select(mediaAssets)..where((row) => row.deletedAt.isNull())).get();

  Future<bool> updateAsset(MediaAsset asset) => transaction(() async {
    requireCanonicalUuidV4(asset.id, 'id');
    final previous = await (select(
      mediaAssets,
    )..where((row) => row.id.equals(asset.id))).getSingleOrNull();
    if (previous == null) return false;
    _requireTimestampNotBefore(asset.updatedAt, previous.updatedAt);
    await _requireActiveBlob(asset.originalBlobId);
    if (asset.compressedBlobId == asset.originalBlobId) {
      throw ArgumentError('Compressed and original blobs must differ.');
    }
    if (asset.compressedBlobId != null) {
      await _requireActiveBlob(asset.compressedBlobId!);
    }
    return update(mediaAssets).replace(asset);
  });

  Future<int> softDeleteAsset(String id, int deletedAt) =>
      transaction(() async {
        requireCanonicalUuidV4(id, 'id');
        await _requireAssetUnreferenced(id);
        final asset =
            await (select(mediaAssets)
                  ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
                .getSingleOrNull();
        if (asset == null) return 0;
        _requireTimestampNotBefore(deletedAt, asset.updatedAt);
        return (update(mediaAssets)..where((row) => row.id.equals(id))).write(
          MediaAssetsCompanion(
            updatedAt: Value(deletedAt),
            deletedAt: Value(deletedAt),
          ),
        );
      });

  Future<int> restoreAsset(String id, int updatedAt) => transaction(() async {
    requireCanonicalUuidV4(id, 'id');
    final asset =
        await (select(mediaAssets)
              ..where((row) => row.id.equals(id) & row.deletedAt.isNotNull()))
            .getSingleOrNull();
    if (asset == null) return 0;
    _requireTimestampNotBefore(updatedAt, asset.updatedAt);
    await _requireActiveBlob(asset.originalBlobId);
    return (update(mediaAssets)..where((row) => row.id.equals(id))).write(
      MediaAssetsCompanion(
        updatedAt: Value(updatedAt),
        deletedAt: const Value(null),
      ),
    );
  });

  Future<int> createThumbnail(MediaThumbnailsCompanion thumbnail) =>
      transaction(() async {
        _validateOptionalId(thumbnail.id);
        await _requireActiveAsset(thumbnail.mediaAssetId.value);
        await _requireActiveBlob(thumbnail.blobId.value);
        return into(mediaThumbnails).insert(thumbnail);
      });

  Future<MediaThumbnail?> getThumbnail(String id) => (select(
    mediaThumbnails,
  )..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<List<MediaThumbnail>> getThumbnailsForAsset(String assetId) =>
      (select(mediaThumbnails)
            ..where(
              (row) =>
                  row.mediaAssetId.equals(assetId) & row.deletedAt.isNull(),
            )
            ..orderBy([(row) => OrderingTerm.asc(row.createdAt)]))
          .get();

  Future<bool> updateThumbnail(MediaThumbnail thumbnail) =>
      transaction(() async {
        requireCanonicalUuidV4(thumbnail.id, 'id');
        final previous = await (select(
          mediaThumbnails,
        )..where((row) => row.id.equals(thumbnail.id))).getSingleOrNull();
        if (previous == null) return false;
        _requireTimestampNotBefore(thumbnail.updatedAt, previous.updatedAt);
        await _requireActiveAsset(thumbnail.mediaAssetId);
        await _requireActiveBlob(thumbnail.blobId);
        return update(mediaThumbnails).replace(thumbnail);
      });

  Future<int> softDeleteThumbnail(String id, int deletedAt) => transaction(
    () async {
      requireCanonicalUuidV4(id, 'id');
      final thumbnail =
          await (select(mediaThumbnails)
                ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
              .getSingleOrNull();
      if (thumbnail == null) return 0;
      _requireTimestampNotBefore(deletedAt, thumbnail.updatedAt);
      return (update(mediaThumbnails)..where((row) => row.id.equals(id))).write(
        MediaThumbnailsCompanion(
          updatedAt: Value(deletedAt),
          deletedAt: Value(deletedAt),
        ),
      );
    },
  );

  Future<int> restoreThumbnail(String id, int updatedAt) => transaction(
    () async {
      requireCanonicalUuidV4(id, 'id');
      final thumbnail =
          await (select(mediaThumbnails)
                ..where((row) => row.id.equals(id) & row.deletedAt.isNotNull()))
              .getSingleOrNull();
      if (thumbnail == null) return 0;
      _requireTimestampNotBefore(updatedAt, thumbnail.updatedAt);
      await _requireActiveAsset(thumbnail.mediaAssetId);
      await _requireActiveBlob(thumbnail.blobId);
      return (update(mediaThumbnails)..where((row) => row.id.equals(id))).write(
        MediaThumbnailsCompanion(
          updatedAt: Value(updatedAt),
          deletedAt: const Value(null),
        ),
      );
    },
  );

  Future<void> _requireActiveBlob(String id) async {
    requireCanonicalUuidV4(id, 'blobId');
    final blob =
        await (select(mediaBlobs)
              ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
            .getSingleOrNull();
    if (blob == null) {
      throw StateError('Blob $id does not exist or is deleted.');
    }
  }

  Future<void> _requireActiveAsset(String id) async {
    requireCanonicalUuidV4(id, 'mediaAssetId');
    final asset =
        await (select(mediaAssets)
              ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
            .getSingleOrNull();
    if (asset == null) {
      throw StateError('Media asset $id does not exist or is deleted.');
    }
  }

  Future<void> _requireBlobUnreferenced(String id) async {
    final asset =
        await (select(mediaAssets)..where(
              (row) =>
                  (row.originalBlobId.equals(id) |
                  row.compressedBlobId.equals(id)),
            ))
            .getSingleOrNull();
    if (asset != null) {
      throw StateError('Blob $id is referenced by a media asset.');
    }
    final thumbnail = await (select(
      mediaThumbnails,
    )..where((row) => row.blobId.equals(id))).getSingleOrNull();
    if (thumbnail != null) {
      throw StateError('Blob $id is referenced by a thumbnail.');
    }
  }

  Future<void> _requireAssetUnreferenced(String id) async {
    final thumbnail = await (select(
      mediaThumbnails,
    )..where((row) => row.mediaAssetId.equals(id))).getSingleOrNull();
    if (thumbnail != null) {
      throw StateError('Media asset $id is referenced by a thumbnail.');
    }
    final exercise = await (select(
      exerciseMedia,
    )..where((row) => row.mediaAssetId.equals(id))).getSingleOrNull();
    if (exercise != null) {
      throw StateError('Media asset $id is referenced by exercise media.');
    }
    final photo = await (select(
      progressPhotos,
    )..where((row) => row.mediaAssetId.equals(id))).getSingleOrNull();
    if (photo != null) {
      throw StateError('Media asset $id is referenced by a progress photo.');
    }
    final journey = await (select(
      virtualJourneys,
    )..where((row) => row.mediaAssetId.equals(id))).getSingleOrNull();
    if (journey != null) {
      throw StateError('Media asset $id is referenced by a virtual journey.');
    }
    final checkpoint = await (select(
      journeyCheckpoints,
    )..where((row) => row.mediaAssetId.equals(id))).getSingleOrNull();
    if (checkpoint != null) {
      throw StateError(
        'Media asset $id is referenced by a journey checkpoint.',
      );
    }
    final cue = await (select(
      audioCueReferences,
    )..where((row) => row.mediaAssetId.equals(id))).getSingleOrNull();
    if (cue != null) {
      throw StateError('Media asset $id is referenced by an audio cue.');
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
