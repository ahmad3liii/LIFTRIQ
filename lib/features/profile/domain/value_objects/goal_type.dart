enum GoalType {
  hypertrophy('hypertrophy'),
  strength('strength'),
  fatLoss('fat_loss'),
  fitness('fitness'),
  hypertrophyStrength('hypertrophy_strength');

  const GoalType(this.value);

  final String value;

  static GoalType fromValue(String value) => switch (value) {
    'hypertrophy' => GoalType.hypertrophy,
    'strength' => GoalType.strength,
    'fat_loss' => GoalType.fatLoss,
    'fitness' => GoalType.fitness,
    'hypertrophy_strength' => GoalType.hypertrophyStrength,
    _ => throw ArgumentError.value(value, 'value', 'Unknown goal type.'),
  };
}
