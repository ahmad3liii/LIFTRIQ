enum MediaIntegrityStatus {
  verified('verified'),
  pending('pending'),
  missing('missing'),
  invalid('invalid');

  const MediaIntegrityStatus(this.value);

  final String value;

  String toValue() => value;

  static MediaIntegrityStatus fromValue(String value) => switch (value) {
    'verified' => MediaIntegrityStatus.verified,
    'pending' => MediaIntegrityStatus.pending,
    'missing' => MediaIntegrityStatus.missing,
    'invalid' => MediaIntegrityStatus.invalid,
    _ => throw ArgumentError.value(
      value,
      'value',
      'Unknown media integrity status.',
    ),
  };
}
