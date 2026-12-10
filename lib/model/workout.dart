class WorkoutSet {
  final int? id;
  final int setNumber;
  final int reps;

  WorkoutSet({this.id, required this.setNumber, required this.reps});

  factory WorkoutSet.fromJson(Map<String, dynamic> json) => WorkoutSet(
        id: json['id'] as int?,
        setNumber: (json['setNumber'] ?? 0) as int,
        reps: (json['reps'] ?? 0) as int,
      );

  Map<String, dynamic> toJson() => {'setNumber': setNumber, 'reps': reps};
}

class PlannedExercise {
  final int? id;
  final String externalExerciseId;
  final String exerciseName;
  final String? exerciseGifUrl;
  final String? notes;
  final int orderIndex;
  final List<WorkoutSet> sets;

  PlannedExercise({
    this.id,
    required this.externalExerciseId,
    required this.exerciseName,
    this.exerciseGifUrl,
    this.notes,
    required this.orderIndex,
    required this.sets,
  });

  factory PlannedExercise.fromJson(Map<String, dynamic> json) => PlannedExercise(
        id: json['id'] as int?,
        externalExerciseId: json['externalExerciseId']?.toString() ?? '',
        exerciseName: json['exerciseName']?.toString() ?? '',
        exerciseGifUrl: json['exerciseGifUrl']?.toString(),
        notes: json['notes']?.toString(),
        orderIndex: (json['orderIndex'] ?? 0) as int,
        sets: ((json['sets'] as List<dynamic>?) ?? [])
            .map((item) => WorkoutSet.fromJson(item as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'externalExerciseId': externalExerciseId,
        'exerciseName': exerciseName,
        'exerciseGifUrl': exerciseGifUrl,
        'notes': notes,
        'orderIndex': orderIndex,
        'sets': sets.map((set) => set.toJson()).toList(),
      };
}

class WorkoutDay {
  final int? id;
  final String dayOfWeek;
  final bool restDay;
  final List<PlannedExercise> exercises;

  WorkoutDay({this.id, required this.dayOfWeek, required this.restDay, required this.exercises});

  factory WorkoutDay.fromJson(Map<String, dynamic> json) => WorkoutDay(
        id: json['id'] as int?,
        dayOfWeek: json['dayOfWeek']?.toString() ?? '',
        restDay: json['restDay'] == true,
        exercises: ((json['exercises'] as List<dynamic>?) ?? [])
            .map((item) => PlannedExercise.fromJson(item as Map<String, dynamic>))
            .toList(),
      );
}

class WorkoutProgram {
  final int? id;
  final String name;
  final String description;
  final bool active;
  final List<WorkoutDay> days;

  WorkoutProgram({this.id, required this.name, required this.description, required this.active, required this.days});

  factory WorkoutProgram.fromJson(Map<String, dynamic> json) => WorkoutProgram(
        id: json['id'] as int?,
        name: json['name']?.toString() ?? '',
        description: json['description']?.toString() ?? '',
        active: json['active'] == true,
        days: ((json['days'] as List<dynamic>?) ?? [])
            .map((item) => WorkoutDay.fromJson(item as Map<String, dynamic>))
            .toList(),
      );
}
