import 'package:flutter_test/flutter_test.dart';
import 'package:liftriq/features/media/domain/entities/media_asset.dart';
import 'package:liftriq/features/media/domain/value_objects/media_compression_status.dart';

void main() {
  group('MediaAsset', () {
    test('preserves schema fields and nullable values', () {
      final asset = _asset(
        compressedBlobId: null,
        capturedAt: null,
        compressionError: null,
        compressionStatus: MediaCompressionStatus.pending,
        deletedAt: 3000,
      );

      expect(asset.id, '123e4567-e89b-42d3-a456-426614174000');
      expect(asset.mediaKind, 'video');
      expect(asset.originalBlobId, '123e4567-e89b-42d3-a456-426614174001');
      expect(asset.compressedBlobId, isNull);
      expect(asset.capturedAt, isNull);
      expect(asset.compressionStatus, MediaCompressionStatus.pending);
      expect(asset.compressionError, isNull);
      expect(asset.createdAt, 1000);
      expect(asset.updatedAt, 2000);
      expect(asset.deletedAt, 3000);
    });

    test('compares all fields by value', () {
      final asset = _asset();
      final equalAsset = _asset();

      expect(asset, equalAsset);
      expect(asset.hashCode, equalAsset.hashCode);

      final differingAssets = [
        _asset(id: '123e4567-e89b-42d3-a456-426614174002'),
        _asset(mediaKind: 'image'),
        _asset(originalBlobId: '123e4567-e89b-42d3-a456-426614174002'),
        _asset(compressedBlobId: null),
        _asset(capturedAt: null),
        _asset(compressionStatus: MediaCompressionStatus.failed),
        _asset(compressionError: 'failed'),
        _asset(createdAt: 1001),
        _asset(updatedAt: 2001),
        _asset(deletedAt: null),
      ];

      for (final differingAsset in differingAssets) {
        expect(asset, isNot(differingAsset));
      }
    });

    test('validates asset and blob UUIDs', () {
      expect(() => _asset(id: 'invalid'), throwsArgumentError);
      expect(() => _asset(originalBlobId: 'invalid'), throwsArgumentError);
      expect(() => _asset(compressedBlobId: 'invalid'), throwsArgumentError);
    });
  });
}

MediaAsset _asset({
  String id = '123e4567-e89b-42d3-a456-426614174000',
  String mediaKind = 'video',
  String originalBlobId = '123e4567-e89b-42d3-a456-426614174001',
  String? compressedBlobId = '123e4567-e89b-42d3-a456-426614174002',
  int? capturedAt = 1500,
  MediaCompressionStatus compressionStatus = MediaCompressionStatus.completed,
  String? compressionError,
  int createdAt = 1000,
  int updatedAt = 2000,
  int? deletedAt = 3000,
}) => MediaAsset(
  id: id,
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
