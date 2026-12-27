import 'package:drift/drift.dart' show Value;

import '../../../../core/database/app_database.dart' as db;
import '../../domain/entities/personal_training_goal.dart';
import '../../domain/entities/profile.dart';
import '../../domain/value_objects/goal_type.dart';

final class ProfileMapper {
  const ProfileMapper();

  Profile toDomainProfile(db.AppProfile model) => Profile(
    id: model.id,
    singletonKey: model.singletonKey,
    displayName: model.displayName,
    birthDate: model.birthDate,
    heightCm: model.heightCm,
    preferredLanguage: model.preferredLanguage,
    preferredWeightUnit: model.preferredWeightUnit,
    preferredDistanceUnit: model.preferredDistanceUnit,
    createdAt: model.createdAt,
    updatedAt: model.updatedAt,
  );

  db.AppProfile toDatabaseProfile(Profile entity) => db.AppProfile(
    id: entity.id,
    singletonKey: entity.singletonKey,
    displayName: entity.displayName,
    birthDate: entity.birthDate,
    heightCm: entity.heightCm,
    preferredLanguage: entity.preferredLanguage,
    preferredWeightUnit: entity.preferredWeightUnit,
    preferredDistanceUnit: entity.preferredDistanceUnit,
    createdAt: entity.createdAt,
    updatedAt: entity.updatedAt,
  );

  PersonalTrainingGoal toDomainGoal(db.PersonalTrainingGoal model) =>
      PersonalTrainingGoal(
        id: model.id,
        profileId: model.profileId,
        goalType: GoalType.fromValue(model.goalType),
        targetValue: model.targetValue,
        targetUnit: model.targetUnit,
        targetDate: model.targetDate,
        status: model.status,
        priority: model.priority,
        createdAt: model.createdAt,
        updatedAt: model.updatedAt,
        deletedAt: model.deletedAt,
      );

  db.PersonalTrainingGoal toDatabaseGoal(PersonalTrainingGoal entity) =>
      db.PersonalTrainingGoal(
        id: entity.id,
        profileId: entity.profileId,
        goalType: entity.goalType.value,
        targetValue: entity.targetValue,
        targetUnit: entity.targetUnit,
        targetDate: entity.targetDate,
        status: entity.status,
        priority: entity.priority,
        createdAt: entity.createdAt,
        updatedAt: entity.updatedAt,
        deletedAt: entity.deletedAt,
      );

  db.PersonalTrainingGoalsCompanion toGoalCompanion(
    PersonalTrainingGoal entity,
  ) => db.PersonalTrainingGoalsCompanion.insert(
    id: Value(entity.id),
    profileId: entity.profileId,
    goalType: entity.goalType.value,
    targetValue: Value(entity.targetValue),
    targetUnit: Value(entity.targetUnit),
    targetDate: Value(entity.targetDate),
    status: entity.status,
    priority: Value(entity.priority),
    createdAt: entity.createdAt,
    updatedAt: entity.updatedAt,
    deletedAt: Value(entity.deletedAt),
  );
}
