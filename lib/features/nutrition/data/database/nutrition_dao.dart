import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/uuid.dart';

part 'nutrition_dao.g.dart';

@DriftAccessor(
  tables: [AppProfiles, NutritionGoals, MealEntries, MealItems, WaterEntries],
)
class NutritionDao extends DatabaseAccessor<AppDatabase>
    with _$NutritionDaoMixin {
  NutritionDao(super.db);

  Future<int> createNutritionGoal(NutritionGoalsCompanion goal) =>
      transaction(() async {
        _validateOptionalId(goal.id);
        _validateDate(goal.effectiveDate.value);
        await _requireProfile(goal.profileId.value);
        return into(nutritionGoals).insert(goal);
      });

  Future<NutritionGoal?> getNutritionGoal(String id) => (select(
    nutritionGoals,
  )..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<List<NutritionGoal>> getNutritionGoalsForProfile(String profileId) =>
      (select(nutritionGoals)
            ..where(
              (row) => row.profileId.equals(profileId) & row.deletedAt.isNull(),
            )
            ..orderBy([
              (row) => OrderingTerm.desc(row.effectiveDate),
              (row) => OrderingTerm.desc(row.createdAt),
            ]))
          .get();

  Future<bool> updateNutritionGoal(NutritionGoal goal) => transaction(() async {
    requireCanonicalUuidV4(goal.id, 'id');
    _validateDate(goal.effectiveDate);
    final previous = await (select(
      nutritionGoals,
    )..where((row) => row.id.equals(goal.id))).getSingleOrNull();
    if (previous == null) return false;
    _requireTimestampNotBefore(goal.updatedAt, previous.updatedAt);
    await _requireProfile(goal.profileId);
    return update(nutritionGoals).replace(goal);
  });

  Future<int> softDeleteNutritionGoal(String id, int deletedAt) => transaction(
    () async {
      requireCanonicalUuidV4(id, 'id');
      final goal =
          await (select(nutritionGoals)
                ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
              .getSingleOrNull();
      if (goal == null) return 0;
      _requireTimestampNotBefore(deletedAt, goal.updatedAt);
      return (update(nutritionGoals)..where((row) => row.id.equals(id))).write(
        NutritionGoalsCompanion(
          updatedAt: Value(deletedAt),
          deletedAt: Value(deletedAt),
        ),
      );
    },
  );

  Future<int> restoreNutritionGoal(String id, int updatedAt) => transaction(
    () async {
      requireCanonicalUuidV4(id, 'id');
      final goal =
          await (select(nutritionGoals)
                ..where((row) => row.id.equals(id) & row.deletedAt.isNotNull()))
              .getSingleOrNull();
      if (goal == null) return 0;
      _requireTimestampNotBefore(updatedAt, goal.updatedAt);
      await _requireProfile(goal.profileId);
      return (update(nutritionGoals)..where((row) => row.id.equals(id))).write(
        NutritionGoalsCompanion(
          updatedAt: Value(updatedAt),
          deletedAt: const Value(null),
        ),
      );
    },
  );

  Future<String> createMealEntryWithItems(
    MealEntriesCompanion entry,
    List<MealItemsCompanion> items,
  ) => transaction(() async {
    _validateOptionalId(entry.id);
    await _requireProfile(entry.profileId.value);
    final entryId = entry.id.present ? entry.id.value : newUuidV4();
    await into(mealEntries).insert(entry.copyWith(id: Value(entryId)));
    for (final item in items) {
      _validateOptionalId(item.id);
      await into(mealItems).insert(item.copyWith(mealEntryId: Value(entryId)));
    }
    return entryId;
  });

  Future<int> createMealEntry(MealEntriesCompanion entry) =>
      transaction(() async {
        _validateOptionalId(entry.id);
        await _requireProfile(entry.profileId.value);
        return into(mealEntries).insert(entry);
      });

  Future<MealEntry?> getMealEntry(String id) => (select(
    mealEntries,
  )..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<List<MealEntry>> getMealEntriesForProfile(String profileId) =>
      (select(mealEntries)
            ..where(
              (row) => row.profileId.equals(profileId) & row.deletedAt.isNull(),
            )
            ..orderBy([
              (row) => OrderingTerm.desc(row.loggedAt),
              (row) => OrderingTerm.desc(row.createdAt),
            ]))
          .get();

  Future<bool> updateMealEntry(MealEntry entry) => transaction(() async {
    requireCanonicalUuidV4(entry.id, 'id');
    final previous = await (select(
      mealEntries,
    )..where((row) => row.id.equals(entry.id))).getSingleOrNull();
    if (previous == null) return false;
    _requireTimestampNotBefore(entry.updatedAt, previous.updatedAt);
    await _requireProfile(entry.profileId);
    return update(mealEntries).replace(entry);
  });

  Future<int> softDeleteMealEntry(String id, int deletedAt) =>
      transaction(() async {
        final entry =
            await (select(mealEntries)
                  ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
                .getSingleOrNull();
        if (entry == null) return 0;
        _requireTimestampNotBefore(deletedAt, entry.updatedAt);
        return (update(mealEntries)..where((row) => row.id.equals(id))).write(
          MealEntriesCompanion(
            updatedAt: Value(deletedAt),
            deletedAt: Value(deletedAt),
          ),
        );
      });

  Future<int> restoreMealEntry(String id, int updatedAt) => transaction(
    () async {
      requireCanonicalUuidV4(id, 'id');
      final entry =
          await (select(mealEntries)
                ..where((row) => row.id.equals(id) & row.deletedAt.isNotNull()))
              .getSingleOrNull();
      if (entry == null) return 0;
      _requireTimestampNotBefore(updatedAt, entry.updatedAt);
      await _requireProfile(entry.profileId);
      return (update(mealEntries)..where((row) => row.id.equals(id))).write(
        MealEntriesCompanion(
          updatedAt: Value(updatedAt),
          deletedAt: const Value(null),
        ),
      );
    },
  );

  Future<int> createMealItem(MealItemsCompanion item) => transaction(() async {
    _validateOptionalId(item.id);
    await _requireActiveMealEntry(item.mealEntryId.value);
    return into(mealItems).insert(item);
  });

  Future<MealItem?> getMealItem(String id) =>
      (select(mealItems)..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<List<MealItem>> getMealItems(String mealEntryId) =>
      (select(mealItems)
            ..where(
              (row) =>
                  row.mealEntryId.equals(mealEntryId) & row.deletedAt.isNull(),
            )
            ..orderBy([(row) => OrderingTerm.asc(row.sortOrder)]))
          .get();

  Future<bool> updateMealItem(MealItem item) => transaction(() async {
    requireCanonicalUuidV4(item.id, 'id');
    final previous = await (select(
      mealItems,
    )..where((row) => row.id.equals(item.id))).getSingleOrNull();
    if (previous == null) return false;
    _requireTimestampNotBefore(item.updatedAt, previous.updatedAt);
    await _requireActiveMealEntry(item.mealEntryId);
    return update(mealItems).replace(item);
  });

  Future<int> softDeleteMealItem(String id, int deletedAt) =>
      transaction(() async {
        requireCanonicalUuidV4(id, 'id');
        final item =
            await (select(mealItems)
                  ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
                .getSingleOrNull();
        if (item == null) return 0;
        _requireTimestampNotBefore(deletedAt, item.updatedAt);
        return (update(mealItems)..where((row) => row.id.equals(id))).write(
          MealItemsCompanion(
            updatedAt: Value(deletedAt),
            deletedAt: Value(deletedAt),
          ),
        );
      });

  Future<int> restoreMealItem(String id, int updatedAt) => transaction(
    () async {
      requireCanonicalUuidV4(id, 'id');
      final item =
          await (select(mealItems)
                ..where((row) => row.id.equals(id) & row.deletedAt.isNotNull()))
              .getSingleOrNull();
      if (item == null) return 0;
      _requireTimestampNotBefore(updatedAt, item.updatedAt);
      await _requireActiveMealEntry(item.mealEntryId);
      return (update(mealItems)..where((row) => row.id.equals(id))).write(
        MealItemsCompanion(
          updatedAt: Value(updatedAt),
          deletedAt: const Value(null),
        ),
      );
    },
  );

  Future<int> createWaterEntry(WaterEntriesCompanion entry) =>
      transaction(() async {
        _validateOptionalId(entry.id);
        await _requireProfile(entry.profileId.value);
        return into(waterEntries).insert(entry);
      });

  Future<WaterEntry?> getWaterEntry(String id) => (select(
    waterEntries,
  )..where((row) => row.id.equals(id))).getSingleOrNull();

  Future<List<WaterEntry>> getWaterEntriesForProfile(String profileId) =>
      (select(waterEntries)
            ..where(
              (row) => row.profileId.equals(profileId) & row.deletedAt.isNull(),
            )
            ..orderBy([
              (row) => OrderingTerm.desc(row.loggedAt),
              (row) => OrderingTerm.desc(row.createdAt),
            ]))
          .get();

  Future<bool> updateWaterEntry(WaterEntry entry) => transaction(() async {
    requireCanonicalUuidV4(entry.id, 'id');
    final previous = await (select(
      waterEntries,
    )..where((row) => row.id.equals(entry.id))).getSingleOrNull();
    if (previous == null) return false;
    _requireTimestampNotBefore(entry.updatedAt, previous.updatedAt);
    await _requireProfile(entry.profileId);
    return update(waterEntries).replace(entry);
  });

  Future<int> softDeleteWaterEntry(String id, int deletedAt) =>
      transaction(() async {
        requireCanonicalUuidV4(id, 'id');
        final entry =
            await (select(waterEntries)
                  ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
                .getSingleOrNull();
        if (entry == null) return 0;
        _requireTimestampNotBefore(deletedAt, entry.updatedAt);
        return (update(waterEntries)..where((row) => row.id.equals(id))).write(
          WaterEntriesCompanion(
            updatedAt: Value(deletedAt),
            deletedAt: Value(deletedAt),
          ),
        );
      });

  Future<int> restoreWaterEntry(String id, int updatedAt) => transaction(
    () async {
      requireCanonicalUuidV4(id, 'id');
      final entry =
          await (select(waterEntries)
                ..where((row) => row.id.equals(id) & row.deletedAt.isNotNull()))
              .getSingleOrNull();
      if (entry == null) return 0;
      _requireTimestampNotBefore(updatedAt, entry.updatedAt);
      await _requireProfile(entry.profileId);
      return (update(waterEntries)..where((row) => row.id.equals(id))).write(
        WaterEntriesCompanion(
          updatedAt: Value(updatedAt),
          deletedAt: const Value(null),
        ),
      );
    },
  );

  Future<NutritionTotals> getDailyNutritionTotals(
    String profileId,
    String date,
  ) => transaction(() async {
    await _requireProfile(profileId);
    final range = _localDayRange(date);
    final entries =
        await (select(mealEntries)..where(
              (row) =>
                  row.profileId.equals(profileId) &
                  row.deletedAt.isNull() &
                  row.loggedAt.isBiggerOrEqualValue(range.start) &
                  row.loggedAt.isSmallerThanValue(range.end),
            ))
            .get();
    var calories = 0.0;
    var protein = 0.0;
    var carbohydrate = 0.0;
    var fat = 0.0;
    var fiber = 0.0;
    for (final entry in entries) {
      final items =
          await (select(mealItems)..where(
                (row) =>
                    row.mealEntryId.equals(entry.id) & row.deletedAt.isNull(),
              ))
              .get();
      for (final item in items) {
        calories += item.caloriesKcal;
        protein += item.proteinG;
        carbohydrate += item.carbohydrateG;
        fat += item.fatG;
        fiber += item.fiberG;
      }
    }
    return NutritionTotals(
      caloriesKcal: calories,
      proteinG: protein,
      carbohydrateG: carbohydrate,
      fatG: fat,
      fiberG: fiber,
    );
  });

  Future<double> getDailyWaterTotal(String profileId, String date) =>
      transaction(() async {
        await _requireProfile(profileId);
        final range = _localDayRange(date);
        final entries =
            await (select(waterEntries)..where(
                  (row) =>
                      row.profileId.equals(profileId) &
                      row.deletedAt.isNull() &
                      row.loggedAt.isBiggerOrEqualValue(range.start) &
                      row.loggedAt.isSmallerThanValue(range.end),
                ))
                .get();
        return entries.fold<double>(0, (sum, row) => sum + row.amountMl);
      });

  Future<void> _requireProfile(String id) async {
    final profile = await (select(
      appProfiles,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    if (profile == null) throw StateError('Profile $id does not exist.');
  }

  Future<MealEntry> _requireActiveMealEntry(String id) async {
    requireCanonicalUuidV4(id, 'mealEntryId');
    final entry =
        await (select(mealEntries)
              ..where((row) => row.id.equals(id) & row.deletedAt.isNull()))
            .getSingleOrNull();
    if (entry == null) {
      throw StateError('Meal entry $id does not exist or is deleted.');
    }
    return entry;
  }
}

class NutritionTotals {
  final double caloriesKcal;
  final double proteinG;
  final double carbohydrateG;
  final double fatG;
  final double fiberG;

  const NutritionTotals({
    required this.caloriesKcal,
    required this.proteinG,
    required this.carbohydrateG,
    required this.fatG,
    required this.fiberG,
  });
}

class _DayRange {
  final int start;
  final int end;

  const _DayRange(this.start, this.end);
}

void _validateOptionalId(Value<String> id) {
  if (id.present) requireCanonicalUuidV4(id.value, 'id');
}

void _validateDate(String value) {
  if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
    throw ArgumentError.value(value, 'date', 'Must use YYYY-MM-DD.');
  }
  final parts = value.split('-').map(int.parse).toList();
  final date = DateTime(parts[0], parts[1], parts[2]);
  if (date.year != parts[0] || date.month != parts[1] || date.day != parts[2]) {
    throw ArgumentError.value(value, 'date', 'Must be a valid calendar date.');
  }
}

_DayRange _localDayRange(String date) {
  _validateDate(date);
  final parts = date.split('-').map(int.parse).toList();
  final start = DateTime(parts[0], parts[1], parts[2]);
  final end = start.add(const Duration(days: 1));
  return _DayRange(start.millisecondsSinceEpoch, end.millisecondsSinceEpoch);
}

void _requireTimestampNotBefore(int timestamp, int previous) {
  if (timestamp < previous) {
    throw ArgumentError.value(
      timestamp,
      'timestamp',
      'Must not precede $previous.',
    );
  }
}
