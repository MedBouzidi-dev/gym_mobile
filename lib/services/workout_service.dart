import 'package:gym_mobile/exercises/data/exercise_repository.dart';
import 'package:gym_mobile/model/exercice.dart';
import 'package:gym_mobile/model/workout.dart';
import 'package:gym_mobile/programs/data/workout_repository.dart';

class WorkoutService {
  static final WorkoutService instance = WorkoutService._();
  WorkoutService._();

  final WorkoutRepository _workouts = WorkoutRepository();
  final ExerciseRepository _exercises = ExerciseRepository();

  Future<WorkoutProgram?> getActiveProgram() => _workouts.getActive();

  Future<WorkoutProgram> createProgram(String name, String description) =>
      _workouts.create(name, description);

  Future<WorkoutProgram> updateProgram(int programId, String name, String description) =>
      _workouts.update(programId, name, description);

  Future<WorkoutProgram> getProgram(int programId) => _workouts.get(programId);

  Future<void> setRestDay(int programId, String day, bool restDay) =>
      _workouts.setRestDay(programId, day, restDay);

  Future<PlannedExercise> addExercise(
    int programId,
    String day,
    Exercice exercise,
    List<int> reps,
    String? notes,
  ) => _workouts.addExercise(programId, day, exercise, reps, notes);

  Future<PlannedExercise> updateExercise(
    int programId,
    String day,
    PlannedExercise exercise,
  ) => _workouts.updateExercise(programId, day, exercise);

  Future<void> deleteExercise(int programId, String day, int exerciseId) =>
      _workouts.deleteExercise(programId, day, exerciseId);

  Future<List<Exercice>> searchExercises(String query) =>
      _exercises.search(query);

  Future<List<WorkoutProgram>> getAllPrograms() => _workouts.getAll();

  Future<WorkoutProgram> activateProgram(int programId) =>
      _workouts.activate(programId);

  Future<WorkoutProgram> deactivateProgram(int programId) =>
      _workouts.deactivate(programId);

  Future<void> deleteProgram(int programId) => _workouts.delete(programId);
}
