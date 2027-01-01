import '../data/activity_repository.dart';
import '../models/training_session.dart';

abstract interface class ActivityImportService {
  Future<TrainingSession> saveActivity(TrainingSession session);
}

class ManualActivityService implements ActivityImportService {
  ManualActivityService({ActivityRepository? repository})
    : _repository = repository ?? ActivityRepository();

  final ActivityRepository _repository;

  @override
  Future<TrainingSession> saveActivity(TrainingSession session) {
    if (session.source != ActivitySource.manual) {
      throw ArgumentError('Manual recording only accepts MANUAL activities');
    }
    return _repository.save(session);
  }

  Future<List<TrainingSession>> getBetween(DateTime start, DateTime end) =>
      _repository.getBetween(start, end);

  Future<TrainingSession> createRunning({
    required DateTime date,
    required String title,
    required RunType runType,
    required SessionStatus status,
    double? plannedDistanceKm,
    String? description,
  }) => saveActivity(
    TrainingSession(
      sessionType: SessionType.running,
      scheduledDate: date,
      status: status,
      title: title,
      runType: runType,
      plannedDistanceKm: plannedDistanceKm,
      description: description,
    ),
  );

  Future<TrainingSession> completeRunning({
    required TrainingSession session,
    required double actualDistanceKm,
    required int durationSeconds,
    String? notes,
  }) {
    if (session.sessionType != SessionType.running) {
      throw ArgumentError('Only running sessions can be completed here');
    }
    return saveActivity(
      TrainingSession(
        id: session.id,
        sessionType: session.sessionType,
        scheduledDate: session.scheduledDate,
        status: SessionStatus.completed,
        title: session.title,
        runType: session.runType,
        description: session.description,
        plannedDistanceKm: session.plannedDistanceKm,
        actualDistanceKm: actualDistanceKm,
        durationSeconds: durationSeconds,
        notes: notes,
        source: session.source,
        externalId: session.externalId,
        createdAt: session.createdAt,
      ),
    );
  }

  Future<void> delete(int id) => _repository.delete(id);

  Future<TrainingSession> saveStrengthOccurrence({
    required int workoutDayId,
    required DateTime date,
    required String title,
    required SessionStatus status,
  }) => _repository.saveStrengthOccurrence(
    workoutDayId: workoutDayId,
    date: date,
    title: title,
    status: status,
  );
}
