import 'package:flutter_test/flutter_test.dart';
import 'package:liftriq/features/media/domain/entities/media_thumbnail.dart';

void main() {
  group('MediaThumbnail', () {
    test('preserves schema fields and tombstone', () {
      final thumbnail = _thumbnail(deletedAt: 3000);

      expect(thumbnail.id, '123e4567-e89b-42d3-a456-426614174000');
      expect(thumbnail.mediaAssetId, '123e4567-e89b-42d3-a456-426614174001');
      expect(thumbnail.blobId, '123e4567-e89b-42d3-a456-426614174002');
      expect(thumbnail.createdAt, 1000);
      expect(thumbnail.updatedAt, 2000);
      expect(thumbnail.deletedAt, 3000);
    });

    test('compares all fields by value', () {
      final thumbnail = _thumbnail();
      final equalThumbnail = _thumbnail();

      expect(thumbnail, equalThumbnail);
      expect(thumbnail.hashCode, equalThumbnail.hashCode);

      final differingThumbnails = [
        _thumbnail(id: '123e4567-e89b-42d3-a456-426614174003'),
        _thumbnail(mediaAssetId: '123e4567-e89b-42d3-a456-426614174003'),
        _thumbnail(blobId: '123e4567-e89b-42d3-a456-426614174003'),
        _thumbnail(createdAt: 1001),
        _thumbnail(updatedAt: 2001),
        _thumbnail(deletedAt: null),
      ];

      for (final differingThumbnail in differingThumbnails) {
        expect(thumbnail, isNot(differingThumbnail));
      }
    });

    test('validates thumbnail, asset, and blob UUIDs', () {
      expect(() => _thumbnail(id: 'invalid'), throwsArgumentError);
      expect(() => _thumbnail(mediaAssetId: 'invalid'), throwsArgumentError);
      expect(() => _thumbnail(blobId: 'invalid'), throwsArgumentError);
    });
  });
}

MediaThumbnail _thumbnail({
  String id = '123e4567-e89b-42d3-a456-426614174000',
  String mediaAssetId = '123e4567-e89b-42d3-a456-426614174001',
  String blobId = '123e4567-e89b-42d3-a456-426614174002',
  int createdAt = 1000,
  int updatedAt = 2000,
  int? deletedAt = 3000,
}) => MediaThumbnail(
  id: id,
  mediaAssetId: mediaAssetId,
  blobId: blobId,
  createdAt: createdAt,
  updatedAt: updatedAt,
  deletedAt: deletedAt,
);
