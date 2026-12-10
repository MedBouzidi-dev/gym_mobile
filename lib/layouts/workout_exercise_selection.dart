import 'package:flutter/material.dart';
import 'package:gym_mobile/model/exercice.dart';
import 'package:gym_mobile/model/workout.dart';
import 'package:gym_mobile/services/workout_service.dart';

class WorkoutExerciseSelection extends StatefulWidget {
  final WorkoutProgram program;
  final WorkoutDay day;
  const WorkoutExerciseSelection({super.key, required this.program, required this.day});

  @override
  State<WorkoutExerciseSelection> createState() => _WorkoutExerciseSelectionState();
}

class _WorkoutExerciseSelectionState extends State<WorkoutExerciseSelection> {
  final _search = TextEditingController();
  List<Exercice> _exercises = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _load('');
  }

  Future<void> _load(String query) async {
    setState(() => _loading = true);
    try {
      final exercises = await WorkoutService.instance.searchExercises(query);
      if (mounted) setState(() => _exercises = exercises);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.grey[700], title: const Text('Choose Exercise', style: TextStyle(color: Colors.white)), iconTheme: const IconThemeData(color: Colors.white)),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(12), child: TextField(
          controller: _search,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Search exercises', hintStyle: const TextStyle(color: Colors.grey),
            prefixIcon: const Icon(Icons.search, color: Colors.red),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
          ),
          onSubmitted: _load,
        )),
        Expanded(child: _loading
            ? const Center(child: CircularProgressIndicator(color: Colors.red))
            : _exercises.isEmpty
                ? const Center(child: Text('No exercises found', style: TextStyle(color: Colors.grey)))
                : ListView.builder(
                    itemCount: _exercises.length,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemBuilder: (_, index) {
                      final exercise = _exercises[index];
                      return Card(
                        color: Colors.grey[900],
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Colors.red)),
                        child: ListTile(
                          leading: SizedBox(width: 70, height: 70, child: exercise.gifUrl.isNotEmpty
                              ? Image.network(exercise.gifUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.fitness_center, color: Colors.grey))
                              : const Icon(Icons.fitness_center, color: Colors.grey)),
                          title: Text(exercise.name, style: const TextStyle(color: Colors.white)),
                          subtitle: Text(exercise.equipments.isEmpty ? 'Exercise' : exercise.equipments.join(', '), style: const TextStyle(color: Colors.grey)),
                          trailing: const Icon(Icons.chevron_right, color: Colors.red),
                          onTap: () async {
                            final saved = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => ExerciseConfiguration(
                              program: widget.program,
                              day: widget.day,
                              exercise: exercise,
                            )));
                            if (saved == true && context.mounted) Navigator.pop(context, true);
                          },
                        ),
                      );
                    },
                  )),
      ]),
    );
  }
}

class ExerciseConfiguration extends StatefulWidget {
  final WorkoutProgram program;
  final WorkoutDay day;
  final Exercice exercise;
  const ExerciseConfiguration({super.key, required this.program, required this.day, required this.exercise});

  @override
  State<ExerciseConfiguration> createState() => _ExerciseConfigurationState();
}

class _ExerciseConfigurationState extends State<ExerciseConfiguration> {
  int _setCount = 4;
  final Map<int, int> _reps = {1: 12, 2: 10, 3: 8, 4: 6};
  final _notes = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final reps = List.generate(_setCount, (index) => _reps[index + 1] ?? 0);
      await WorkoutService.instance.addExercise(widget.program.id!, widget.day.dayOfWeek, widget.exercise, reps, _notes.text.trim());
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.grey[700], title: Text(widget.exercise.name, style: const TextStyle(color: Colors.white)), iconTheme: const IconThemeData(color: Colors.white)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (widget.exercise.gifUrl.isNotEmpty)
          ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.network(widget.exercise.gifUrl, height: 180, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox(height: 180, child: Icon(Icons.fitness_center, color: Colors.grey, size: 60)))),
        const SizedBox(height: 16),
        Text('Number of sets', style: TextStyle(color: Colors.grey[300], fontWeight: FontWeight.bold)),
        Slider(value: _setCount.toDouble(), min: 1, max: 8, divisions: 7, activeColor: Colors.red, label: '$_setCount', onChanged: (value) {
          setState(() {
            _setCount = value.toInt();
            for (int i = 1; i <= _setCount; i++) {
              _reps.putIfAbsent(i, () => 12);
            }
          });
        }),
        ...List.generate(_setCount, (index) {
          final setNumber = index + 1;
          return Card(color: Colors.grey[900], shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Colors.red)), child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(children: [
            Expanded(child: Text('Set $setNumber', style: const TextStyle(color: Colors.white))),
            SizedBox(width: 110, child: TextField(
              keyboardType: TextInputType.number,
              controller: TextEditingController(text: '${_reps[setNumber] ?? 12}')..selection = TextSelection.collapsed(offset: '${_reps[setNumber] ?? 12}'.length),
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'Reps', labelStyle: TextStyle(color: Colors.grey)),
              onChanged: (value) => _reps[setNumber] = int.tryParse(value) ?? 0,
            )),
          ])));
        }),
        const SizedBox(height: 12),
        TextField(controller: _notes, maxLines: 3, style: const TextStyle(color: Colors.white), decoration: InputDecoration(labelText: 'Notes (optional)', labelStyle: const TextStyle(color: Colors.grey), border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)))),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: _saving ? null : _save, style: ElevatedButton.styleFrom(backgroundColor: Colors.black, minimumSize: const Size.fromHeight(50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))), child: _saving ? const CircularProgressIndicator(color: Colors.red) : const Text('Save Exercise', style: TextStyle(color: Colors.white))),
      ]),
    );
  }
}
