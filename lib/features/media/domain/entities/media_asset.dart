import '../../../../core/validation/uuid.dart';
import '../value_objects/media_compression_status.dart';

final class MediaAsset {
  MediaAsset({
    required this.id,
    required this.mediaKind,
    required this.originalBlobId,
    required this.compressedBlobId,
    required this.capturedAt,
    required this.compressionStatus,
    required this.compressionError,
    required this.createdAt,
    required this.updatedAt,
    required this.deletedAt,
  }) {
    requireCanonicalUuidV4(id, 'id');
    requireCanonicalUuidV4(originalBlobId, 'originalBlobId');
    if (compressedBlobId != null) {
      requireCanonicalUuidV4(compressedBlobId!, 'compressedBlobId');
    }
  }

  final String id;
  final String mediaKind;
  final String originalBlobId;
  final String? compressedBlobId;
  final int? capturedAt;
  final MediaCompressionStatus compressionStatus;
  final String? compressionError;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MediaAsset &&
          other.id == id &&
          other.mediaKind == mediaKind &&
          other.originalBlobId == originalBlobId &&
          other.compressedBlobId == compressedBlobId &&
          other.capturedAt == capturedAt &&
          other.compressionStatus == compressionStatus &&
          other.compressionError == compressionError &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt &&
          other.deletedAt == deletedAt;

  @override
  int get hashCode => Object.hash(
    id,
    mediaKind,
    originalBlobId,
    compressedBlobId,
    capturedAt,
    compressionStatus,
    compressionError,
    createdAt,
    updatedAt,
    deletedAt,
  );
}
