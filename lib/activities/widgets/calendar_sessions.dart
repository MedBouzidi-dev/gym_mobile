import '../../model/workout.dart';
import '../models/training_session.dart';
import 'weekly_calendar.dart';

Map<String, List<TrainingSession>> buildCalendarSessions({
  required DateTime weekStart,
  required WorkoutProgram? activeProgram,
  required List<TrainingSession> persistedSessions,
}) {
  final result = <String, List<TrainingSession>>{};
  for (var offset = 0; offset < 7; offset++) {
    final date = weekStart.add(Duration(days: offset));
    final key = calendarDateKey(date);
    final entries = <TrainingSession>[];
    final matching = persistedSessions.where(
      (session) => calendarDateKey(session.scheduledDate) == key,
    );
    entries.addAll(
      matching.where((session) => session.sessionType == SessionType.running),
    );

    final persistedStrength = matching
        .where((session) => session.sessionType == SessionType.strength)
        .toList();
    final consumedStrengthIds = <int>{};
    final dayName = _weekdayName(date.weekday);
    final plannedDay = activeProgram?.days
        .where((day) => day.dayOfWeek == dayName)
        .firstOrNull;

    if (plannedDay != null && !plannedDay.restDay) {
      final existing = persistedStrength
          .where((session) => session.workoutDayId == plannedDay.id)
          .firstOrNull;
      if (existing != null) {
        entries.add(existing);
        if (existing.id != null) consumedStrengthIds.add(existing.id!);
      } else {
        entries.add(
          TrainingSession(
            sessionType: SessionType.strength,
            scheduledDate: date,
            status: SessionStatus.planned,
            workoutDayId: plannedDay.id,
            title: '${activeProgram!.name} · Strength',
          ),
        );
      }
    }

    entries.addAll(
      persistedStrength.where(
        (session) =>
            session.id == null || !consumedStrengthIds.contains(session.id),
      ),
    );
    result[key] = entries;
  }
  return result;
}

String _weekdayName(int weekday) => const [
  'MONDAY',
  'TUESDAY',
  'WEDNESDAY',
  'THURSDAY',
  'FRIDAY',
  'SATURDAY',
  'SUNDAY',
][weekday - 1];
