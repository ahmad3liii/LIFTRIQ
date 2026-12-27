import 'package:flutter_test/flutter_test.dart';
import 'package:liftriq/features/profile/data/mappers/profile_mapper.dart';
import 'package:liftriq/features/profile/domain/entities/personal_training_goal.dart';
import 'package:liftriq/features/profile/domain/entities/profile.dart';
import 'package:liftriq/features/profile/domain/value_objects/goal_type.dart';

void main() {
  const mapper = ProfileMapper();

  test(
    'maps profile fields in both directions, preserving nullable values',
    () {
      final profile = Profile(
        id: '123e4567-e89b-42d3-a456-426614174000',
        singletonKey: 1,
        displayName: 'Lina',
        birthDate: null,
        heightCm: 172.5,
        preferredLanguage: 'ar',
        preferredWeightUnit: 'kg',
        preferredDistanceUnit: 'km',
        createdAt: 1000,
        updatedAt: 2000,
      );

      expect(
        mapper.toDomainProfile(mapper.toDatabaseProfile(profile)),
        profile,
      );
    },
  );

  test('maps deleted goals and nullable fields in both directions', () {
    final goal = PersonalTrainingGoal(
      id: '123e4567-e89b-42d3-a456-426614174001',
      profileId: '123e4567-e89b-42d3-a456-426614174000',
      goalType: GoalType.hypertrophyStrength,
      targetValue: null,
      targetUnit: null,
      targetDate: null,
      status: 'paused',
      priority: 2,
      createdAt: 1000,
      updatedAt: 3000,
      deletedAt: 3000,
    );

    expect(mapper.toDomainGoal(mapper.toDatabaseGoal(goal)), goal);

    final companion = mapper.toGoalCompanion(goal);
    expect(companion.id.value, goal.id);
    expect(companion.profileId.value, goal.profileId);
    expect(companion.goalType.value, goal.goalType.value);
    expect(companion.targetValue.present, isTrue);
    expect(companion.targetValue.value, isNull);
    expect(companion.targetUnit.present, isTrue);
    expect(companion.targetUnit.value, isNull);
    expect(companion.targetDate.present, isTrue);
    expect(companion.targetDate.value, isNull);
    expect(companion.status.value, goal.status);
    expect(companion.priority.value, goal.priority);
    expect(companion.createdAt.value, goal.createdAt);
    expect(companion.updatedAt.value, goal.updatedAt);
    expect(companion.deletedAt.present, isTrue);
    expect(companion.deletedAt.value, goal.deletedAt);
  });
}
