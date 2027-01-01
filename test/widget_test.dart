import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:gym_mobile/core/database/app_database.dart';
import 'package:gym_mobile/features/auth/data/auth_repository.dart';
import 'package:gym_mobile/features/auth/models/local_user.dart';
import 'package:gym_mobile/model/exercice.dart';
import 'package:gym_mobile/programs/data/workout_repository.dart';

void main() {
  sqfliteFfiInit();

  late Database database;

  setUp(() async {
    database = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await AppDatabase.createSchema(database);
    await AppDatabase.useDatabase(database);
  });

  tearDown(() async {
    await AppDatabase.closeTestDatabase();
  });

  test('register hashes password and login restores a local session', () async {
    final auth = AuthRepository();
    final user = await auth.register(firstName: 'Test', lastName: 'User', email: 'test@example.com', password: 'secret123');

    expect(user.email, 'test@example.com');
    expect(await auth.login('test@example.com', 'wrong'), isNull);

    final loggedIn = await auth.login('test@example.com', 'secret123');
    expect(loggedIn, isA<LocalUser>());
    expect((await auth.getLoggedInUser())?.email, 'test@example.com');

    await auth.logout();
    expect(await auth.getLoggedInUser(), isNull);
  });

  test('program has exactly seven days and activation is unique', () async {
    final auth = AuthRepository();
    await auth.register(firstName: 'Gym', lastName: 'Mate', email: 'gym@example.com', password: 'secret123');
    final workouts = WorkoutRepository();

    final first = await workouts.create('Strength', 'Full body');
    final second = await workouts.create('Cardio', 'Conditioning');

    expect(first.days.length, 7);
    expect(second.days.length, 7);

    await workouts.activate(first.id!);
    expect((await workouts.getActive())?.id, first.id);

    await workouts.activate(second.id!);
    final activeRows = await database.query('workout_programs', where: 'active = 1');
    expect(activeRows.length, 1);
    expect(activeRows.first['id'], second.id);
  });

  test('planned exercise and sets remain offline in SQLite', () async {
    await AuthRepository().register(firstName: 'Gym', lastName: 'Mate', email: 'offline@example.com', password: 'secret123');
    final workouts = WorkoutRepository();
    final program = await workouts.create('Offline', 'Works without network');

    await workouts.addExercise(program.id!, 'MONDAY', Exercice(
      exerciseId: 'push-up',
      name: 'Push-up',
      gifUrl: '',
      bodyParts: const ['chest'],
      equipments: const ['body weight'],
      targetMuscles: const ['pectorals'],
      secondaryMuscles: const [],
      instructions: const ['Lower your body'],
    ), [12, 10, 8], 'Controlled tempo');

    final saved = await workouts.get(program.id!);
    final monday = saved.days.firstWhere((day) => day.dayOfWeek == 'MONDAY');
    expect(monday.exercises.single.exerciseName, 'Push-up');
    expect(monday.exercises.single.sets.map((set) => set.reps).toList(), [12, 10, 8]);
  });
}
