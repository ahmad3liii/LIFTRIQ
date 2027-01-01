import 'package:flutter_test/flutter_test.dart';
import 'package:liftriq/features/media/domain/value_objects/media_compression_status.dart';
import 'package:liftriq/features/media/domain/value_objects/media_integrity_status.dart';

void main() {
  group('MediaIntegrityStatus', () {
    test('contains exactly the database-supported values', () {
      expect(MediaIntegrityStatus.values.map((status) => status.value), [
        'verified',
        'pending',
        'missing',
        'invalid',
      ]);
      expect(MediaIntegrityStatus.values.map((status) => status.toValue()), [
        'verified',
        'pending',
        'missing',
        'invalid',
      ]);
    });

    test('parses supported values and rejects unknown values', () {
      for (final status in MediaIntegrityStatus.values) {
        expect(MediaIntegrityStatus.fromValue(status.value), status);
      }

      expect(
        () => MediaIntegrityStatus.fromValue('unknown'),
        throwsArgumentError,
      );
    });
  });

  group('MediaCompressionStatus', () {
    test('contains exactly the database-supported values', () {
      expect(MediaCompressionStatus.values.map((status) => status.value), [
        'none',
        'pending',
        'completed',
        'failed',
        'unsupported',
      ]);
      expect(MediaCompressionStatus.values.map((status) => status.toValue()), [
        'none',
        'pending',
        'completed',
        'failed',
        'unsupported',
      ]);
    });

    test('parses supported values and rejects unknown values', () {
      for (final status in MediaCompressionStatus.values) {
        expect(MediaCompressionStatus.fromValue(status.value), status);
      }

      expect(
        () => MediaCompressionStatus.fromValue('unknown'),
        throwsArgumentError,
      );
    });
  });
}
