import '../../../../core/validation/uuid.dart';
import '../value_objects/goal_type.dart';

final class PersonalTrainingGoal {
  PersonalTrainingGoal({
    required this.id,
    required this.profileId,
    required this.goalType,
    required this.targetValue,
    required this.targetUnit,
    required this.targetDate,
    required this.status,
    required this.priority,
    required this.createdAt,
    required this.updatedAt,
    required this.deletedAt,
  }) {
    requireCanonicalUuidV4(id, 'id');
    requireCanonicalUuidV4(profileId, 'profileId');
  }

  final String id;
  final String profileId;
  final GoalType goalType;
  final double? targetValue;
  final String? targetUnit;
  final String? targetDate;
  final String status;
  final int priority;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PersonalTrainingGoal &&
          other.id == id &&
          other.profileId == profileId &&
          other.goalType == goalType &&
          other.targetValue == targetValue &&
          other.targetUnit == targetUnit &&
          other.targetDate == targetDate &&
          other.status == status &&
          other.priority == priority &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt &&
          other.deletedAt == deletedAt;

  @override
  int get hashCode => Object.hash(
    id,
    profileId,
    goalType,
    targetValue,
    targetUnit,
    targetDate,
    status,
    priority,
    createdAt,
    updatedAt,
    deletedAt,
  );
}
