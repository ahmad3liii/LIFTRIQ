import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:liftriq/core/database/app_database.dart';
import 'package:liftriq/core/database/uuid.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase database;
  late String profileId;

  setUp(() async {
    database = AppDatabase.forTesting();
    await database.initialize();
    await database.profileDao.insertProfile(
      AppProfilesCompanion.insert(
        singletonKey: 1,
        displayName: 'LIFTRIQ User',
        preferredLanguage: 'en',
        preferredWeightUnit: 'kg',
        preferredDistanceUnit: 'km',
        createdAt: 1,
        updatedAt: 1,
      ),
    );
    profileId = (await database.profileDao.getCanonicalProfile())!.id;
  });

  tearDown(() => database.close());

  test(
    'nutrition goals support CRUD, nullable fields and active-date restore',
    () async {
      final id = newUuidV4();
      await database.nutritionDao.createNutritionGoal(
        NutritionGoalsCompanion.insert(
          id: Value(id),
          profileId: profileId,
          effectiveDate: '2026-01-10',
          createdAt: 10,
          updatedAt: 10,
        ),
      );
      var goal = (await database.nutritionDao.getNutritionGoal(id))!;
      expect(goal.caloriesKcal, isNull);
      expect(goal.proteinG, isNull);
      expect(goal.carbohydrateG, isNull);
      expect(goal.fatG, isNull);
      expect(goal.fiberG, isNull);

      expect(
        await database.nutritionDao.updateNutritionGoal(
          goal.copyWith(
            caloriesKcal: const Value(2200),
            proteinG: const Value(160),
            carbohydrateG: const Value(250),
            fatG: const Value(70),
            fiberG: const Value(30),
            updatedAt: 20,
          ),
        ),
        isTrue,
      );
      goal = (await database.nutritionDao.getNutritionGoal(id))!;
      expect(goal.caloriesKcal, 2200);

      await expectLater(
        database.nutritionDao.createNutritionGoal(
          NutritionGoalsCompanion.insert(
            profileId: profileId,
            effectiveDate: '2026-01-10',
            createdAt: 21,
            updatedAt: 21,
          ),
        ),
        throwsA(anything),
      );
      expect(await database.nutritionDao.softDeleteNutritionGoal(id, 30), 1);
      final replacementId = await database.nutritionDao.createNutritionGoal(
        NutritionGoalsCompanion.insert(
          profileId: profileId,
          effectiveDate: '2026-01-10',
          createdAt: 31,
          updatedAt: 31,
        ),
      );
      final replacement = (await database.select(database.nutritionGoals).get())
          .firstWhere(
            (row) => row.effectiveDate == '2026-01-10' && row.deletedAt == null,
          );
      expect(replacementId, greaterThan(0));
      await database.nutritionDao.softDeleteNutritionGoal(replacement.id, 35);
      expect(await database.nutritionDao.restoreNutritionGoal(id, 40), 1);
    },
  );

  test(
    'meal entry and item lifecycle preserves children and cascades',
    () async {
      final entryId = newUuidV4();
      await database.nutritionDao.createMealEntryWithItems(
        MealEntriesCompanion.insert(
          id: Value(entryId),
          profileId: profileId,
          loggedAt: _dayStart(),
          mealType: 'breakfast',
          createdAt: 10,
          updatedAt: 10,
        ),
        [
          MealItemsCompanion.insert(
            id: Value(newUuidV4()),
            mealEntryId: entryId,
            name: 'Oats',
            quantity: 100,
            quantityUnit: 'g',
            sortOrder: 1,
            createdAt: 10,
            updatedAt: 10,
          ),
          MealItemsCompanion.insert(
            id: Value(newUuidV4()),
            mealEntryId: entryId,
            name: 'Milk',
            quantity: 250,
            quantityUnit: 'ml',
            sortOrder: 2,
            createdAt: 10,
            updatedAt: 10,
          ),
        ],
      );
      final itemsBeforeDelete = await database.nutritionDao.getMealItems(
        entryId,
      );
      expect(itemsBeforeDelete, hasLength(2));
      final itemId = itemsBeforeDelete.first.id;
      expect(await database.nutritionDao.softDeleteMealEntry(entryId, 20), 1);
      expect(
        await database.nutritionDao.getMealEntriesForProfile(profileId),
        isEmpty,
      );
      expect(await database.nutritionDao.getMealItem(itemId), isNotNull);
      expect(await database.nutritionDao.restoreMealEntry(entryId, 30), 1);

      final items = await database.nutritionDao.getMealItems(entryId);
      expect(items, hasLength(2));
      await database.customStatement('DELETE FROM meal_entries WHERE id = ?', [
        entryId,
      ]);
      expect(await database.nutritionDao.getMealItems(entryId), isEmpty);
    },
  );

  test('meal item defaults, uniqueness, and item restore', () async {
    final entryId = newUuidV4();
    await database.nutritionDao.createMealEntry(
      MealEntriesCompanion.insert(
        id: Value(entryId),
        profileId: profileId,
        loggedAt: _dayStart(),
        mealType: 'lunch',
        createdAt: 10,
        updatedAt: 10,
      ),
    );
    final itemId = newUuidV4();
    await database.nutritionDao.createMealItem(
      MealItemsCompanion.insert(
        id: Value(itemId),
        mealEntryId: entryId,
        name: 'Rice',
        quantity: 1,
        quantityUnit: 'plate',
        sortOrder: 1,
        createdAt: 10,
        updatedAt: 10,
      ),
    );
    var item = (await database.nutritionDao.getMealItem(itemId))!;
    expect(item.caloriesKcal, 0);
    expect(item.proteinG, 0);
    expect(item.carbohydrateG, 0);
    expect(item.fatG, 0);
    expect(item.fiberG, 0);

    await expectLater(
      database.nutritionDao.createMealItem(
        MealItemsCompanion.insert(
          mealEntryId: entryId,
          name: 'Duplicate order',
          quantity: 1,
          quantityUnit: 'serving',
          sortOrder: 1,
          createdAt: 11,
          updatedAt: 11,
        ),
      ),
      throwsA(anything),
    );
    expect(await database.nutritionDao.softDeleteMealItem(itemId, 20), 1);
    await database.nutritionDao.createMealItem(
      MealItemsCompanion.insert(
        mealEntryId: entryId,
        name: 'Replacement',
        quantity: 1,
        quantityUnit: 'serving',
        sortOrder: 1,
        createdAt: 21,
        updatedAt: 21,
      ),
    );
    final replacement = (await database.nutritionDao.getMealItems(
      entryId,
    )).singleWhere((row) => row.name == 'Replacement');
    await database.nutritionDao.softDeleteMealItem(replacement.id, 25);
    expect(await database.nutritionDao.restoreMealItem(itemId, 30), 1);
  });

  test('daily nutrition and water totals use known fixture data', () async {
    final entryId = newUuidV4();
    await database.nutritionDao.createMealEntryWithItems(
      MealEntriesCompanion.insert(
        id: Value(entryId),
        profileId: profileId,
        loggedAt: _dayStart() + 1,
        mealType: 'snack',
        createdAt: 10,
        updatedAt: 10,
      ),
      [
        MealItemsCompanion.insert(
          mealEntryId: entryId,
          name: 'Yogurt',
          quantity: 1,
          quantityUnit: 'cup',
          caloriesKcal: const Value(150),
          proteinG: const Value(12),
          carbohydrateG: const Value(20),
          fatG: const Value(5),
          fiberG: const Value(2),
          sortOrder: 1,
          createdAt: 10,
          updatedAt: 10,
        ),
        MealItemsCompanion.insert(
          mealEntryId: entryId,
          name: 'Fruit',
          quantity: 1,
          quantityUnit: 'piece',
          caloriesKcal: const Value(90),
          proteinG: const Value(1),
          carbohydrateG: const Value(23),
          fatG: const Value(0),
          fiberG: const Value(4),
          sortOrder: 2,
          createdAt: 10,
          updatedAt: 10,
        ),
      ],
    );
    await database.nutritionDao.createWaterEntry(
      WaterEntriesCompanion.insert(
        profileId: profileId,
        loggedAt: _dayStart() + 100,
        amountMl: 300,
        createdAt: 10,
        updatedAt: 10,
      ),
    );
    await database.nutritionDao.createWaterEntry(
      WaterEntriesCompanion.insert(
        profileId: profileId,
        loggedAt: _dayStart() + 200,
        amountMl: 250,
        createdAt: 11,
        updatedAt: 11,
      ),
    );

    final totals = await database.nutritionDao.getDailyNutritionTotals(
      profileId,
      '2026-01-10',
    );
    expect(totals.caloriesKcal, 240);
    expect(totals.proteinG, 13);
    expect(totals.carbohydrateG, 43);
    expect(totals.fatG, 5);
    expect(totals.fiberG, 6);
    expect(
      await database.nutritionDao.getDailyWaterTotal(profileId, '2026-01-10'),
      550,
    );
  });

  test('water and profile ownership constraints', () async {
    await expectLater(
      database.nutritionDao.createWaterEntry(
        WaterEntriesCompanion.insert(
          profileId: newUuidV4(),
          loggedAt: 10,
          amountMl: 100,
          createdAt: 10,
          updatedAt: 10,
        ),
      ),
      throwsA(isA<StateError>()),
    );
    await expectLater(
      database.nutritionDao.createWaterEntry(
        WaterEntriesCompanion.insert(
          profileId: profileId,
          loggedAt: 10,
          amountMl: 0,
          createdAt: 10,
          updatedAt: 10,
        ),
      ),
      throwsA(anything),
    );
  });

  test('invalid meal transaction rolls back entry and items', () async {
    final entryId = newUuidV4();
    await expectLater(
      database.nutritionDao.createMealEntryWithItems(
        MealEntriesCompanion.insert(
          id: Value(entryId),
          profileId: profileId,
          loggedAt: _dayStart(),
          mealType: 'dinner',
          createdAt: 10,
          updatedAt: 10,
        ),
        [
          MealItemsCompanion.insert(
            mealEntryId: entryId,
            name: 'First',
            quantity: 1,
            quantityUnit: 'item',
            sortOrder: 1,
            createdAt: 10,
            updatedAt: 10,
          ),
          MealItemsCompanion.insert(
            mealEntryId: entryId,
            name: 'Second',
            quantity: 1,
            quantityUnit: 'item',
            sortOrder: 1,
            createdAt: 10,
            updatedAt: 10,
          ),
        ],
      ),
      throwsA(anything),
    );
    expect(await database.nutritionDao.getMealEntry(entryId), isNull);
  });
}

int _dayStart() => DateTime(2026, 1, 10).millisecondsSinceEpoch;
