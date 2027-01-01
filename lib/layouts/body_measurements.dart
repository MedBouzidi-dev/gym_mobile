import 'package:flutter/material.dart';

import '../measurements/models/body_measurement.dart';
import '../measurements/services/body_measurement_service.dart';
import '../measurements/widgets/body_measurement_form.dart';
import '../measurements/widgets/measurement_chart.dart';

class BodyMeasurementsScreen extends StatefulWidget {
  const BodyMeasurementsScreen({super.key});

  @override
  State<BodyMeasurementsScreen> createState() => _BodyMeasurementsScreenState();
}

class _BodyMeasurementsScreenState extends State<BodyMeasurementsScreen> {
  final _service = BodyMeasurementService();
  List<BodyMeasurement> _history = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final history = await _service.getHistory();
      if (!mounted) return;
      setState(() {
        _history = history;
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

  Future<void> _addOrEdit({BodyMeasurement? measurement}) async {
    final value = await showBodyMeasurementForm(
      context,
      measurement: measurement,
    );
    if (value == null) return;
    try {
      await _service.save(value);
      await _load();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  Future<void> _delete(BodyMeasurement measurement) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('Delete measurement?'),
        content: Text(
          'Delete the record from ${_dateLabel(measurement.measurementDate)}?',
        ),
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
    if (confirmed != true || measurement.id == null) return;
    try {
      await _service.delete(measurement.id!);
      await _load();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(
      title: const Text(
        'Body measurements',
        style: TextStyle(color: Colors.white),
      ),
      backgroundColor: Colors.grey[800],
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _addOrEdit(),
      backgroundColor: Colors.red,
      foregroundColor: Colors.white,
      icon: const Icon(Icons.add),
      label: const Text('Add measurement'),
    ),
    body: _loading
        ? const Center(child: CircularProgressIndicator(color: Colors.red))
        : _error != null
        ? Center(
            child: Text(
              _error!,
              style: const TextStyle(color: Colors.redAccent),
            ),
          )
        : RefreshIndicator(
            onRefresh: _load,
            color: Colors.red,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              children: [
                if (_history.isEmpty)
                  Card(
                    color: Colors.grey[900],
                    child: const Padding(
                      padding: EdgeInsets.all(18),
                      child: Text(
                        'No measurements yet. Add your first record to start tracking your progress.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  )
                else ...[
                  _latestCard(_history.first),
                  const SizedBox(height: 12),
                  if (_history.length >= 2)
                    MeasurementChart(
                      title: 'Weight evolution',
                      values: _history.reversed
                          .map((entry) => entry.weightKg)
                          .toList(),
                      unit: ' kg',
                      color: Colors.redAccent,
                    ),
                  ..._bodyFatCharts(_history),
                  const SizedBox(height: 8),
                  const Text(
                    'Measurement history',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ..._history.map((measurement) => _historyCard(measurement)),
                ],
              ],
            ),
          ),
  );

  Widget _latestCard(BodyMeasurement latest) => Card(
    color: Colors.grey[900],
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: Colors.red),
    ),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'LATEST MEASUREMENT',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${latest.weightKg.toStringAsFixed(1)} kg',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            _dateLabel(latest.measurementDate),
            style: const TextStyle(color: Colors.white60),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              Text(
                'Height ${latest.heightCm.toStringAsFixed(1)} cm',
                style: const TextStyle(color: Colors.white70),
              ),
              if (latest.bodyFatPercentage != null)
                Text(
                  'Body fat ${latest.bodyFatPercentage!.toStringAsFixed(1)}%',
                  style: const TextStyle(color: Colors.white70),
                ),
              if (latest.muscleMassPercentage != null)
                Text(
                  'Muscle ${latest.muscleMassPercentage!.toStringAsFixed(1)}%',
                  style: const TextStyle(color: Colors.white70),
                ),
            ],
          ),
        ],
      ),
    ),
  );

  List<Widget> _bodyFatCharts(List<BodyMeasurement> history) {
    final entries = history
        .where((entry) => entry.bodyFatPercentage != null)
        .toList()
        .reversed
        .toList();
    if (entries.length < 2) return const [];
    return [
      MeasurementChart(
        title: 'Body fat evolution',
        values: entries.map((entry) => entry.bodyFatPercentage!).toList(),
        unit: '%',
        color: Colors.lightBlueAccent,
      ),
    ];
  }

  Widget _historyCard(BodyMeasurement measurement) => Card(
    color: Colors.grey[900],
    child: ListTile(
      title: Text(
        '${measurement.weightKg.toStringAsFixed(1)} kg  ·  ${_dateLabel(measurement.measurementDate)}',
        style: const TextStyle(color: Colors.white),
      ),
      subtitle: Text(
        [
          '${measurement.heightCm.toStringAsFixed(1)} cm',
          if (measurement.bodyFatPercentage != null)
            '${measurement.bodyFatPercentage!.toStringAsFixed(1)}% body fat',
          if (measurement.muscleMassPercentage != null)
            '${measurement.muscleMassPercentage!.toStringAsFixed(1)}% muscle',
        ].join('  ·  '),
        style: const TextStyle(color: Colors.white60),
      ),
      trailing: PopupMenuButton<String>(
        onSelected: (choice) {
          if (choice == 'edit') _addOrEdit(measurement: measurement);
          if (choice == 'delete') _delete(measurement);
        },
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'edit', child: Text('Edit')),
          PopupMenuItem(value: 'delete', child: Text('Delete')),
        ],
      ),
    ),
  );
}

String _dateLabel(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
