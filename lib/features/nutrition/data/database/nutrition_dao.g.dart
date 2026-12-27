// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nutrition_dao.dart';

// ignore_for_file: type=lint
mixin _$NutritionDaoMixin on DatabaseAccessor<AppDatabase> {
  $AppProfilesTable get appProfiles => attachedDatabase.appProfiles;
  $NutritionGoalsTable get nutritionGoals => attachedDatabase.nutritionGoals;
  $MealEntriesTable get mealEntries => attachedDatabase.mealEntries;
  $MealItemsTable get mealItems => attachedDatabase.mealItems;
  $WaterEntriesTable get waterEntries => attachedDatabase.waterEntries;
  NutritionDaoManager get managers => NutritionDaoManager(this);
}

class NutritionDaoManager {
  final _$NutritionDaoMixin _db;
  NutritionDaoManager(this._db);
  $$AppProfilesTableTableManager get appProfiles =>
      $$AppProfilesTableTableManager(_db.attachedDatabase, _db.appProfiles);
  $$NutritionGoalsTableTableManager get nutritionGoals =>
      $$NutritionGoalsTableTableManager(
        _db.attachedDatabase,
        _db.nutritionGoals,
      );
  $$MealEntriesTableTableManager get mealEntries =>
      $$MealEntriesTableTableManager(_db.attachedDatabase, _db.mealEntries);
  $$MealItemsTableTableManager get mealItems =>
      $$MealItemsTableTableManager(_db.attachedDatabase, _db.mealItems);
  $$WaterEntriesTableTableManager get waterEntries =>
      $$WaterEntriesTableTableManager(_db.attachedDatabase, _db.waterEntries);
}
