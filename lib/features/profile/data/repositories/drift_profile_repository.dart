import '../../domain/entities/personal_training_goal.dart';
import '../../domain/entities/profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../database/profile_dao.dart';
import '../mappers/profile_mapper.dart';

final class DriftProfileRepository implements ProfileRepository {
  DriftProfileRepository({
    required ProfileDao profileDao,
    ProfileMapper mapper = const ProfileMapper(),
  }) : _profileDao = profileDao,
       _mapper = mapper;

  final ProfileDao _profileDao;
  final ProfileMapper _mapper;

  @override
  Future<Profile?> getCanonicalProfile() async {
    final model = await _profileDao.getCanonicalProfile();
    return model == null ? null : _mapper.toDomainProfile(model);
  }

  @override
  Future<bool> updateProfile(Profile profile) =>
      _profileDao.updateProfile(_mapper.toDatabaseProfile(profile));

  @override
  Future<PersonalTrainingGoal?> getGoal(String id) async {
    final model = await _profileDao.getGoal(id);
    return model == null ? null : _mapper.toDomainGoal(model);
  }

  @override
  Future<List<PersonalTrainingGoal>> getActiveGoals(String profileId) async {
    final models = await _profileDao.getGoalsForProfile(profileId);
    return models.map(_mapper.toDomainGoal).toList(growable: false);
  }

  @override
  Future<void> createGoal(PersonalTrainingGoal goal) async {
    await _profileDao.insertGoal(_mapper.toGoalCompanion(goal));
  }

  @override
  Future<bool> updateGoal(PersonalTrainingGoal goal) =>
      _profileDao.updateGoal(_mapper.toDatabaseGoal(goal));

  @override
  Future<bool> softDeleteGoal(String id, int deletedAt) async =>
      await _profileDao.softDeleteGoal(id, deletedAt) > 0;

  @override
  Future<bool> restoreGoal(String id, int updatedAt) async =>
      await _profileDao.restoreGoal(id, updatedAt) > 0;
}
