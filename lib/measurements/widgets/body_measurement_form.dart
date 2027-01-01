import 'package:flutter/material.dart';

import '../models/body_measurement.dart';

Future<BodyMeasurement?> showBodyMeasurementForm(
  BuildContext context, {
  BodyMeasurement? measurement,
}) => showDialog<BodyMeasurement>(
  context: context,
  builder: (_) => _BodyMeasurementDialog(measurement: measurement),
);

class _BodyMeasurementDialog extends StatefulWidget {
  const _BodyMeasurementDialog({this.measurement});
  final BodyMeasurement? measurement;

  @override
  State<_BodyMeasurementDialog> createState() => _BodyMeasurementDialogState();
}

class _BodyMeasurementDialogState extends State<_BodyMeasurementDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _weight;
  late final TextEditingController _height;
  late final TextEditingController _bodyFat;
  late final TextEditingController _muscleMass;
  late final TextEditingController _notes;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    final measurement = widget.measurement;
    _weight = TextEditingController(
      text: measurement?.weightKg.toString() ?? '',
    );
    _height = TextEditingController(
      text: measurement?.heightCm.toString() ?? '',
    );
    _bodyFat = TextEditingController(
      text: measurement?.bodyFatPercentage?.toString() ?? '',
    );
    _muscleMass = TextEditingController(
      text: measurement?.muscleMassPercentage?.toString() ?? '',
    );
    _notes = TextEditingController(text: measurement?.notes ?? '');
    _date = measurement?.measurementDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _weight.dispose();
    _height.dispose();
    _bodyFat.dispose();
    _muscleMass.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: Colors.grey[900],
    title: Text(
      widget.measurement == null ? 'Add measurement' : 'Edit measurement',
      style: const TextStyle(color: Colors.white),
    ),
    content: SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _chooseDate,
                icon: const Icon(Icons.calendar_month),
                label: Text(_dateLabel(_date)),
              ),
            ),
            _numberField(_weight, 'Weight (kg)', required: true, min: 0.1),
            _numberField(_height, 'Height (cm)', required: true, min: 0.1),
            _numberField(_bodyFat, 'Body fat (%)', min: 0, max: 100),
            _numberField(_muscleMass, 'Muscle mass (%)', min: 0, max: 100),
            TextFormField(
              controller: _notes,
              style: const TextStyle(color: Colors.white),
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
      ElevatedButton(onPressed: _save, child: const Text('Save')),
    ],
  );

  Widget _numberField(
    TextEditingController controller,
    String label, {
    bool required = false,
    double? min,
    double? max,
  }) => TextFormField(
    controller: controller,
    style: const TextStyle(color: Colors.white),
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(labelText: label),
    validator: (value) {
      final text = value?.trim() ?? '';
      if (text.isEmpty && !required) return null;
      final number = double.tryParse(text.replaceAll(',', '.'));
      if (number == null ||
          (min != null && number < min) ||
          (max != null && number > max)) {
        return max == null
            ? 'Enter a valid value'
            : 'Enter a value between ${min ?? 0} and $max';
      }
      return null;
    },
  );

  Future<void> _chooseDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(now) ? now : _date,
      firstDate: DateTime(1950),
      lastDate: now,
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
    double? value(TextEditingController controller) =>
        controller.text.trim().isEmpty
        ? null
        : double.parse(controller.text.replaceAll(',', '.'));
    final old = widget.measurement;
    Navigator.pop(
      context,
      BodyMeasurement(
        id: old?.id,
        measurementDate: _date,
        weightKg: value(_weight)!,
        heightCm: value(_height)!,
        bodyFatPercentage: value(_bodyFat),
        muscleMassPercentage: value(_muscleMass),
        notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        createdAt: old?.createdAt,
      ),
    );
  }
}

String _dateLabel(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
