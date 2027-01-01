enum SessionType { strength, running }

enum SessionStatus { planned, completed, skipped }

enum RunType {
  easyRun,
  longRun,
  tempoRun,
  intervalTraining,
  recoveryRun,
  other,
}

enum ActivitySource { manual, strava }

String _sessionTypeValue(SessionType value) =>
    value == SessionType.running ? 'RUNNING' : 'STRENGTH';

String _statusValue(SessionStatus value) => switch (value) {
  SessionStatus.planned => 'PLANNED',
  SessionStatus.completed => 'COMPLETED',
  SessionStatus.skipped => 'SKIPPED',
};

String _runTypeValue(RunType value) => switch (value) {
  RunType.easyRun => 'EASY_RUN',
  RunType.longRun => 'LONG_RUN',
  RunType.tempoRun => 'TEMPO_RUN',
  RunType.intervalTraining => 'INTERVAL_TRAINING',
  RunType.recoveryRun => 'RECOVERY_RUN',
  RunType.other => 'OTHER',
};

String _sourceValue(ActivitySource value) =>
    value == ActivitySource.strava ? 'STRAVA' : 'MANUAL';

SessionType _sessionTypeFrom(String value) =>
    value == 'RUNNING' ? SessionType.running : SessionType.strength;

SessionStatus _statusFrom(String value) => switch (value) {
  'COMPLETED' => SessionStatus.completed,
  'SKIPPED' => SessionStatus.skipped,
  _ => SessionStatus.planned,
};

RunType? _runTypeFrom(String? value) => switch (value) {
  'EASY_RUN' => RunType.easyRun,
  'LONG_RUN' => RunType.longRun,
  'TEMPO_RUN' => RunType.tempoRun,
  'INTERVAL_TRAINING' => RunType.intervalTraining,
  'RECOVERY_RUN' => RunType.recoveryRun,
  'OTHER' => RunType.other,
  _ => null,
};

ActivitySource _sourceFrom(String value) =>
    value == 'STRAVA' ? ActivitySource.strava : ActivitySource.manual;

class TrainingSession {
  const TrainingSession({
    this.id,
    required this.sessionType,
    required this.scheduledDate,
    required this.status,
    required this.title,
    this.workoutDayId,
    this.runType,
    this.description,
    this.plannedDistanceKm,
    this.actualDistanceKm,
    this.durationSeconds,
    this.notes,
    this.source = ActivitySource.manual,
    this.externalId,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final SessionType sessionType;
  final DateTime scheduledDate;
  final SessionStatus status;
  final String title;
  final int? workoutDayId;
  final RunType? runType;
  final String? description;
  final double? plannedDistanceKm;
  final double? actualDistanceKm;
  final int? durationSeconds;
  final String? notes;
  final ActivitySource source;
  final String? externalId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  int? get averagePaceSecondsPerKm {
    final distance = actualDistanceKm;
    final duration = durationSeconds;
    if (distance == null ||
        distance <= 0 ||
        duration == null ||
        duration <= 0) {
      return null;
    }
    return (duration / distance).round();
  }

  TrainingSession copyWith({
    int? id,
    SessionType? sessionType,
    DateTime? scheduledDate,
    SessionStatus? status,
    String? title,
    int? workoutDayId,
    RunType? runType,
    String? description,
    double? plannedDistanceKm,
    double? actualDistanceKm,
    int? durationSeconds,
    String? notes,
    ActivitySource? source,
    String? externalId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => TrainingSession(
    id: id ?? this.id,
    sessionType: sessionType ?? this.sessionType,
    scheduledDate: scheduledDate ?? this.scheduledDate,
    status: status ?? this.status,
    title: title ?? this.title,
    workoutDayId: workoutDayId ?? this.workoutDayId,
    runType: runType ?? this.runType,
    description: description ?? this.description,
    plannedDistanceKm: plannedDistanceKm ?? this.plannedDistanceKm,
    actualDistanceKm: actualDistanceKm ?? this.actualDistanceKm,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    notes: notes ?? this.notes,
    source: source ?? this.source,
    externalId: externalId ?? this.externalId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, Object?> toMap({required int userId}) => {
    'user_id': userId,
    'session_type': _sessionTypeValue(sessionType),
    'scheduled_date': _dateOnly(scheduledDate),
    'status': _statusValue(status),
    'workout_day_id': workoutDayId,
    'title': title.trim(),
    'run_type': runType == null ? null : _runTypeValue(runType!),
    'description': _emptyToNull(description),
    'planned_distance_km': plannedDistanceKm,
    'actual_distance_km': actualDistanceKm,
    'duration_seconds': durationSeconds,
    'notes': _emptyToNull(notes),
    'source': _sourceValue(source),
    'external_id': externalId,
    'created_at': (createdAt ?? DateTime.now().toUtc()).toIso8601String(),
    'updated_at': (updatedAt ?? DateTime.now().toUtc()).toIso8601String(),
  };

  factory TrainingSession.fromMap(Map<String, Object?> row) => TrainingSession(
    id: row['id'] as int?,
    sessionType: _sessionTypeFrom(row['session_type'] as String),
    scheduledDate: DateTime.parse(row['scheduled_date'] as String),
    status: _statusFrom(row['status'] as String),
    title: row['title'] as String,
    workoutDayId: row['workout_day_id'] as int?,
    runType: _runTypeFrom(row['run_type'] as String?),
    description: row['description'] as String?,
    plannedDistanceKm: (row['planned_distance_km'] as num?)?.toDouble(),
    actualDistanceKm: (row['actual_distance_km'] as num?)?.toDouble(),
    durationSeconds: row['duration_seconds'] as int?,
    notes: row['notes'] as String?,
    source: _sourceFrom(row['source'] as String),
    externalId: row['external_id'] as String?,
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

String formatAveragePace(int? secondsPerKm) {
  if (secondsPerKm == null) return '—';
  final minutes = secondsPerKm ~/ 60;
  final seconds = secondsPerKm % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')} /km';
}
