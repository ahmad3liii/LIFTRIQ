import '../entities/media_asset.dart';
import '../entities/media_blob.dart';
import '../entities/media_thumbnail.dart';

/// Media repository contract.
///
/// Point lookups, including [getBlobByContentHash], may return soft-deleted
/// entities. [getActiveAssets] and [getThumbnailsForAsset] exclude tombstones;
/// restore operations make a soft-deleted entity active again.
abstract interface class MediaRepository {
  Future<void> createBlob(MediaBlob blob);

  Future<MediaBlob?> getBlob(String id);

  Future<MediaBlob?> getBlobByContentHash(String contentHash);

  Future<bool> updateBlob(MediaBlob blob);

  Future<bool> softDeleteBlob(String id, int deletedAt);

  Future<bool> restoreBlob(String id, int updatedAt);

  Future<void> createAsset(MediaAsset asset);

  Future<MediaAsset?> getAsset(String id);

  /// Returns only live assets; soft-deleted assets are excluded.
  Future<List<MediaAsset>> getActiveAssets();

  Future<bool> updateAsset(MediaAsset asset);

  Future<bool> softDeleteAsset(String id, int deletedAt);

  Future<bool> restoreAsset(String id, int updatedAt);

  Future<void> createThumbnail(MediaThumbnail thumbnail);

  Future<MediaThumbnail?> getThumbnail(String id);

  /// Returns only live thumbnails for the asset.
  Future<List<MediaThumbnail>> getThumbnailsForAsset(String assetId);

  Future<bool> updateThumbnail(MediaThumbnail thumbnail);

  Future<bool> softDeleteThumbnail(String id, int deletedAt);

  Future<bool> restoreThumbnail(String id, int updatedAt);
}
