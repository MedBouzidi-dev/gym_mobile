class BodyMeasurement {
  const BodyMeasurement({
    this.id,
    required this.measurementDate,
    required this.weightKg,
    required this.heightCm,
    this.bodyFatPercentage,
    this.muscleMassPercentage,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final DateTime measurementDate;
  final double weightKg;
  final double heightCm;
  final double? bodyFatPercentage;
  final double? muscleMassPercentage;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Map<String, Object?> toMap({required int userId}) => {
    'user_id': userId,
    'measurement_date': _dateOnly(measurementDate),
    'weight_kg': weightKg,
    'height_cm': heightCm,
    'body_fat_percentage': bodyFatPercentage,
    'muscle_mass_percentage': muscleMassPercentage,
    'notes': _emptyToNull(notes),
    'created_at': (createdAt ?? DateTime.now().toUtc()).toIso8601String(),
    'updated_at': (updatedAt ?? DateTime.now().toUtc()).toIso8601String(),
  };

  factory BodyMeasurement.fromMap(Map<String, Object?> row) => BodyMeasurement(
    id: row['id'] as int?,
    measurementDate: DateTime.parse(row['measurement_date'] as String),
    weightKg: (row['weight_kg'] as num).toDouble(),
    heightCm: (row['height_cm'] as num).toDouble(),
    bodyFatPercentage: (row['body_fat_percentage'] as num?)?.toDouble(),
    muscleMassPercentage: (row['muscle_mass_percentage'] as num?)?.toDouble(),
    notes: row['notes'] as String?,
    createdAt: DateTime.tryParse(row['created_at'] as String),
    updatedAt: DateTime.tryParse(row['updated_at'] as String),
  );
}

String _dateOnly(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

String? _emptyToNull(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
