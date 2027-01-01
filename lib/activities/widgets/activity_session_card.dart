import 'package:flutter/material.dart';

import '../models/training_session.dart';

class ActivitySessionCard extends StatelessWidget {
  const ActivitySessionCard({
    super.key,
    required this.session,
    this.onEdit,
    this.onComplete,
    this.onDelete,
    this.onStatusChanged,
  });

  final TrainingSession session;
  final VoidCallback? onEdit;
  final VoidCallback? onComplete;
  final VoidCallback? onDelete;
  final ValueChanged<SessionStatus>? onStatusChanged;

  @override
  Widget build(BuildContext context) {
    final isRunning = session.sessionType == SessionType.running;
    final color = _statusColor(session.status, isRunning);
    final subtitle = isRunning
        ? [
            _runTypeLabel(session.runType),
            if (session.plannedDistanceKm != null)
              '${session.plannedDistanceKm!.toStringAsFixed(1)} km planned',
            if (session.status == SessionStatus.completed &&
                session.actualDistanceKm != null)
              '${session.actualDistanceKm!.toStringAsFixed(1)} km · ${formatAveragePace(session.averagePaceSecondsPerKm)}',
          ].join('  •  ')
        : session.status == SessionStatus.planned
        ? 'Strength training'
        : 'Strength training · ${_statusLabel(session.status)}';

    return Card(
      color: Colors.grey[900],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: color.withValues(alpha: 0.75)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Column(
          children: [
            ListTile(
              leading: CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.16),
                child: Icon(
                  isRunning ? Icons.directions_run : Icons.fitness_center,
                  color: color,
                ),
              ),
              title: Text(
                session.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(
                  subtitle,
                  style: const TextStyle(color: Colors.white60),
                ),
              ),
              trailing: _StatusPill(status: session.status, color: color),
            ),
            if (onEdit != null ||
                onComplete != null ||
                onDelete != null ||
                onStatusChanged != null)
              Padding(
                padding: const EdgeInsets.only(left: 14, right: 12, bottom: 3),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (onStatusChanged != null)
                      PopupMenuButton<SessionStatus>(
                        tooltip: 'Change status',
                        onSelected: onStatusChanged,
                        itemBuilder: (_) => SessionStatus.values
                            .map(
                              (status) => PopupMenuItem(
                                value: status,
                                child: Text(_statusLabel(status)),
                              ),
                            )
                            .toList(),
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: Icon(Icons.more_horiz, color: Colors.white70),
                        ),
                      ),
                    if (onEdit != null)
                      TextButton.icon(
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Edit'),
                      ),
                    if (onComplete != null &&
                        session.status != SessionStatus.completed)
                      TextButton.icon(
                        onPressed: onComplete,
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('Complete'),
                      ),
                    if (onDelete != null)
                      IconButton(
                        onPressed: onDelete,
                        tooltip: 'Delete',
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status, required this.color});
  final SessionStatus status;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      _statusLabel(status),
      style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
    ),
  );
}

Color _statusColor(SessionStatus status, bool running) => switch (status) {
  SessionStatus.completed => Colors.greenAccent,
  SessionStatus.skipped => Colors.grey,
  SessionStatus.planned => running ? Colors.lightBlueAccent : Colors.redAccent,
};

String _statusLabel(SessionStatus status) => switch (status) {
  SessionStatus.planned => 'Planned',
  SessionStatus.completed => 'Completed',
  SessionStatus.skipped => 'Skipped',
};

String _runTypeLabel(RunType? type) => switch (type) {
  RunType.easyRun => 'Easy Run',
  RunType.longRun => 'Long Run',
  RunType.tempoRun => 'Tempo Run',
  RunType.intervalTraining => 'Interval Training',
  RunType.recoveryRun => 'Recovery Run',
  RunType.other => 'Other',
  null => 'Running',
};
