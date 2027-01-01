import 'package:flutter_test/flutter_test.dart';
import 'package:liftriq/features/media/data/mappers/media_mapper.dart';
import 'package:liftriq/features/media/domain/entities/media_asset.dart';
import 'package:liftriq/features/media/domain/entities/media_blob.dart';
import 'package:liftriq/features/media/domain/entities/media_thumbnail.dart';
import 'package:liftriq/features/media/domain/value_objects/media_compression_status.dart';
import 'package:liftriq/features/media/domain/value_objects/media_integrity_status.dart';

void main() {
  const mapper = MediaMapper();

  test(
    'maps blobs in both directions, preserving nullable values and tombstone',
    () {
      final blob = MediaBlob(
        id: '123e4567-e89b-42d3-a456-426614174000',
        contentHash: 'hash',
        relativePath: 'media/blob.jpg',
        mimeType: 'image/jpeg',
        codec: 'h264',
        width: 1920,
        height: 1080,
        durationMs: 2500,
        fileSizeBytes: 1024,
        integrityStatus: MediaIntegrityStatus.pending,
        createdAt: 10,
        updatedAt: 20,
        deletedAt: 30,
      );

      expect(mapper.toDomainBlob(mapper.toDatabaseBlob(blob)), blob);

      final nullableBlob = MediaBlob(
        id: blob.id,
        contentHash: blob.contentHash,
        relativePath: blob.relativePath,
        mimeType: blob.mimeType,
        codec: null,
        width: null,
        height: null,
        durationMs: null,
        fileSizeBytes: blob.fileSizeBytes,
        integrityStatus: blob.integrityStatus,
        createdAt: blob.createdAt,
        updatedAt: blob.updatedAt,
        deletedAt: null,
      );
      expect(
        mapper.toDomainBlob(mapper.toDatabaseBlob(nullableBlob)),
        nullableBlob,
      );

      final companion = mapper.toBlobCompanion(nullableBlob);
      expect(companion.codec.present, isTrue);
      expect(companion.codec.value, isNull);
      expect(companion.width.present, isTrue);
      expect(companion.width.value, isNull);
      expect(companion.height.present, isTrue);
      expect(companion.height.value, isNull);
      expect(companion.durationMs.present, isTrue);
      expect(companion.durationMs.value, isNull);
      expect(companion.deletedAt.present, isTrue);
      expect(companion.deletedAt.value, isNull);
    },
  );

  test(
    'maps assets in both directions, preserving nullable values and tombstone',
    () {
      final asset = MediaAsset(
        id: '123e4567-e89b-42d3-a456-426614174001',
        mediaKind: 'video',
        originalBlobId: '123e4567-e89b-42d3-a456-426614174002',
        compressedBlobId: '123e4567-e89b-42d3-a456-426614174003',
        capturedAt: 15,
        compressionStatus: MediaCompressionStatus.failed,
        compressionError: 'encoder error',
        createdAt: 10,
        updatedAt: 20,
        deletedAt: 30,
      );

      expect(mapper.toDomainAsset(mapper.toDatabaseAsset(asset)), asset);

      final nullableAsset = MediaAsset(
        id: asset.id,
        mediaKind: asset.mediaKind,
        originalBlobId: asset.originalBlobId,
        compressedBlobId: null,
        capturedAt: null,
        compressionStatus: asset.compressionStatus,
        compressionError: null,
        createdAt: asset.createdAt,
        updatedAt: asset.updatedAt,
        deletedAt: null,
      );
      expect(
        mapper.toDomainAsset(mapper.toDatabaseAsset(nullableAsset)),
        nullableAsset,
      );

      final companion = mapper.toAssetCompanion(nullableAsset);
      expect(companion.compressedBlobId.present, isTrue);
      expect(companion.compressedBlobId.value, isNull);
      expect(companion.capturedAt.present, isTrue);
      expect(companion.capturedAt.value, isNull);
      expect(companion.compressionError.present, isTrue);
      expect(companion.compressionError.value, isNull);
      expect(companion.deletedAt.present, isTrue);
      expect(companion.deletedAt.value, isNull);
    },
  );

  test('maps thumbnails in both directions, preserving tombstones', () {
    final thumbnail = MediaThumbnail(
      id: '123e4567-e89b-42d3-a456-426614174003',
      mediaAssetId: '123e4567-e89b-42d3-a456-426614174001',
      blobId: '123e4567-e89b-42d3-a456-426614174002',
      createdAt: 10,
      updatedAt: 20,
      deletedAt: 30,
    );
    final activeThumbnail = MediaThumbnail(
      id: thumbnail.id,
      mediaAssetId: thumbnail.mediaAssetId,
      blobId: thumbnail.blobId,
      createdAt: thumbnail.createdAt,
      updatedAt: thumbnail.updatedAt,
      deletedAt: null,
    );

    expect(
      mapper.toDomainThumbnail(mapper.toDatabaseThumbnail(thumbnail)),
      thumbnail,
    );
    expect(
      mapper.toDomainThumbnail(mapper.toDatabaseThumbnail(activeThumbnail)),
      activeThumbnail,
    );

    final companion = mapper.toThumbnailCompanion(activeThumbnail);
    expect(companion.deletedAt.present, isTrue);
    expect(companion.deletedAt.value, isNull);
  });
}
