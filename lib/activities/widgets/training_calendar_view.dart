import 'package:flutter/material.dart';

import '../../model/workout.dart';
import '../../services/workout_service.dart';
import '../models/training_session.dart';
import '../services/manual_activity_service.dart';
import 'activity_session_card.dart';
import 'calendar_sessions.dart';
import 'running_session_form.dart';
import 'weekly_calendar.dart';

class TrainingCalendarView extends StatefulWidget {
  const TrainingCalendarView({super.key, this.showFullCalendarLink = true});

  final bool showFullCalendarLink;

  @override
  State<TrainingCalendarView> createState() => _TrainingCalendarViewState();
}

class _TrainingCalendarViewState extends State<TrainingCalendarView> {
  final _activities = ManualActivityService();
  DateTime _selectedDate = DateTime.now();
  late DateTime _weekStart = mondayOfWeek(_selectedDate);
  WorkoutProgram? _activeProgram;
  Map<String, List<TrainingSession>> _sessionsByDate = {};
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadWeek();
  }

  Future<void> _loadWeek() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final active = await WorkoutService.instance.getActiveProgram();
      final stored = await _activities.getBetween(
        _weekStart,
        _weekStart.add(const Duration(days: 6)),
      );
      final map = buildCalendarSessions(
        weekStart: _weekStart,
        activeProgram: active,
        persistedSessions: stored,
      );
      if (!mounted) return;
      setState(() {
        _activeProgram = active;
        _sessionsByDate = map;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = '$error';
        _loading = false;
      });
    }
  }

  Future<void> _moveWeek(int amount) async {
    setState(() {
      _weekStart = _weekStart.add(Duration(days: 7 * amount));
      _selectedDate = _weekStart;
    });
    await _loadWeek();
  }

  Future<void> _selectDate(DateTime date) async {
    if (mondayOfWeek(date) != _weekStart) {
      setState(() => _weekStart = mondayOfWeek(date));
    }
    setState(() => _selectedDate = date);
    await _loadWeek();
  }

  Future<void> _addRun() async {
    final session = await showRunningSessionForm(
      context,
      initialDate: _selectedDate,
    );
    if (session == null) return;
    await _saveAndReload(() => _activities.saveActivity(session));
  }

  Future<void> _editRun(TrainingSession session) async {
    final edited = await showRunningSessionForm(
      context,
      initialDate: session.scheduledDate,
      session: session,
    );
    if (edited == null) return;
    await _saveAndReload(() => _activities.saveActivity(edited));
  }

  Future<void> _completeRun(TrainingSession session) async {
    final result = await showRunningCompletionForm(context, session: session);
    if (result == null) return;
    await _saveAndReload(
      () => _activities.completeRunning(
        session: session,
        actualDistanceKm: result.distance,
        durationSeconds: result.durationSeconds,
        notes: result.notes,
      ),
    );
  }

  Future<void> _changeStatus(
    TrainingSession session,
    SessionStatus status,
  ) async {
    if (session.sessionType == SessionType.strength && session.id == null) {
      final dayId = session.workoutDayId;
      if (dayId == null) return;
      await _saveAndReload(
        () => _activities.saveStrengthOccurrence(
          workoutDayId: dayId,
          date: session.scheduledDate,
          title: session.title,
          status: status,
        ),
      );
      return;
    }
    final updated = TrainingSession(
      id: session.id,
      sessionType: session.sessionType,
      scheduledDate: session.scheduledDate,
      status: status,
      title: session.title,
      workoutDayId: session.workoutDayId,
      runType: session.runType,
      description: session.description,
      plannedDistanceKm: session.plannedDistanceKm,
      actualDistanceKm: session.actualDistanceKm,
      durationSeconds: session.durationSeconds,
      notes: session.notes,
      source: session.source,
      externalId: session.externalId,
      createdAt: session.createdAt,
    );
    await _saveAndReload(() => _activities.saveActivity(updated));
  }

  Future<void> _delete(TrainingSession session) async {
    if (session.id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('Delete activity?'),
        content: Text('Delete “${session.title}”?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true)
      await _saveAndReload(() => _activities.delete(session.id!));
  }

  Future<void> _saveAndReload(Future<Object?> Function() operation) async {
    try {
      await operation();
      await _loadWeek();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedSessions =
        _sessionsByDate[calendarDateKey(_selectedDate)] ??
        const <TrainingSession>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: Colors.grey[900],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Colors.red),
          ),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: WeeklyCalendar(
              weekStart: _weekStart,
              selectedDate: _selectedDate,
              sessionsByDate: _sessionsByDate,
              onDateSelected: _selectDate,
              onPreviousWeek: () => _moveWeek(-1),
              onNextWeek: () => _moveWeek(1),
            ),
          ),
        ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Center(child: CircularProgressIndicator(color: Colors.red)),
          )
        else if (_error != null)
          Card(
            color: Colors.grey[900],
            child: ListTile(
              title: const Text(
                'Could not load calendar',
                style: TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                _error!,
                style: const TextStyle(color: Colors.redAccent),
              ),
              trailing: IconButton(
                onPressed: _loadWeek,
                icon: const Icon(Icons.refresh),
              ),
            ),
          )
        else ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${_weekdayName(_selectedDate.weekday)}, ${_dateLabel(_selectedDate)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (widget.showFullCalendarLink)
                TextButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/calendar'),
                  icon: const Icon(Icons.calendar_month),
                  label: const Text('Calendar'),
                ),
            ],
          ),
          if (selectedSessions.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text(
                _activeProgram == null
                    ? 'No activity planned for this day.'
                    : 'Rest day · no activity planned.',
                style: const TextStyle(color: Colors.grey),
              ),
            )
          else
            ...selectedSessions.map(
              (session) => ActivitySessionCard(
                session: session,
                onEdit: session.sessionType == SessionType.running
                    ? () => _editRun(session)
                    : null,
                onComplete: session.sessionType == SessionType.running
                    ? () => _completeRun(session)
                    : null,
                onDelete: session.id == null ? null : () => _delete(session),
                onStatusChanged:
                    session.sessionType == SessionType.strength ||
                        session.status != SessionStatus.completed
                    ? (status) => _changeStatus(session, status)
                    : null,
              ),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _addRun,
            icon: const Icon(Icons.add),
            label: const Text('Add running session'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.red),
            ),
          ),
        ],
      ],
    );
  }
}

String _weekdayName(int weekday) => const [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
][weekday - 1];

String _dateLabel(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
