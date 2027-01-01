import 'package:flutter_test/flutter_test.dart';
import 'package:liftriq/core/database/app_database.dart' show AppDatabase;
import 'package:liftriq/core/database/uuid.dart';
import 'package:liftriq/features/media/data/repositories/drift_media_repository.dart';
import 'package:liftriq/features/media/domain/entities/media_asset.dart';
import 'package:liftriq/features/media/domain/entities/media_blob.dart';
import 'package:liftriq/features/media/domain/entities/media_thumbnail.dart';
import 'package:liftriq/features/media/domain/value_objects/media_compression_status.dart';
import 'package:liftriq/features/media/domain/value_objects/media_integrity_status.dart';

void main() {
  late AppDatabase database;
  late DriftMediaRepository repository;

  setUp(() async {
    database = AppDatabase.forTesting();
    await database.initialize();
    repository = DriftMediaRepository(mediaDao: database.mediaDao);
  });

  tearDown(() => database.close());

  test('creates, reads, updates, deletes and restores blobs', () async {
    final blob = _blob(
      contentHash: 'blob-lifecycle',
      relativePath: 'media/blob-lifecycle.jpg',
    );
    await repository.createBlob(blob);

    expect(await repository.getBlob(blob.id), blob);
    expect(await repository.getBlobByContentHash(blob.contentHash), blob);
    expect(await repository.getBlobByContentHash('missing'), isNull);

    final updated = _blob(
      id: blob.id,
      contentHash: blob.contentHash,
      relativePath: blob.relativePath,
      integrityStatus: MediaIntegrityStatus.pending,
      updatedAt: 20,
    );
    expect(await repository.updateBlob(updated), isTrue);
    expect(await repository.getBlob(blob.id), updated);

    expect(await repository.softDeleteBlob(blob.id, 30), isTrue);
    final deleted = _blob(
      id: blob.id,
      contentHash: blob.contentHash,
      relativePath: blob.relativePath,
      integrityStatus: MediaIntegrityStatus.pending,
      updatedAt: 30,
      deletedAt: 30,
    );
    expect(await repository.getBlob(blob.id), deleted);
    expect(await repository.getBlobByContentHash(blob.contentHash), deleted);

    await expectLater(
      repository.restoreBlob(blob.id, 29),
      throwsA(isA<ArgumentError>()),
    );
    expect(await repository.restoreBlob(blob.id, 40), isTrue);
    expect(
      await repository.getBlob(blob.id),
      _blob(
        id: blob.id,
        contentHash: blob.contentHash,
        relativePath: blob.relativePath,
        integrityStatus: MediaIntegrityStatus.pending,
        updatedAt: 40,
      ),
    );
  });

  test('returns false for missing-record blob mutations', () async {
    final missingId = newUuidV4();
    expect(await repository.getBlob(missingId), isNull);
    expect(await repository.updateBlob(_blob(id: missingId)), isFalse);
    expect(await repository.softDeleteBlob(missingId, 10), isFalse);
    expect(await repository.restoreBlob(missingId, 10), isFalse);
  });

  test('propagates blob timestamp and database constraint errors', () async {
    final blob = _blob(
      contentHash: 'blob-constraints',
      relativePath: 'media/blob-constraints.jpg',
      updatedAt: 20,
    );
    await repository.createBlob(blob);

    await expectLater(
      repository.updateBlob(
        _blob(
          id: blob.id,
          contentHash: blob.contentHash,
          relativePath: blob.relativePath,
          updatedAt: 19,
        ),
      ),
      throwsA(isA<ArgumentError>()),
    );
    await expectLater(
      repository.softDeleteBlob(blob.id, 19),
      throwsA(isA<ArgumentError>()),
    );
    await expectLater(
      repository.createBlob(
        _blob(
          contentHash: 'blob-negative-size',
          relativePath: 'media/blob-negative-size.jpg',
          fileSizeBytes: -1,
        ),
      ),
      throwsA(isA<Exception>()),
    );
    await expectLater(
      repository.createBlob(
        _blob(
          contentHash: blob.contentHash,
          relativePath: 'media/blob-duplicate-hash.jpg',
        ),
      ),
      throwsA(isA<Exception>()),
    );
  });

  test('creates, reads, updates, lists, deletes and restores assets', () async {
    final original = _blob(
      contentHash: 'asset-original',
      relativePath: 'media/asset-original.jpg',
    );
    final compressed = _blob(
      contentHash: 'asset-compressed',
      relativePath: 'media/asset-compressed.jpg',
    );
    await repository.createBlob(original);
    await repository.createBlob(compressed);

    final asset = _asset(
      originalBlobId: original.id,
      compressedBlobId: compressed.id,
    );
    await repository.createAsset(asset);
    expect(await repository.getAsset(asset.id), asset);
    expect(await repository.getActiveAssets(), [asset]);

    final updated = _asset(
      id: asset.id,
      originalBlobId: original.id,
      compressedBlobId: compressed.id,
      compressionStatus: MediaCompressionStatus.failed,
      compressionError: 'encoder error',
      updatedAt: 20,
    );
    expect(await repository.updateAsset(updated), isTrue);
    expect(await repository.getAsset(asset.id), updated);

    expect(await repository.softDeleteAsset(asset.id, 30), isTrue);
    expect(await repository.getActiveAssets(), isEmpty);
    expect((await repository.getAsset(asset.id))?.deletedAt, 30);
    expect(await repository.restoreAsset(asset.id, 40), isTrue);
    expect(await repository.getActiveAssets(), [
      _asset(
        id: asset.id,
        originalBlobId: original.id,
        compressedBlobId: compressed.id,
        compressionStatus: MediaCompressionStatus.failed,
        compressionError: 'encoder error',
        updatedAt: 40,
      ),
    ]);
  });

  test('returns false for missing-record asset mutations', () async {
    final missingId = newUuidV4();
    expect(await repository.getAsset(missingId), isNull);
    expect(await repository.updateAsset(_asset(id: missingId)), isFalse);
    expect(await repository.softDeleteAsset(missingId, 10), isFalse);
    expect(await repository.restoreAsset(missingId, 10), isFalse);
  });

  test('enforces active references and asset timestamp constraints', () async {
    final blob = _blob(
      contentHash: 'asset-reference',
      relativePath: 'media/asset-reference.jpg',
      updatedAt: 10,
    );
    await repository.createBlob(blob);
    final asset = _asset(originalBlobId: blob.id, updatedAt: 20);
    await repository.createAsset(asset);

    await expectLater(
      repository.createAsset(_asset(originalBlobId: newUuidV4())),
      throwsA(isA<StateError>()),
    );
    await expectLater(
      repository.createAsset(
        _asset(originalBlobId: blob.id, compressedBlobId: blob.id),
      ),
      throwsA(isA<ArgumentError>()),
    );
    await expectLater(
      repository.updateAsset(
        _asset(id: asset.id, originalBlobId: blob.id, updatedAt: 19),
      ),
      throwsA(isA<ArgumentError>()),
    );
    await expectLater(
      repository.softDeleteBlob(blob.id, 30),
      throwsA(isA<StateError>()),
    );

    expect(await repository.softDeleteAsset(asset.id, 30), isTrue);
    await expectLater(
      repository.restoreAsset(asset.id, 29),
      throwsA(isA<ArgumentError>()),
    );
    expect(await repository.restoreAsset(asset.id, 40), isTrue);
  });

  test(
    'creates, reads, updates, lists, deletes and restores thumbnails',
    () async {
      final blob = _blob(
        contentHash: 'thumbnail-blob',
        relativePath: 'media/thumbnail-blob.jpg',
      );
      final assetBlob = _blob(
        contentHash: 'thumbnail-asset-blob',
        relativePath: 'media/thumbnail-asset-blob.jpg',
      );
      await repository.createBlob(blob);
      await repository.createBlob(assetBlob);

      final asset = _asset(originalBlobId: assetBlob.id);
      await repository.createAsset(asset);
      final thumbnail = _thumbnail(mediaAssetId: asset.id, blobId: blob.id);
      await repository.createThumbnail(thumbnail);

      expect(await repository.getThumbnail(thumbnail.id), thumbnail);
      expect(await repository.getThumbnailsForAsset(asset.id), [thumbnail]);

      final updated = _thumbnail(
        id: thumbnail.id,
        mediaAssetId: asset.id,
        blobId: blob.id,
        createdAt: 15,
        updatedAt: 20,
      );
      expect(await repository.updateThumbnail(updated), isTrue);
      expect(await repository.getThumbnail(updated.id), updated);

      await expectLater(
        repository.softDeleteAsset(asset.id, 30),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        repository.softDeleteBlob(blob.id, 30),
        throwsA(isA<StateError>()),
      );

      expect(await repository.softDeleteThumbnail(updated.id, 30), isTrue);
      expect(await repository.getThumbnailsForAsset(asset.id), isEmpty);
      await expectLater(
        repository.restoreThumbnail(updated.id, 29),
        throwsA(isA<ArgumentError>()),
      );
      expect(await repository.restoreThumbnail(updated.id, 40), isTrue);
      expect(await repository.getThumbnailsForAsset(asset.id), [
        _thumbnail(
          id: updated.id,
          mediaAssetId: asset.id,
          blobId: blob.id,
          createdAt: 15,
          updatedAt: 40,
        ),
      ]);
    },
  );

  test(
    'returns the active thumbnail for its asset with its creation time',
    () async {
      final blob = _blob(
        contentHash: 'thumbnail-active-query',
        relativePath: 'media/thumbnail-active-query.jpg',
      );
      await repository.createBlob(blob);

      final firstAsset = _asset(originalBlobId: blob.id);
      final secondAsset = _asset(originalBlobId: blob.id);
      await repository.createAsset(firstAsset);
      await repository.createAsset(secondAsset);

      final firstThumbnail = _thumbnail(
        mediaAssetId: firstAsset.id,
        blobId: blob.id,
        createdAt: 15,
      );
      final secondThumbnail = _thumbnail(
        mediaAssetId: secondAsset.id,
        blobId: blob.id,
        createdAt: 25,
      );
      await repository.createThumbnail(firstThumbnail);
      await repository.createThumbnail(secondThumbnail);

      // The partial unique index allows only one active thumbnail per asset,
      // so multiple active rows cannot be used to meaningfully test ordering.
      final firstResults = await repository.getThumbnailsForAsset(
        firstAsset.id,
      );
      expect(firstResults, [firstThumbnail]);
      expect(firstResults.single.createdAt, 15);

      final secondResults = await repository.getThumbnailsForAsset(
        secondAsset.id,
      );
      expect(secondResults, [secondThumbnail]);
      expect(secondResults.single.createdAt, 25);
    },
  );

  test('returns false for missing-record thumbnail mutations', () async {
    final missingId = newUuidV4();
    expect(await repository.getThumbnail(missingId), isNull);
    expect(
      await repository.updateThumbnail(
        _thumbnail(
          id: missingId,
          mediaAssetId: newUuidV4(),
          blobId: newUuidV4(),
        ),
      ),
      isFalse,
    );
    expect(await repository.softDeleteThumbnail(missingId, 10), isFalse);
    expect(await repository.restoreThumbnail(missingId, 10), isFalse);
  });

  test(
    'enforces thumbnail ordering, active uniqueness and timestamps',
    () async {
      final assetBlob = _blob(
        contentHash: 'thumbnail-unique-asset',
        relativePath: 'media/thumbnail-unique-asset.jpg',
      );
      final firstThumbnailBlob = _blob(
        contentHash: 'thumbnail-unique-first',
        relativePath: 'media/thumbnail-unique-first.jpg',
      );
      final secondThumbnailBlob = _blob(
        contentHash: 'thumbnail-unique-second',
        relativePath: 'media/thumbnail-unique-second.jpg',
      );
      await repository.createBlob(assetBlob);
      await repository.createBlob(firstThumbnailBlob);
      await repository.createBlob(secondThumbnailBlob);
      final asset = _asset(originalBlobId: assetBlob.id);
      await repository.createAsset(asset);

      final first = _thumbnail(
        mediaAssetId: asset.id,
        blobId: firstThumbnailBlob.id,
        createdAt: 10,
      );
      await repository.createThumbnail(first);
      await expectLater(
        repository.createThumbnail(
          _thumbnail(
            mediaAssetId: asset.id,
            blobId: secondThumbnailBlob.id,
            createdAt: 11,
          ),
        ),
        throwsA(isA<Exception>()),
      );

      expect(await repository.softDeleteThumbnail(first.id, 20), isTrue);
      final second = _thumbnail(
        mediaAssetId: asset.id,
        blobId: secondThumbnailBlob.id,
        createdAt: 30,
        updatedAt: 40,
      );
      await repository.createThumbnail(second);
      expect(await repository.getThumbnailsForAsset(asset.id), [second]);

      await expectLater(
        repository.restoreThumbnail(first.id, 40),
        throwsA(isA<Exception>()),
      );
      await expectLater(
        repository.updateThumbnail(
          _thumbnail(
            id: second.id,
            mediaAssetId: asset.id,
            blobId: secondThumbnailBlob.id,
            createdAt: second.createdAt,
            updatedAt: 39,
          ),
        ),
        throwsA(isA<ArgumentError>()),
      );

      expect(await repository.softDeleteThumbnail(second.id, 50), isTrue);
      await expectLater(
        repository.restoreThumbnail(first.id, 19),
        throwsA(isA<ArgumentError>()),
      );
      expect(await repository.restoreThumbnail(first.id, 60), isTrue);
      expect(await repository.getThumbnailsForAsset(asset.id), [
        _thumbnail(
          id: first.id,
          mediaAssetId: asset.id,
          blobId: firstThumbnailBlob.id,
          createdAt: 10,
          updatedAt: 60,
        ),
      ]);
    },
  );
}

