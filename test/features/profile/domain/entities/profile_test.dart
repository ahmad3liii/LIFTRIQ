import 'package:flutter_test/flutter_test.dart';
import 'package:liftriq/features/profile/domain/entities/profile.dart';

void main() {
  group('Profile', () {
    test('preserves schema fields and nullable values', () {
      final profile = _profile(birthDate: null, heightCm: null);

      expect(profile.id, '123e4567-e89b-42d3-a456-426614174000');
      expect(profile.singletonKey, 1);
      expect(profile.displayName, 'Lina');
      expect(profile.birthDate, isNull);
      expect(profile.heightCm, isNull);
      expect(profile.preferredLanguage, 'ar');
      expect(profile.preferredWeightUnit, 'kg');
      expect(profile.preferredDistanceUnit, 'km');
      expect(profile.createdAt, 1000);
      expect(profile.updatedAt, 2000);
    });

    test('compares all fields by value', () {
      final profile = _profile();
      final equalProfile = _profile();

      expect(profile, equalProfile);
      expect(profile.hashCode, equalProfile.hashCode);

      final differingProfiles = [
        _profile(id: '123e4567-e89b-42d3-a456-426614174002'),
        _profile(singletonKey: 2),
        _profile(displayName: 'Maya'),
        _profile(birthDate: null),
        _profile(heightCm: null),
        _profile(preferredLanguage: 'en'),
        _profile(preferredWeightUnit: 'lb'),
        _profile(preferredDistanceUnit: 'mi'),
        _profile(createdAt: 1001),
        _profile(updatedAt: 2001),
      ];

      for (final differingProfile in differingProfiles) {
        expect(profile, isNot(differingProfile));
      }
    });

    test('requires a canonical UUID v4 identity', () {
      expect(() => _profile(id: 'not-a-uuid'), throwsArgumentError);
    });
  });
}

Profile _profile({
  String id = '123e4567-e89b-42d3-a456-426614174000',
  int singletonKey = 1,
  String displayName = 'Lina',
  String? birthDate = '1990-01-01',
  double? heightCm = 172.5,
  String preferredLanguage = 'ar',
  String preferredWeightUnit = 'kg',
  String preferredDistanceUnit = 'km',
  int createdAt = 1000,
  int updatedAt = 2000,
}) => Profile(
  id: id,
  singletonKey: singletonKey,
  displayName: displayName,
  birthDate: birthDate,
  heightCm: heightCm,
  preferredLanguage: preferredLanguage,
  preferredWeightUnit: preferredWeightUnit,
  preferredDistanceUnit: preferredDistanceUnit,
  createdAt: createdAt,
  updatedAt: updatedAt,
);
