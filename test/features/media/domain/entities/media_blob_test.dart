import 'package:flutter_test/flutter_test.dart';
import 'package:liftriq/features/media/domain/entities/media_blob.dart';
import 'package:liftriq/features/media/domain/value_objects/media_integrity_status.dart';

void main() {
  group('MediaBlob', () {
    test('preserves schema fields and nullable values', () {
      final blob = _blob(
        codec: null,
        width: null,
        height: null,
        durationMs: null,
        integrityStatus: MediaIntegrityStatus.pending,
        deletedAt: 3000,
      );

      expect(blob.id, '123e4567-e89b-42d3-a456-426614174000');
      expect(blob.contentHash, 'sha256-test');
      expect(blob.relativePath, 'media/test.mp4');
      expect(blob.mimeType, 'video/mp4');
      expect(blob.codec, isNull);
      expect(blob.width, isNull);
      expect(blob.height, isNull);
      expect(blob.durationMs, isNull);
      expect(blob.fileSizeBytes, 4096);
      expect(blob.integrityStatus, MediaIntegrityStatus.pending);
      expect(blob.createdAt, 1000);
      expect(blob.updatedAt, 2000);
      expect(blob.deletedAt, 3000);
    });

    test('compares all fields by value', () {
      final blob = _blob();
      final equalBlob = _blob();

      expect(blob, equalBlob);
      expect(blob.hashCode, equalBlob.hashCode);

      final differingBlobs = [
        _blob(id: '123e4567-e89b-42d3-a456-426614174002'),
        _blob(contentHash: 'sha256-other'),
        _blob(relativePath: 'media/other.mp4'),
        _blob(mimeType: 'image/jpeg'),
        _blob(codec: null),
        _blob(width: null),
        _blob(height: null),
        _blob(durationMs: null),
        _blob(fileSizeBytes: 8192),
        _blob(integrityStatus: MediaIntegrityStatus.invalid),
        _blob(createdAt: 1001),
        _blob(updatedAt: 2001),
        _blob(deletedAt: null),
      ];

      for (final differingBlob in differingBlobs) {
        expect(blob, isNot(differingBlob));
      }
    });

    test('requires a canonical UUID v4 identity', () {
      expect(() => _blob(id: 'invalid'), throwsArgumentError);
    });
  });
}

MediaBlob _blob({
  String id = '123e4567-e89b-42d3-a456-426614174000',
  String contentHash = 'sha256-test',
  String relativePath = 'media/test.mp4',
  String mimeType = 'video/mp4',
  String? codec = 'h264',
  int? width = 1920,
  int? height = 1080,
  int? durationMs = 45000,
  int fileSizeBytes = 4096,
  MediaIntegrityStatus integrityStatus = MediaIntegrityStatus.verified,
  int createdAt = 1000,
  int updatedAt = 2000,
  int? deletedAt = 3000,
}) => MediaBlob(
  id: id,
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
