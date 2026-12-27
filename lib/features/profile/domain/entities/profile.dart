import '../../../../core/validation/uuid.dart';

final class Profile {
  Profile({
    required this.id,
    required this.singletonKey,
    required this.displayName,
    required this.birthDate,
    required this.heightCm,
    required this.preferredLanguage,
    required this.preferredWeightUnit,
    required this.preferredDistanceUnit,
    required this.createdAt,
    required this.updatedAt,
  }) {
    requireCanonicalUuidV4(id, 'id');
  }

  final String id;
  final int singletonKey;
  final String displayName;
  final String? birthDate;
  final double? heightCm;
  final String preferredLanguage;
  final String preferredWeightUnit;
  final String preferredDistanceUnit;
  final int createdAt;
  final int updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Profile &&
          other.id == id &&
          other.singletonKey == singletonKey &&
          other.displayName == displayName &&
          other.birthDate == birthDate &&
          other.heightCm == heightCm &&
          other.preferredLanguage == preferredLanguage &&
          other.preferredWeightUnit == preferredWeightUnit &&
          other.preferredDistanceUnit == preferredDistanceUnit &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    singletonKey,
    displayName,
    birthDate,
    heightCm,
    preferredLanguage,
    preferredWeightUnit,
    preferredDistanceUnit,
    createdAt,
    updatedAt,
  );
}
