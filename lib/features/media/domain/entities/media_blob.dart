import '../../../../core/validation/uuid.dart';
import '../value_objects/media_integrity_status.dart';

final class MediaBlob {
  MediaBlob({
    required this.id,
    required this.contentHash,
    required this.relativePath,
    required this.mimeType,
    required this.codec,
    required this.width,
    required this.height,
    required this.durationMs,
    required this.fileSizeBytes,
    required this.integrityStatus,
    required this.createdAt,
    required this.updatedAt,
    required this.deletedAt,
  }) {
    requireCanonicalUuidV4(id, 'id');
  }

  final String id;
  final String contentHash;
  final String relativePath;
  final String mimeType;
  final String? codec;
  final int? width;
  final int? height;
  final int? durationMs;
  final int fileSizeBytes;
  final MediaIntegrityStatus integrityStatus;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MediaBlob &&
          other.id == id &&
          other.contentHash == contentHash &&
          other.relativePath == relativePath &&
          other.mimeType == mimeType &&
          other.codec == codec &&
          other.width == width &&
          other.height == height &&
          other.durationMs == durationMs &&
          other.fileSizeBytes == fileSizeBytes &&
          other.integrityStatus == integrityStatus &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt &&
          other.deletedAt == deletedAt;

  @override
  int get hashCode => Object.hash(
    id,
    contentHash,
    relativePath,
    mimeType,
    codec,
    width,
    height,
    durationMs,
    fileSizeBytes,
    integrityStatus,
    createdAt,
    updatedAt,
    deletedAt,
  );
}
