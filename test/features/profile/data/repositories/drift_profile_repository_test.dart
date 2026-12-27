import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:liftriq/core/database/app_database.dart'
    hide PersonalTrainingGoal;
import 'package:liftriq/features/profile/data/repositories/drift_profile_repository.dart';
import 'package:liftriq/features/profile/domain/entities/personal_training_goal.dart';
import 'package:liftriq/features/profile/domain/entities/profile.dart';
import 'package:liftriq/features/profile/domain/value_objects/goal_type.dart';

void main() {
  late AppDatabase database;
  late DriftProfileRepository repository;

  const profileId = '123e4567-e89b-42d3-a456-426614174000';

  setUp(() async {
    database = AppDatabase.forTesting();
    await database.initialize();
    await database.profileDao.insertProfile(
      AppProfilesCompanion.insert(
        id: const Value(profileId),
        singletonKey: 1,
        displayName: 'Lina',
        birthDate: const Value(null),
        heightCm: const Value(172.5),
        preferredLanguage: 'ar',
        preferredWeightUnit: 'kg',
        preferredDistanceUnit: 'km',
        createdAt: 1000,
        updatedAt: 1000,
      ),
    );
    repository = DriftProfileRepository(profileDao: database.profileDao);
  });

  tearDown(() async {
    await database.close();
  });

  test('retrieves and updates the canonical profile', () async {
    final original = _profile();
    expect(await repository.getCanonicalProfile(), original);

    final updated = _profile(displayName: 'Updated', updatedAt: 2000);
    expect(await repository.updateProfile(updated), isTrue);
    expect(await repository.getCanonicalProfile(), updated);
  });

  test(
    'creates, retrieves, updates, lists, deletes, and restores goals',
    () async {
      final lowerPriority = _goal(
        id: '123e4567-e89b-42d3-a456-426614174001',
        priority: 2,
      );
      final higherPriority = _goal(
        id: '123e4567-e89b-42d3-a456-426614174002',
        goalType: GoalType.hypertrophy,
        priority: 0,
      );
      await repository.createGoal(lowerPriority);
      await repository.createGoal(higherPriority);

      expect(await repository.getGoal(lowerPriority.id), lowerPriority);
      expect(await repository.getActiveGoals(profileId), [
        higherPriority,
        lowerPriority,
      ]);
      expect(
        await repository.getActiveGoals('123e4567-e89b-42d3-a456-426614174003'),
        isEmpty,
      );

      final updated = _goal(
        id: lowerPriority.id,
        priority: lowerPriority.priority,
        status: 'paused',
        updatedAt: 2000,
      );
      expect(await repository.updateGoal(updated), isTrue);
      expect(await repository.getGoal(updated.id), updated);

      expect(await repository.softDeleteGoal(updated.id, 3000), isTrue);
      expect(
        await repository.getGoal(updated.id),
        _goal(
          id: updated.id,
          priority: updated.priority,
          status: updated.status,
          updatedAt: 3000,
          deletedAt: 3000,
        ),
      );
      expect(await repository.getActiveGoals(profileId), [higherPriority]);

      expect(await repository.restoreGoal(updated.id, 4000), isTrue);
      expect(
        await repository.getGoal(updated.id),
        _goal(
          id: updated.id,
          priority: updated.priority,
          status: updated.status,
          updatedAt: 4000,
        ),
      );
    },
  );

  test('enforces profile ownership and active-priority uniqueness', () async {
    final ownedGoal = _goal(
      id: '123e4567-e89b-42d3-a456-426614174001',
      priority: 0,
    );
    await repository.createGoal(ownedGoal);

    await expectLater(
      repository.createGoal(
        _goal(
          id: '123e4567-e89b-42d3-a456-426614174002',
          profileId: '123e4567-e89b-42d3-a456-426614174003',
          priority: 1,
        ),
      ),
      throwsA(isA<Exception>()),
    );
    await expectLater(
      repository.createGoal(
        _goal(id: '123e4567-e89b-42d3-a456-426614174004', priority: 0),
      ),
      throwsA(isA<Exception>()),
    );

    expect(await repository.softDeleteGoal(ownedGoal.id, 3000), isTrue);
    final replacement = _goal(
      id: '123e4567-e89b-42d3-a456-426614174005',
      priority: 0,
    );
    await repository.createGoal(replacement);

    await expectLater(
      repository.restoreGoal(ownedGoal.id, 4000),
      throwsA(isA<Exception>()),
    );
    expect((await repository.getGoal(ownedGoal.id))?.deletedAt, 3000);
    expect(await repository.getActiveGoals(profileId), [replacement]);
  });
}

Profile _profile({String displayName = 'Lina', int updatedAt = 1000}) =>
    Profile(
      id: '123e4567-e89b-42d3-a456-426614174000',
      singletonKey: 1,
      displayName: displayName,
      birthDate: null,
      heightCm: 172.5,
      preferredLanguage: 'ar',
      preferredWeightUnit: 'kg',
      preferredDistanceUnit: 'km',
      createdAt: 1000,
      updatedAt: updatedAt,
    );

PersonalTrainingGoal _goal({
  String id = '123e4567-e89b-42d3-a456-426614174006',
  String profileId = '123e4567-e89b-42d3-a456-426614174000',
  GoalType goalType = GoalType.strength,
  double? targetValue = 70,
  String? targetUnit = 'kg',
  String? targetDate = '2026-12-27',
  String status = 'active',
  int priority = 1,
  int createdAt = 1000,
  int updatedAt = 1000,
  int? deletedAt,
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
