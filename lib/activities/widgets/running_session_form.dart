import 'package:flutter/material.dart';

import '../models/training_session.dart';

Future<TrainingSession?> showRunningSessionForm(
  BuildContext context, {
  required DateTime initialDate,
  TrainingSession? session,
}) => showDialog<TrainingSession>(
  context: context,
  builder: (_) =>
      _RunningSessionDialog(initialDate: initialDate, session: session),
);

class _RunningSessionDialog extends StatefulWidget {
  const _RunningSessionDialog({required this.initialDate, this.session});
  final DateTime initialDate;
  final TrainingSession? session;

  @override
  State<_RunningSessionDialog> createState() => _RunningSessionDialogState();
}

class _RunningSessionDialogState extends State<_RunningSessionDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _plannedDistance;
  late final TextEditingController _description;
  late DateTime _date;
  late RunType _runType;

  @override
  void initState() {
    super.initState();
    final session = widget.session;
    _title = TextEditingController(text: session?.title ?? '');
    _plannedDistance = TextEditingController(
      text: session?.plannedDistanceKm?.toString() ?? '',
    );
    _description = TextEditingController(text: session?.description ?? '');
    _date = session?.scheduledDate ?? widget.initialDate;
    _runType = session?.runType ?? RunType.easyRun;
  }

  @override
  void dispose() {
    _title.dispose();
    _plannedDistance.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: Colors.grey[900],
    title: Text(
      widget.session == null ? 'Plan a run' : 'Edit run',
      style: const TextStyle(color: Colors.white),
    ),
    content: SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _title,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'Title'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a title'
                  : null,
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<RunType>(
              value: _runType,
              dropdownColor: Colors.grey[850],
              decoration: const InputDecoration(labelText: 'Run type'),
              items: RunType.values
                  .map(
                    (type) => DropdownMenuItem(
                      value: type,
                      child: Text(_runTypeLabel(type)),
                    ),
                  )
                  .toList(),
              onChanged: (value) =>
                  setState(() => _runType = value ?? RunType.easyRun),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _chooseDate,
                icon: const Icon(Icons.calendar_month),
                label: Text('Scheduled: ${_dateLabel(_date)}'),
              ),
            ),
            TextFormField(
              controller: _plannedDistance,
              style: const TextStyle(color: Colors.white),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Planned distance (km)',
                suffixText: 'km',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) return null;
                final distance = double.tryParse(value.replaceAll(',', '.'));
                return distance == null || distance < 0
                    ? 'Enter a valid non-negative distance'
                    : null;
              },
            ),
            TextFormField(
              controller: _description,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      ElevatedButton(onPressed: _save, child: const Text('Save')),
    ],
  );

  Future<void> _chooseDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(primary: Colors.red),
        ),
        child: child!,
      ),
    );
    if (date != null) setState(() => _date = date);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final old = widget.session;
    Navigator.pop(
      context,
      TrainingSession(
        id: old?.id,
        sessionType: SessionType.running,
        scheduledDate: _date,
        status: old?.status ?? SessionStatus.planned,
        title: _title.text.trim(),
        runType: _runType,
        description: _description.text.trim().isEmpty
            ? null
            : _description.text.trim(),
        plannedDistanceKm: _plannedDistance.text.trim().isEmpty
            ? null
            : double.parse(_plannedDistance.text.replaceAll(',', '.')),
        actualDistanceKm: old?.actualDistanceKm,
        durationSeconds: old?.durationSeconds,
        notes: old?.notes,
        source: old?.source ?? ActivitySource.manual,
        externalId: old?.externalId,
        createdAt: old?.createdAt,
      ),
    );
  }
}

Future<({double distance, int durationSeconds, String? notes})?>
showRunningCompletionForm(
  BuildContext context, {
  required TrainingSession session,
}) => showDialog<({double distance, int durationSeconds, String? notes})>(
  context: context,
  builder: (_) => _RunningCompletionDialog(session: session),
);

class _RunningCompletionDialog extends StatefulWidget {
  const _RunningCompletionDialog({required this.session});
  final TrainingSession session;

  @override
  State<_RunningCompletionDialog> createState() =>
      _RunningCompletionDialogState();
}

class _RunningCompletionDialogState extends State<_RunningCompletionDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _distance;
  late final TextEditingController _hours;
  late final TextEditingController _minutes;
  late final TextEditingController _seconds;
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    final session = widget.session;
    _distance = TextEditingController(
      text: session.actualDistanceKm?.toString() ?? '',
    );
    final duration = session.durationSeconds ?? 0;
    _hours = TextEditingController(text: (duration ~/ 3600).toString());
    _minutes = TextEditingController(
      text: ((duration % 3600) ~/ 60).toString(),
    );
    _seconds = TextEditingController(text: (duration % 60).toString());
    _notes = TextEditingController(text: session.notes ?? '');
  }

  @override
  void dispose() {
    _distance.dispose();
    _hours.dispose();
    _minutes.dispose();
    _seconds.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: Colors.grey[900],
    title: const Text('Complete run', style: TextStyle(color: Colors.white)),
    content: SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Planned: ${widget.session.plannedDistanceKm?.toStringAsFixed(1) ?? '—'} km',
              style: const TextStyle(color: Colors.grey),
            ),
            TextFormField(
              controller: _distance,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Actual distance (km)',
              ),
              validator: (value) {
                final distance = double.tryParse(
                  (value ?? '').replaceAll(',', '.'),
                );
                return distance == null || distance <= 0
                    ? 'Enter a distance greater than zero'
                    : null;
              },
            ),
            const SizedBox(height: 10),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Duration', style: TextStyle(color: Colors.white70)),
            ),
            Row(
              children: [
                _durationField(_hours, 'Hours'),
                _durationField(_minutes, 'Minutes'),
                _durationField(_seconds, 'Seconds'),
              ],
            ),
            TextFormField(
              controller: _notes,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
              maxLines: 2,
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      ElevatedButton(onPressed: _save, child: const Text('Save result')),
    ],
  );

  Widget _durationField(TextEditingController controller, String label) =>
      Expanded(
        child: Padding(
          padding: const EdgeInsets.only(right: 6),
          child: TextFormField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: label),
            validator: (value) {
              final number = int.tryParse(value ?? '');
              final max = label == 'Hours' ? 99 : 59;
              return number == null || number < 0 || number > max
                  ? '0–$max'
                  : null;
            },
          ),
        ),
      );

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final duration =
        (int.parse(_hours.text) * 3600) +
        (int.parse(_minutes.text) * 60) +
        int.parse(_seconds.text);
    if (duration <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Duration must be greater than zero')),
      );
      return;
    }
    Navigator.pop(context, (
      distance: double.parse(_distance.text.replaceAll(',', '.')),
      durationSeconds: duration,
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
    ));
  }
}

String _runTypeLabel(RunType value) => switch (value) {
  RunType.easyRun => 'Easy Run',
  RunType.longRun => 'Long Run',
  RunType.tempoRun => 'Tempo Run',
  RunType.intervalTraining => 'Interval Training',
  RunType.recoveryRun => 'Recovery Run',
  RunType.other => 'Other',
};

String _dateLabel(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
