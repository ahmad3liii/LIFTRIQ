import 'package:flutter_test/flutter_test.dart';
import 'package:liftriq/features/profile/domain/value_objects/goal_type.dart';

void main() {
  group('GoalType', () {
    test('contains exactly the database-supported values', () {
      expect(GoalType.values.map((goalType) => goalType.value), [
        'hypertrophy',
        'strength',
        'fat_loss',
        'fitness',
        'hypertrophy_strength',
      ]);
    });

    test('parses supported values and rejects unknown values', () {
      for (final goalType in GoalType.values) {
        expect(GoalType.fromValue(goalType.value), goalType);
      }

      expect(() => GoalType.fromValue('unknown'), throwsArgumentError);
    });
  });
}
