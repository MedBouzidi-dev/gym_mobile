import 'package:flutter/material.dart';

import '../models/body_measurement.dart';
import '../services/body_measurement_service.dart';

class ProfileMeasurementsCard extends StatefulWidget {
  const ProfileMeasurementsCard({super.key});

  @override
  State<ProfileMeasurementsCard> createState() =>
      _ProfileMeasurementsCardState();
}

class _ProfileMeasurementsCardState extends State<ProfileMeasurementsCard> {
  final _service = BodyMeasurementService();
  BodyMeasurement? _latest;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final latest = await _service.getLatest();
      if (!mounted) return;
      setState(() {
        _latest = latest;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Card(
    color: Colors.grey[850],
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: Colors.red),
    ),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'BODY MEASUREMENTS',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 13,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          if (_loading)
            const LinearProgressIndicator(color: Colors.red)
          else if (_latest == null)
            const Text(
              'Track dated measurements and your progress over time.',
              style: TextStyle(color: Colors.white70),
            )
          else
            Wrap(
              spacing: 14,
              runSpacing: 5,
              children: [
                Text(
                  '${_latest!.weightKg.toStringAsFixed(1)} kg',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${_latest!.heightCm.toStringAsFixed(1)} cm',
                  style: const TextStyle(color: Colors.white70),
                ),
                if (_latest!.bodyFatPercentage != null)
                  Text(
                    '${_latest!.bodyFatPercentage!.toStringAsFixed(1)}% body fat',
                    style: const TextStyle(color: Colors.white70),
                  ),
              ],
            ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () async {
                await Navigator.pushNamed(context, '/body-measurements');
                _load();
              },
              icon: const Icon(Icons.show_chart),
              label: const Text('History & trends'),
            ),
          ),
        ],
      ),
    ),
  );
}
