import 'package:drift/drift.dart' show Value;

import '../../../../core/database/app_database.dart' as db;
import '../../domain/entities/media_asset.dart';
import '../../domain/entities/media_blob.dart';
import '../../domain/entities/media_thumbnail.dart';
import '../../domain/value_objects/media_compression_status.dart';
import '../../domain/value_objects/media_integrity_status.dart';

final class MediaMapper {
  const MediaMapper();

  MediaBlob toDomainBlob(db.MediaBlob model) => MediaBlob(
    id: model.id,
    contentHash: model.contentHash,
    relativePath: model.relativePath,
    mimeType: model.mimeType,
    codec: model.codec,
    width: model.width,
    height: model.height,
    durationMs: model.durationMs,
    fileSizeBytes: model.fileSizeBytes,
    integrityStatus: MediaIntegrityStatus.fromValue(model.integrityStatus),
    createdAt: model.createdAt,
    updatedAt: model.updatedAt,
    deletedAt: model.deletedAt,
  );

  db.MediaBlob toDatabaseBlob(MediaBlob entity) => db.MediaBlob(
    id: entity.id,
    contentHash: entity.contentHash,
    relativePath: entity.relativePath,
    mimeType: entity.mimeType,
    codec: entity.codec,
    fileSizeBytes: entity.fileSizeBytes,
    width: entity.width,
    height: entity.height,
    durationMs: entity.durationMs,
    integrityStatus: entity.integrityStatus.value,
    createdAt: entity.createdAt,
    updatedAt: entity.updatedAt,
    deletedAt: entity.deletedAt,
  );

  db.MediaBlobsCompanion toBlobCompanion(MediaBlob entity) =>
      db.MediaBlobsCompanion(
        id: Value(entity.id),
        contentHash: Value(entity.contentHash),
        relativePath: Value(entity.relativePath),
        mimeType: Value(entity.mimeType),
        codec: Value(entity.codec),
        fileSizeBytes: Value(entity.fileSizeBytes),
        width: Value(entity.width),
        height: Value(entity.height),
        durationMs: Value(entity.durationMs),
        integrityStatus: Value(entity.integrityStatus.value),
        createdAt: Value(entity.createdAt),
        updatedAt: Value(entity.updatedAt),
        deletedAt: Value(entity.deletedAt),
      );

  MediaAsset toDomainAsset(db.MediaAsset model) => MediaAsset(
    id: model.id,
    mediaKind: model.mediaKind,
    originalBlobId: model.originalBlobId,
    compressedBlobId: model.compressedBlobId,
    capturedAt: model.capturedAt,
    compressionStatus: MediaCompressionStatus.fromValue(
      model.compressionStatus,
    ),
    compressionError: model.compressionError,
    createdAt: model.createdAt,
    updatedAt: model.updatedAt,
    deletedAt: model.deletedAt,
  );

  db.MediaAsset toDatabaseAsset(MediaAsset entity) => db.MediaAsset(
    id: entity.id,
    mediaKind: entity.mediaKind,
    originalBlobId: entity.originalBlobId,
    compressedBlobId: entity.compressedBlobId,
    capturedAt: entity.capturedAt,
    compressionStatus: entity.compressionStatus.value,
    compressionError: entity.compressionError,
    createdAt: entity.createdAt,
    updatedAt: entity.updatedAt,
    deletedAt: entity.deletedAt,
  );

  db.MediaAssetsCompanion toAssetCompanion(MediaAsset entity) =>
      db.MediaAssetsCompanion(
        id: Value(entity.id),
        mediaKind: Value(entity.mediaKind),
        originalBlobId: Value(entity.originalBlobId),
        compressedBlobId: Value(entity.compressedBlobId),
        capturedAt: Value(entity.capturedAt),
        compressionStatus: Value(entity.compressionStatus.value),
        compressionError: Value(entity.compressionError),
        createdAt: Value(entity.createdAt),
        updatedAt: Value(entity.updatedAt),
        deletedAt: Value(entity.deletedAt),
      );

  MediaThumbnail toDomainThumbnail(db.MediaThumbnail model) => MediaThumbnail(
    id: model.id,
    mediaAssetId: model.mediaAssetId,
    blobId: model.blobId,
    createdAt: model.createdAt,
    updatedAt: model.updatedAt,
    deletedAt: model.deletedAt,
  );

  db.MediaThumbnail toDatabaseThumbnail(MediaThumbnail entity) =>
      db.MediaThumbnail(
        id: entity.id,
        mediaAssetId: entity.mediaAssetId,
        blobId: entity.blobId,
        createdAt: entity.createdAt,
        updatedAt: entity.updatedAt,
        deletedAt: entity.deletedAt,
      );

  db.MediaThumbnailsCompanion toThumbnailCompanion(MediaThumbnail entity) =>
      db.MediaThumbnailsCompanion(
        id: Value(entity.id),
        mediaAssetId: Value(entity.mediaAssetId),
        blobId: Value(entity.blobId),
        createdAt: Value(entity.createdAt),
        updatedAt: Value(entity.updatedAt),
        deletedAt: Value(entity.deletedAt),
      );
}
