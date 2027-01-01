import 'package:flutter/material.dart';
import 'package:gym_mobile/activities/widgets/training_calendar_view.dart';
import 'package:gym_mobile/model/workout.dart';
import 'package:gym_mobile/services/workout_service.dart';
import 'package:gym_mobile/widget/Button_navig.dart';
import 'package:gym_mobile/widget/navBar.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  WorkoutProgram? _active;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final active = await WorkoutService.instance.getActiveProgram();
    if (!mounted) return;
    setState(() {
      _active = active;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final active = _active;
    final trainingDays = active?.days.where((day) => !day.restDay).length ?? 0;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.grey[700],
        title: const Text('Dashboard', style: TextStyle(color: Colors.white)),
        leading: Image.asset(
          'assets/images/logo.png',
          width: 50,
          height: 50,
          errorBuilder: (_, __, ___) =>
              const Icon(Icons.fitness_center, color: Colors.red),
        ),
        automaticallyImplyLeading: false,
      ),
      bottomNavigationBar: navbar(currentIndex: 2, onTap: (_) {}),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Colors.red))
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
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
                          Text(
                            active == null ? 'No active program' : active.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            active == null
                                ? 'Activate a program to get started.'
                                : active.description.isEmpty
                                ? '$trainingDays training days this week'
                                : active.description,
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const TrainingCalendarView(),
                  const SizedBox(height: 12),
                  Button_navig(
                    icon: Icons.fitness_center,
                    txt: 'Manage workouts',
                    fon: () => Navigator.pushNamed(context, '/workout'),
                  ),
                ],
              ),
            ),
    );
  }
}
