import 'package:flutter/material.dart';
import 'package:gym_mobile/layouts/workout_exercise_selection.dart';
import 'package:gym_mobile/model/workout.dart';
import 'package:gym_mobile/services/workout_service.dart';

class WorkoutDayScreen extends StatefulWidget {
  final WorkoutProgram program;
  final WorkoutDay day;
  const WorkoutDayScreen({super.key, required this.program, required this.day});

  @override
  State<WorkoutDayScreen> createState() => _WorkoutDayScreenState();
}

class _WorkoutDayScreenState extends State<WorkoutDayScreen> {
  late WorkoutDay _day;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _day = widget.day;
  }

  Future<void> _refresh() async {
    final program = await WorkoutService.instance.getProgram(widget.program.id!);
    final fresh = program.days.firstWhere((d) => d.dayOfWeek == _day.dayOfWeek);
    setState(() => _day = fresh);
  }

  Future<void> _toggleRest(bool value) async {
    setState(() => _saving = true);
    try {
      await WorkoutService.instance.setRestDay(widget.program.id!, _day.dayOfWeek, value);
      await _refresh();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deleteExercise(PlannedExercise exercise) async {
    try {
      await WorkoutService.instance.deleteExercise(widget.program.id!, _day.dayOfWeek, exercise.id!);
      await _refresh();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _day.dayOfWeek.substring(0, 1) + _day.dayOfWeek.substring(1).toLowerCase();
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.grey[700],
        title: Text(title, style: const TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      floatingActionButton: !_day.restDay
          ? FloatingActionButton(
              backgroundColor: Colors.red,
              onPressed: () async {
                final changed = await Navigator.push<bool>(context, MaterialPageRoute(
                  builder: (_) => WorkoutExerciseSelection(program: widget.program, day: _day),
                ));
                if (changed == true) await _refresh();
              },
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      body: Column(children: [
        SwitchListTile(
          activeThumbColor: Colors.red,
          title: const Text('Rest day', style: TextStyle(color: Colors.white)),
          subtitle: Text(_day.restDay ? 'No training planned' : 'Training day', style: const TextStyle(color: Colors.grey)),
          value: _day.restDay,
          onChanged: _saving ? null : _toggleRest,
        ),
        Expanded(
          child: _day.restDay
              ? const Center(child: Text('Rest and recover', style: TextStyle(color: Colors.grey, fontSize: 18)))
              : _day.exercises.isEmpty
                  ? const Center(child: Text('No exercises planned', style: TextStyle(color: Colors.grey)))
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: _day.exercises.length,
                      itemBuilder: (_, index) {
                        final exercise = _day.exercises[index];
                        return Card(
                          color: Colors.grey[900],
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Colors.red)),
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Row(children: [
                              SizedBox(width: 90, height: 90, child: exercise.exerciseGifUrl != null && exercise.exerciseGifUrl!.isNotEmpty
                                  ? Image.network(exercise.exerciseGifUrl!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.fitness_center, color: Colors.grey))
                                  : const Icon(Icons.fitness_center, color: Colors.grey)),
                              const SizedBox(width: 12),
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(exercise.exerciseName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 6),
                                Wrap(spacing: 6, runSpacing: 6, children: exercise.sets.map((set) => Chip(
                                  backgroundColor: Colors.grey[800],
                                  label: Text('Set ${set.setNumber}: ${set.reps} reps', style: const TextStyle(color: Colors.white, fontSize: 12)),
                                )).toList()),
                                if (exercise.notes != null && exercise.notes!.isNotEmpty)
                                  Text(exercise.notes!, style: const TextStyle(color: Colors.grey)),
                              ])),
                              IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: () => _deleteExercise(exercise)),
                            ]),
                          ),
                        );
                      },
                    ),
        ),
      ]),
    );
  }
}
