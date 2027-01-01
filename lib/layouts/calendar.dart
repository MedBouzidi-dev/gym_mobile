import 'package:flutter/material.dart';

import '../activities/widgets/training_calendar_view.dart';
import '../widget/navBar.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(
      title: const Text(
        'Training calendar',
        style: TextStyle(color: Colors.white),
      ),
      backgroundColor: Colors.grey[800],
    ),
    bottomNavigationBar: navbar(currentIndex: 2, onTap: (_) {}),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: const [TrainingCalendarView(showFullCalendarLink: false)],
      ),
    ),
  );
}
