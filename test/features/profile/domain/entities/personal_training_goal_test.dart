import 'package:flutter_test/flutter_test.dart';
import 'package:liftriq/features/profile/domain/entities/personal_training_goal.dart';
import 'package:liftriq/features/profile/domain/value_objects/goal_type.dart';

void main() {
  group('PersonalTrainingGoal', () {
    test('preserves schema fields, nullable values, and tombstone', () {
      final goal = _goal(
        goalType: GoalType.hypertrophyStrength,
        targetValue: null,
        targetUnit: null,
        targetDate: null,
        priority: 3,
        deletedAt: 3000,
      );

      expect(goal.id, '123e4567-e89b-42d3-a456-426614174000');
      expect(goal.profileId, '123e4567-e89b-42d3-a456-426614174001');
      expect(goal.goalType, GoalType.hypertrophyStrength);
      expect(goal.targetValue, isNull);
      expect(goal.targetUnit, isNull);
      expect(goal.targetDate, isNull);
      expect(goal.status, 'active');
      expect(goal.priority, 3);
      expect(goal.createdAt, 1000);
      expect(goal.updatedAt, 2000);
      expect(goal.deletedAt, 3000);
    });

    test('compares all fields by value', () {
      final goal = _goal();
      final equalGoal = _goal();

      expect(goal, equalGoal);
      expect(goal.hashCode, equalGoal.hashCode);

      final differingGoals = [
        _goal(id: '123e4567-e89b-42d3-a456-426614174002'),
        _goal(profileId: '123e4567-e89b-42d3-a456-426614174002'),
        _goal(goalType: GoalType.hypertrophy),
        _goal(targetValue: 71),
        _goal(targetUnit: 'lb'),
        _goal(targetDate: '2026-12-28'),
        _goal(status: 'paused'),
        _goal(priority: 2),
        _goal(createdAt: 1001),
        _goal(updatedAt: 2001),
        _goal(deletedAt: null),
      ];

      for (final differingGoal in differingGoals) {
        expect(goal, isNot(differingGoal));
      }
    });

    test('validates both goal and profile UUIDs', () {
      expect(() => _goal(id: 'invalid'), throwsArgumentError);
      expect(() => _goal(profileId: 'invalid'), throwsArgumentError);
    });
  });
}

PersonalTrainingGoal _goal({
  String id = '123e4567-e89b-42d3-a456-426614174000',
  String profileId = '123e4567-e89b-42d3-a456-426614174001',
  GoalType goalType = GoalType.strength,
  double? targetValue = 70,
  String? targetUnit = 'kg',
  String? targetDate = '2026-12-27',
  String status = 'active',
  int priority = 1,
  int createdAt = 1000,
  int updatedAt = 2000,
  int? deletedAt = 3000,
}) => PersonalTrainingGoal(
  id: id,
  profileId: profileId,
  goalType: goalType,
  targetValue: targetValue,
  targetUnit: targetUnit,
  targetDate: targetDate,
  status: status,
  priority: priority,
  createdAt: createdAt,
  updatedAt: updatedAt,
  deletedAt: deletedAt,
);
