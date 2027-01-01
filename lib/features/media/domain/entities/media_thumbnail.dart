import '../../../../core/validation/uuid.dart';

final class MediaThumbnail {
  MediaThumbnail({
    required this.id,
    required this.mediaAssetId,
    required this.blobId,
    required this.createdAt,
    required this.updatedAt,
    required this.deletedAt,
  }) {
    requireCanonicalUuidV4(id, 'id');
    requireCanonicalUuidV4(mediaAssetId, 'mediaAssetId');
    requireCanonicalUuidV4(blobId, 'blobId');
  }

  final String id;
  final String mediaAssetId;
  final String blobId;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MediaThumbnail &&
          other.id == id &&
          other.mediaAssetId == mediaAssetId &&
          other.blobId == blobId &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt &&
          other.deletedAt == deletedAt;

  @override
  int get hashCode =>
      Object.hash(id, mediaAssetId, blobId, createdAt, updatedAt, deletedAt);
}