MediaBlob _blob({
  String? id,
  String contentHash = 'sha256-default',
  String relativePath = 'media/default.jpg',
  String mimeType = 'image/jpeg',
  String? codec,
  int? width,
  int? height,
  int? durationMs,
  int fileSizeBytes = 1024,
  MediaIntegrityStatus integrityStatus = MediaIntegrityStatus.verified,
  int createdAt = 10,
  int updatedAt = 10,
  int? deletedAt,
}) => MediaBlob(
  id: id ?? newUuidV4(),
  contentHash: contentHash,
  relativePath: relativePath,
  mimeType: mimeType,
  codec: codec,
  width: width,
  height: height,
  durationMs: durationMs,
  fileSizeBytes: fileSizeBytes,
  integrityStatus: integrityStatus,
  createdAt: createdAt,
  updatedAt: updatedAt,
  deletedAt: deletedAt,
);

MediaAsset _asset({
  String? id,
  String mediaKind = 'image',
  String originalBlobId = '123e4567-e89b-42d3-a456-426614174100',
  String? compressedBlobId,
  int? capturedAt,
  MediaCompressionStatus compressionStatus = MediaCompressionStatus.none,
  String? compressionError,
  int createdAt = 10,
  int updatedAt = 10,
  int? deletedAt,
}) => MediaAsset(
  id: id ?? newUuidV4(),
  mediaKind: mediaKind,
  originalBlobId: originalBlobId,
  compressedBlobId: compressedBlobId,
  capturedAt: capturedAt,
  compressionStatus: compressionStatus,
  compressionError: compressionError,
  createdAt: createdAt,
  updatedAt: updatedAt,
  deletedAt: deletedAt,
);

MediaThumbnail _thumbnail({
  String? id,
  required String mediaAssetId,
  required String blobId,
  int createdAt = 10,
  int updatedAt = 10,
  int? deletedAt,
}) => MediaThumbnail(
  id: id ?? newUuidV4(),
  mediaAssetId: mediaAssetId,
  blobId: blobId,
  createdAt: createdAt,
  updatedAt: updatedAt,
  deletedAt: deletedAt,
);
