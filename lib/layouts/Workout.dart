import 'package:flutter/material.dart';
import 'package:gym_mobile/layouts/workout_day.dart';
import 'package:gym_mobile/model/workout.dart';
import 'package:gym_mobile/services/workout_service.dart';
import 'package:gym_mobile/widget/navBar.dart';

class Workout extends StatefulWidget {
  const Workout({super.key});

  @override
  State<Workout> createState() => _WorkoutState();
}

class _WorkoutState extends State<Workout> {
  List<WorkoutProgram> _programs = [];
  WorkoutProgram? _selected;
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
      final programs = await WorkoutService.instance.getAllPrograms();
      if (!mounted) return;
      setState(() {
        _programs = programs;
        if (_selected != null) {
          final selectedId = _selected!.id;
          _selected = programs.where((p) => p.id == selectedId).isEmpty
              ? null
              : programs.firstWhere((p) => p.id == selectedId);
        }
      });
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openProgram(WorkoutProgram program) async {
    try {
      final full = await WorkoutService.instance.getProgram(program.id!);
      if (mounted) setState(() => _selected = full);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  Future<void> _createOrEditProgram({WorkoutProgram? program}) async {
    final name = TextEditingController(text: program?.name ?? '');
    final description = TextEditingController(text: program?.description ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: Text(program == null ? 'Add Workout Program' : 'Edit Workout Program',
            style: const TextStyle(color: Colors.white)),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              controller: name,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Program name',
                labelStyle: const TextStyle(color: Colors.grey),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: description,
              maxLines: 3,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Description',
                labelStyle: const TextStyle(color: Colors.grey),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (saved != true || name.text.trim().isEmpty) return;

    try {
      if (program == null) {
        await WorkoutService.instance.createProgram(name.text.trim(), description.text.trim());
      } else {
        await WorkoutService.instance.updateProgram(program.id!, name.text.trim(), description.text.trim());
      }
      await _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _activate(WorkoutProgram program) async {
    try {
      await WorkoutService.instance.activateProgram(program.id!);
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Program activated')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _deactivate(WorkoutProgram program) async {
    try {
      await WorkoutService.instance.deactivateProgram(program.id!);
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Program deactivated')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _delete(WorkoutProgram program) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text('Delete Program', style: TextStyle(color: Colors.white)),
        content: Text('Delete "${program.name}" permanently?', style: const TextStyle(color: Colors.grey)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), style: ElevatedButton.styleFrom(backgroundColor: Colors.red), child: const Text('Delete', style: TextStyle(color: Colors.white))),
        ],
      ),
    );

    if (confirmed != true) return;
    try {
      await WorkoutService.instance.deleteProgram(program.id!);
      if (_selected?.id == program.id) setState(() => _selected = null);
      await _load();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Program deleted')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  String _dayLabel(String day) {
    switch (day) {
      case 'MONDAY': return 'Monday';
      case 'TUESDAY': return 'Tuesday';
      case 'WEDNESDAY': return 'Wednesday';
      case 'THURSDAY': return 'Thursday';
      case 'FRIDAY': return 'Friday';
      case 'SATURDAY': return 'Saturday';
      default: return 'Sunday';
    }
  }

  Widget _programList() {
    return RefreshIndicator(
      onRefresh: _load,
      child: _programs.isEmpty
          ? ListView(children: [
              const SizedBox(height: 180),
              const Center(child: Text('No workout programs yet', style: TextStyle(color: Colors.white, fontSize: 18))),
              const SizedBox(height: 16),
              Center(child: ElevatedButton(
                onPressed: () => _createOrEditProgram(),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Add Program', style: TextStyle(color: Colors.white)),
              )),
            ])
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _programs.length,
              itemBuilder: (_, index) {
                final program = _programs[index];
                final trainingDays = program.days.where((day) => !day.restDay).length;
                return Card(
                  color: Colors.grey[900],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: program.active ? Colors.red : Colors.grey),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    title: Row(children: [
                      Expanded(child: Text(program.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17))),
                      if (program.active)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(12)),
                          child: const Text('ACTIVE', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                    ]),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        '${program.description.isEmpty ? 'No description' : program.description}\n$trainingDays training days',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ),
                    trailing: PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert, color: Colors.white),
                      color: Colors.grey[900],
                      onSelected: (value) {
                        if (value == 'activate') _activate(program);
                        if (value == 'deactivate') _deactivate(program);
                        if (value == 'edit') _createOrEditProgram(program: program);
                        if (value == 'delete') _delete(program);
                      },
                      itemBuilder: (_) => [
                        if (!program.active)
                          const PopupMenuItem(value: 'activate', child: Text('Activate', style: TextStyle(color: Colors.white))),
                        if (program.active)
                          const PopupMenuItem(value: 'deactivate', child: Text('Deactivate', style: TextStyle(color: Colors.white))),
                        const PopupMenuItem(value: 'edit', child: Text('Edit', style: TextStyle(color: Colors.white))),
                        const PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: Colors.white))),
                      ],
                    ),
                    onTap: () => _openProgram(program),
                  ),
                );
              },
            ),
    );
  }

  Widget _programDetail() {
    final program = _selected!;
    final days = program.days;
    return RefreshIndicator(
      onRefresh: () async {
        await _openProgram(program);
      },
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            color: Colors.grey[900],
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: program.active ? Colors.red : Colors.grey)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(program.name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(program.description.isEmpty ? 'No description' : program.description, style: const TextStyle(color: Colors.grey)),
                ])),
                ElevatedButton(
                  onPressed: () => program.active ? _deactivate(program) : _activate(program),
                  style: ElevatedButton.styleFrom(backgroundColor: program.active ? Colors.grey[700] : Colors.red),
                  child: Text(program.active ? 'Active' : 'Activate', style: const TextStyle(color: Colors.white)),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 8),
          ...days.map((day) => Card(
            color: Colors.grey[900],
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: day.restDay ? Colors.grey : Colors.red)),
            child: ListTile(
              leading: CircleAvatar(backgroundColor: day.restDay ? Colors.grey[700] : Colors.red, child: Text('${day.exercises.length}', style: const TextStyle(color: Colors.white))),
              title: Text(_dayLabel(day.dayOfWeek), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              subtitle: Text(day.restDay ? 'Rest day' : '${day.exercises.length} exercise${day.exercises.length == 1 ? '' : 's'}', style: TextStyle(color: day.restDay ? Colors.grey : Colors.red)),
              trailing: const Icon(Icons.chevron_right, color: Colors.white),
              onTap: () async {
                await Navigator.push(context, MaterialPageRoute(builder: (_) => WorkoutDayScreen(program: program, day: day)));
                await _openProgram(program);
                await _load();
              },
            ),
          )),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.grey[700],
        leading: _selected != null
            ? IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => setState(() => _selected = null))
            : null,
        title: Text(_selected == null ? 'Workout Programs' : _selected!.name, style: const TextStyle(color: Colors.white)),
        automaticallyImplyLeading: false,
        actions: _selected == null
            ? [IconButton(icon: const Icon(Icons.add, color: Colors.white), onPressed: () => _createOrEditProgram())]
            : [
                IconButton(icon: const Icon(Icons.edit, color: Colors.white), onPressed: () => _createOrEditProgram(program: _selected)),
                IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: () => _delete(_selected!)),
              ],
      ),
      bottomNavigationBar: navbar(currentIndex: 0, onTap: (_) {}),
      floatingActionButton: _selected == null
          ? FloatingActionButton(backgroundColor: Colors.red, onPressed: () => _createOrEditProgram(), child: const Icon(Icons.add, color: Colors.white))
          : null,
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Colors.red))
          : _error != null
              ? Center(child: Padding(padding: const EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, children: [Text(_error!, style: const TextStyle(color: Colors.white), textAlign: TextAlign.center), const SizedBox(height: 12), ElevatedButton(onPressed: _load, style: ElevatedButton.styleFrom(backgroundColor: Colors.black), child: const Text('Retry', style: TextStyle(color: Colors.white)))])))
              : _selected != null
                  ? _programDetail()
                  : _programList(),
    );
  }
}