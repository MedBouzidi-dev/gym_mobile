import 'package:flutter/material.dart';
import 'package:gym_mobile/model/exercice.dart';
import 'package:gym_mobile/services/workout_service.dart';
import 'package:gym_mobile/widget/navBar.dart';

class Exercices_layout extends StatefulWidget {
  const Exercices_layout({super.key});

  @override
  State<Exercices_layout> createState() => _ExercicesLayoutState();
}

class _ExercicesLayoutState extends State<Exercices_layout> {
  final TextEditingController _search = TextEditingController();
  List<Exercice> _exercises = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load([String query = '']) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final exercises = await WorkoutService.instance.searchExercises(query);
      if (!mounted) return;
      setState(() => _exercises = exercises);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.grey[700],
        title: const Text('Exercices', style: TextStyle(color: Colors.white)),
        automaticallyImplyLeading: false,
      ),
      bottomNavigationBar: navbar(currentIndex: 1, onTap: (_) {}),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
          child: TextField(
            controller: _search,
            style: const TextStyle(color: Colors.white),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search exercises',
              hintStyle: const TextStyle(color: Colors.grey),
              prefixIcon: const Icon(Icons.search, color: Colors.red),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear, color: Colors.grey),
                onPressed: () {
                  _search.clear();
                  _load();
                },
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
            ),
            onSubmitted: _load,
          ),
        ),
        Expanded(child: _loading
            ? const Center(child: CircularProgressIndicator(color: Colors.red))
            : _error != null
                ? Center(child: Padding(padding: const EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(_error!, style: const TextStyle(color: Colors.white), textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(onPressed: () => _load(_search.text), style: ElevatedButton.styleFrom(backgroundColor: Colors.red), child: const Text('Retry', style: TextStyle(color: Colors.white))),
                  ])))
                : RefreshIndicator(
                    onRefresh: () => _load(_search.text),
                    child: _exercises.isEmpty
                        ? ListView(children: const [
                            SizedBox(height: 180),
                            Center(child: Text('No exercises found', style: TextStyle(color: Colors.grey, fontSize: 18))),
                          ])
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            itemCount: _exercises.length,
                            itemBuilder: (_, index) {
                              final exercise = _exercises[index];
                              final equipment = exercise.equipments.isEmpty ? 'No equipment specified' : exercise.equipments.join(', ');
                              return Card(
                                color: Colors.grey[900],
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Colors.red)),
                                child: Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Row(children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: SizedBox(width: 100, height: 100, child: exercise.gifUrl.isNotEmpty
                                          ? Image.network(exercise.gifUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.fitness_center, color: Colors.grey, size: 42))
                                          : const Icon(Icons.fitness_center, color: Colors.grey, size: 42)),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                      Text(exercise.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                                      const SizedBox(height: 6),
                                      Text('Equipment: $equipment', style: const TextStyle(color: Colors.grey)),
                                      if (exercise.targetMuscles.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Text('Target: ${exercise.targetMuscles.join(', ')}', style: const TextStyle(color: Colors.red)),
                                      ],
                                    ])),
                                  ]),
                                ),
                              );
                            },
                          ),
                  )),
      ]),
    );
  }
}

