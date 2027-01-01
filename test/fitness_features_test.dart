import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:gym_mobile/activities/models/training_session.dart';
import 'package:gym_mobile/activities/services/manual_activity_service.dart';
import 'package:gym_mobile/activities/widgets/calendar_sessions.dart';
import 'package:gym_mobile/activities/widgets/weekly_calendar.dart';
import 'package:gym_mobile/core/database/app_database.dart';
import 'package:gym_mobile/features/auth/data/auth_repository.dart';
import 'package:gym_mobile/measurements/data/body_measurement_repository.dart';
import 'package:gym_mobile/measurements/models/body_measurement.dart';
import 'package:gym_mobile/programs/data/workout_repository.dart';

void main() {
  sqfliteFfiInit();
  late Database database;

  setUp(() async {
    database = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await database.execute('PRAGMA foreign_keys = ON');
    await AppDatabase.createSchema(database);
    await AppDatabase.useDatabase(database);
  });

  tearDown(() async {
    await AppDatabase.closeTestDatabase();
  });

  test(
    'v1 migration adds new tables and preserves existing workout data',
    () async {
      final legacy = await databaseFactoryFfi.openDatabase(':memory:');
      await legacy.execute('PRAGMA foreign_keys = ON');
      await AppDatabase.createSchema(legacy, version: 1);
      final now = DateTime.utc(2027).toIso8601String();
      final userId = await legacy.insert('users', {
        'first_name': 'Legacy',
        'last_name': 'Athlete',
        'email': 'legacy@example.com',
        'password_hash': 'hash',
        'password_salt': 'salt',
        'is_logged_in': 1,
        'created_at': now,
        'updated_at': now,
      });
      final programId = await legacy.insert('workout_programs', {
        'user_id': userId,
        'name': 'Legacy Plan',
        'description': 'Keep this',
        'active': 1,
        'created_at': now,
        'updated_at': now,
      });
      final dayId = await legacy.insert('workout_days', {
        'program_id': programId,
        'day_of_week': 'MONDAY',
        'rest_day': 0,
      });
      await legacy.insert('exercise_cache', {
        'exercise_id': 'old-exercise',
        'name': 'Old Exercise',
        'cached_at': now,
      });
      final plannedId = await legacy.insert('planned_exercises', {
        'day_id': dayId,
        'external_exercise_id': 'old-exercise',
        'exercise_name': 'Old Exercise',
        'order_index': 0,
      });
      await legacy.insert('exercise_sets', {
        'planned_exercise_id': plannedId,
        'set_number': 1,
        'reps': 8,
      });

      await AppDatabase.upgradeSchema(legacy, 1, AppDatabase.schemaVersion);

      expect((await legacy.query('users')).length, 1);
      expect(
        (await legacy.query('workout_programs')).single['name'],
        'Legacy Plan',
      );
      expect((await legacy.query('workout_days')).length, 1);
      expect((await legacy.query('planned_exercises')).length, 1);
      expect((await legacy.query('exercise_sets')).single['reps'], 8);
      expect(await legacy.query('training_sessions'), isEmpty);
      expect(await legacy.query('body_measurements'), isEmpty);
      await legacy.close();
    },
  );

  test(
    'running CRUD preserves planned distance and computes pace on completion',
    () async {
      await AuthRepository().register(
        firstName: 'Run',
        lastName: 'Tester',
        email: 'run@example.com',
        password: 'secret123',
      );
      final service = ManualActivityService();
      final planned = await service.createRunning(
        date: DateTime(2027, 1, 5),
        title: 'Tuesday easy run',
        runType: RunType.easyRun,
        status: SessionStatus.planned,
        plannedDistanceKm: 10,
      );

      final completed = await service.completeRunning(
        session: planned,
        actualDistanceKm: 9.5,
        durationSeconds: 55 * 60,
        notes: 'Felt good',
      );

      expect(completed.status, SessionStatus.completed);
      expect(completed.plannedDistanceKm, 10);
      expect(completed.actualDistanceKm, 9.5);
      expect(completed.averagePaceSecondsPerKm, 347);
      expect(formatAveragePace(completed.averagePaceSecondsPerKm), '5:47 /km');

      final edited = await service.saveActivity(
        TrainingSession(
          id: completed.id,
          sessionType: completed.sessionType,
          scheduledDate: completed.scheduledDate,
          status: completed.status,
          title: 'Edited easy run',
          runType: completed.runType,
          plannedDistanceKm: 11,
          actualDistanceKm: completed.actualDistanceKm,
          durationSeconds: completed.durationSeconds,
          notes: completed.notes,
          createdAt: completed.createdAt,
        ),
      );
      expect(edited.title, 'Edited easy run');
      expect(edited.plannedDistanceKm, 11);
      expect(edited.actualDistanceKm, 9.5);

      await service.delete(edited.id!);
      expect(
        await service.getBetween(DateTime(2027, 1, 5), DateTime(2027, 1, 5)),
        isEmpty,
      );
    },
  );

  test(
    'calendar combines running and recurring strength without duplicates',
    () async {
      await AuthRepository().register(
        firstName: 'Calendar',
        lastName: 'Tester',
        email: 'calendar@example.com',
        password: 'secret123',
      );
      final workouts = WorkoutRepository();
      final program = await workouts.create('Strength plan', 'Weekly strength');
      await workouts.activate(program.id!);
      final monday = DateTime(2027, 1, 4);
      final mondayDay = program.days.firstWhere(
        (day) => day.dayOfWeek == 'MONDAY',
      );

      final activities = ManualActivityService();
      await activities.saveStrengthOccurrence(
        workoutDayId: mondayDay.id!,
        date: monday,
        title: 'Strength plan · Strength',
        status: SessionStatus.completed,
      );
      await activities.createRunning(
        date: monday,
        title: 'Easy run',
        runType: RunType.easyRun,
        status: SessionStatus.planned,
        plannedDistanceKm: 7,
      );

      final persisted = await activities.getBetween(monday, monday);
      final calendar = buildCalendarSessions(
        weekStart: mondayOfWeek(monday),
        activeProgram: await workouts.getActive(),
        persistedSessions: persisted,
      );
      final dayEntries = calendar[calendarDateKey(monday)]!;

      expect(dayEntries.length, 2);
      expect(
        dayEntries
            .where((entry) => entry.sessionType == SessionType.strength)
            .length,
        1,
      );
      expect(
        dayEntries
            .where((entry) => entry.sessionType == SessionType.running)
            .length,
        1,
      );
      expect(
        dayEntries
            .singleWhere((entry) => entry.sessionType == SessionType.strength)
            .status,
        SessionStatus.completed,
      );
      expect(calendar.values.expand((entries) => entries).length, 8);
    },
  );

  test(
    'body measurement history supports nullable values, edit, and delete',
    () async {
      await AuthRepository().register(
        firstName: 'Measure',
        lastName: 'Tester',
        email: 'measure@example.com',
        password: 'secret123',
      );
      final repository = BodyMeasurementRepository();
      final older = await repository.save(
        BodyMeasurement(
          measurementDate: DateTime(2026, 12, 1),
          weightKg: 80,
          heightCm: 180,
        ),
      );
      final latest = await repository.save(
        BodyMeasurement(
          measurementDate: DateTime(2027, 1, 1),
          weightKg: 78.5,
          heightCm: 180,
          bodyFatPercentage: 18.2,
          muscleMassPercentage: 42,
          notes: 'Morning measurement',
        ),
      );

      expect(await repository.getLatest(), isNotNull);
      expect((await repository.getLatest())!.weightKg, 78.5);
      expect((await repository.getHistory()).length, 2);
      expect((await repository.getHistory()).last.bodyFatPercentage, isNull);

      final updated = await repository.save(
        BodyMeasurement(
          id: latest.id,
          measurementDate: latest.measurementDate,
          weightKg: 78,
          heightCm: 180,
          bodyFatPercentage: latest.bodyFatPercentage,
          muscleMassPercentage: latest.muscleMassPercentage,
          createdAt: latest.createdAt,
        ),
      );
      expect(updated.weightKg, 78);
      expect((await repository.getHistory()).length, 2);

      await repository.delete(older.id!);
      expect((await repository.getHistory()).length, 1);
    },
  );

  test(
    'activity and measurement rows persist after SQLite is reopened offline',
    () async {
      await AppDatabase.closeTestDatabase();
      final directory = await Directory.systemTemp.createTemp(
        'gymmate-offline-',
      );
      final path = '${directory.path}/gymmate.db';
      final fileDb = await databaseFactoryFfi.openDatabase(path);
      await fileDb.execute('PRAGMA foreign_keys = ON');
      await AppDatabase.createSchema(fileDb);
      await AppDatabase.useDatabase(fileDb);
      await AuthRepository().register(
        firstName: 'Offline',
        lastName: 'Athlete',
        email: 'offline-features@example.com',
        password: 'secret123',
      );
      final run = await ManualActivityService().createRunning(
        date: DateTime(2027, 2, 1),
        title: 'Offline run',
        runType: RunType.longRun,
        status: SessionStatus.planned,
        plannedDistanceKm: 15,
      );
      final measurement = await BodyMeasurementRepository().save(
        BodyMeasurement(
          measurementDate: DateTime(2027, 1, 1),
          weightKg: 75,
          heightCm: 175,
        ),
      );
      await fileDb.close();

      final reopened = await databaseFactoryFfi.openDatabase(path);
      await AppDatabase.useDatabase(reopened);
      expect(
        (await ManualActivityService().getBetween(
          DateTime(2027, 2, 1),
          DateTime(2027, 2, 1),
        )).single.title,
        'Offline run',
      );
      expect(
        (await BodyMeasurementRepository().getLatest())!.id,
        measurement.id,
      );
      expect(
        (await ManualActivityService().getBetween(
          DateTime(2027, 2, 1),
          DateTime(2027, 2, 1),
        )).single.id,
        run.id,
      );
      await AppDatabase.closeTestDatabase();
      await directory.delete(recursive: true);
    },
  );

  testWidgets('weekly calendar invokes previous and next week navigation', (
    tester,
  ) async {
    var previousWeeks = 0;
    var nextWeeks = 0;
    final monday = DateTime(2027, 1, 4);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WeeklyCalendar(
            weekStart: monday,
            selectedDate: monday,
            sessionsByDate: const {},
            onDateSelected: (_) {},
            onPreviousWeek: () => previousWeeks++,
            onNextWeek: () => nextWeeks++,
          ),
        ),
      ),
    );

    expect(find.text('Mon'), findsOneWidget);
    expect(find.text('Sun'), findsOneWidget);
    await tester.tap(find.byTooltip('Previous week'));
    await tester.tap(find.byTooltip('Next week'));
    expect(previousWeeks, 1);
    expect(nextWeeks, 1);
  });

  test('week normalization always starts on Monday', () {
    expect(mondayOfWeek(DateTime(2027, 1, 10)), DateTime(2027, 1, 4));
  });
}
