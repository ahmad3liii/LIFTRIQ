import 'package:flutter_test/flutter_test.dart';
import 'package:liftriq/features/media/domain/entities/media_asset.dart';
import 'package:liftriq/features/media/domain/entities/media_blob.dart';
import 'package:liftriq/features/media/domain/entities/media_thumbnail.dart';
import 'package:liftriq/features/media/domain/repositories/media_repository.dart';

void main() {
  test('MediaRepository contract is implemented by a domain-only fake', () {
    final repository = _MediaRepositoryFake();

    expect(repository, isA<MediaRepository>());
  });
}

class _MediaRepositoryFake implements MediaRepository {
  @override
  Future<void> createAsset(MediaAsset asset) async {}

  @override
  Future<void> createBlob(MediaBlob blob) async {}

  @override
  Future<void> createThumbnail(MediaThumbnail thumbnail) async {}

  @override
  Future<MediaAsset?> getAsset(String id) async => null;

  @override
  Future<MediaBlob?> getBlob(String id) async => null;

  @override
  Future<MediaBlob?> getBlobByContentHash(String contentHash) async => null;

  @override
  Future<MediaThumbnail?> getThumbnail(String id) async => null;

  @override
  Future<List<MediaAsset>> getActiveAssets() async => [];

  @override
  Future<List<MediaThumbnail>> getThumbnailsForAsset(String assetId) async =>
      [];

  @override
  Future<bool> restoreAsset(String id, int updatedAt) async => false;

  @override
  Future<bool> restoreBlob(String id, int updatedAt) async => false;

  @override
  Future<bool> restoreThumbnail(String id, int updatedAt) async => false;

  @override
  Future<bool> softDeleteAsset(String id, int deletedAt) async => false;

  @override
  Future<bool> softDeleteBlob(String id, int deletedAt) async => false;

  @override
  Future<bool> softDeleteThumbnail(String id, int deletedAt) async => false;

  @override
  Future<bool> updateAsset(MediaAsset asset) async => false;

  @override
  Future<bool> updateBlob(MediaBlob blob) async => false;

  @override
  Future<bool> updateThumbnail(MediaThumbnail thumbnail) async => false;
}
