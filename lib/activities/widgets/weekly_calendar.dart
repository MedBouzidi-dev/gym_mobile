import 'package:flutter/material.dart';

import '../models/training_session.dart';

String calendarDateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

DateTime mondayOfWeek(DateTime date) {
  final day = DateTime(date.year, date.month, date.day);
  return day.subtract(Duration(days: day.weekday - DateTime.monday));
}

class WeeklyCalendar extends StatelessWidget {
  const WeeklyCalendar({
    super.key,
    required this.weekStart,
    required this.selectedDate,
    required this.sessionsByDate,
    required this.onDateSelected,
    required this.onPreviousWeek,
    required this.onNextWeek,
  });

  final DateTime weekStart;
  final DateTime selectedDate;
  final Map<String, List<TrainingSession>> sessionsByDate;
  final ValueChanged<DateTime> onDateSelected;
  final VoidCallback onPreviousWeek;
  final VoidCallback onNextWeek;

  static const _weekdayLabels = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  Widget build(BuildContext context) {
    final weekEnd = weekStart.add(const Duration(days: 6));
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              onPressed: onPreviousWeek,
              icon: const Icon(Icons.chevron_left, color: Colors.white),
              tooltip: 'Previous week',
            ),
            Expanded(
              child: Text(
                '${_month(weekStart.month)} ${weekStart.day} – ${_month(weekEnd.month)} ${weekEnd.day}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            IconButton(
              onPressed: onNextWeek,
              icon: const Icon(Icons.chevron_right, color: Colors.white),
              tooltip: 'Next week',
            ),
          ],
        ),
        Row(
          children: List.generate(7, (index) {
            final date = weekStart.add(Duration(days: index));
            final sessions = sessionsByDate[calendarDateKey(date)] ?? const [];
            final isSelected =
                calendarDateKey(date) == calendarDateKey(selectedDate);
            final isToday =
                calendarDateKey(date) == calendarDateKey(DateTime.now());
            final hasCompleted = sessions.any(
              (session) => session.status == SessionStatus.completed,
            );
            final hasSkipped = sessions.any(
              (session) => session.status == SessionStatus.skipped,
            );
            final strength = sessions.any(
              (session) => session.sessionType == SessionType.strength,
            );
            final running = sessions.any(
              (session) => session.sessionType == SessionType.running,
            );
            final borderColor = isSelected
                ? Colors.red
                : isToday
                ? Colors.white
                : Colors.transparent;
            return Expanded(
              child: Semantics(
                button: true,
                label:
                    '${_weekdayLabels[index]} ${date.day}, ${sessions.length} activities',
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => onDateSelected(date),
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 2,
                      vertical: 6,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.red.withValues(alpha: 0.18)
                          : Colors.grey[900],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderColor, width: 1.5),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _weekdayLabels[index],
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${date.day}',
                          style: TextStyle(
                            color: isToday || isSelected
                                ? Colors.white
                                : Colors.white70,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 7),
                        SizedBox(
                          height: 6,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (strength)
                                _dot(
                                  hasSkipped
                                      ? Colors.grey
                                      : hasCompleted
                                      ? Colors.green
                                      : Colors.red,
                                ),
                              if (strength && running) const SizedBox(width: 3),
                              if (running)
                                _dot(
                                  hasSkipped
                                      ? Colors.grey
                                      : hasCompleted
                                      ? Colors.green
                                      : Colors.lightBlueAccent,
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 5),
        const Wrap(
          alignment: WrapAlignment.center,
          spacing: 14,
          children: [
            _Legend(color: Colors.red, text: 'Strength'),
            _Legend(color: Colors.lightBlueAccent, text: 'Running'),
            _Legend(color: Colors.green, text: 'Completed'),
            _Legend(color: Colors.grey, text: 'Skipped'),
          ],
        ),
      ],
    );
  }

  Widget _dot(Color color) => Container(
    width: 5,
    height: 5,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );

  String _month(int value) => const [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ][value - 1];
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.text});
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 4),
      Text(text, style: const TextStyle(color: Colors.grey, fontSize: 10)),
    ],
  );
}
