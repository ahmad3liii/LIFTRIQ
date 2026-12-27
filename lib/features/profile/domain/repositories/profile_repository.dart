import '../entities/personal_training_goal.dart';
import '../entities/profile.dart';

abstract interface class ProfileRepository {
  Future<Profile?> getCanonicalProfile();

  Future<bool> updateProfile(Profile profile);

  Future<PersonalTrainingGoal?> getGoal(String id);

  Future<List<PersonalTrainingGoal>> getActiveGoals(String profileId);

  Future<void> createGoal(PersonalTrainingGoal goal);

  Future<bool> updateGoal(PersonalTrainingGoal goal);

  Future<bool> softDeleteGoal(String id, int deletedAt);

  Future<bool> restoreGoal(String id, int updatedAt);
}
