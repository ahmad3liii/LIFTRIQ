enum MediaCompressionStatus {
  none('none'),
  pending('pending'),
  completed('completed'),
  failed('failed'),
  unsupported('unsupported');

  const MediaCompressionStatus(this.value);

  final String value;

  String toValue() => value;

  static MediaCompressionStatus fromValue(String value) => switch (value) {
    'none' => MediaCompressionStatus.none,
    'pending' => MediaCompressionStatus.pending,
    'completed' => MediaCompressionStatus.completed,
    'failed' => MediaCompressionStatus.failed,
    'unsupported' => MediaCompressionStatus.unsupported,
    _ => throw ArgumentError.value(
      value,
      'value',
      'Unknown media compression status.',
    ),
  };
}
