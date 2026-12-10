
class Exercice {
  final String exerciseId;
  final String name;
  final String gifUrl;

  final List<String> bodyParts;
  final List<String> equipments;
  final List<String> targetMuscles;
  final List<String> secondaryMuscles;
  final List<String> instructions;

  Exercice({
    required this.exerciseId,
    required this.name,
    required this.gifUrl,
    required this.bodyParts,
    required this.equipments,
    required this.targetMuscles,
    required this.secondaryMuscles,
    required this.instructions,
  });

  factory Exercice.fromMap(Map<String, dynamic> map) {
    return Exercice(
      exerciseId: map['exerciseId']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      gifUrl: map['gifUrl']?.toString() ?? '',

      bodyParts: List<String>.from(map['bodyParts'] ?? []),
      equipments: List<String>.from(map['equipments'] ?? []),
      targetMuscles: List<String>.from(map['targetMuscles'] ?? []),
      secondaryMuscles: List<String>.from(map['secondaryMuscles'] ?? []),
      instructions: List<String>.from(map['instructions'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'exerciseId': exerciseId,
      'name': name,
      'gifUrl': gifUrl,
      'bodyParts': bodyParts,
      'equipments': equipments,
      'targetMuscles': targetMuscles,
      'secondaryMuscles': secondaryMuscles,
      'instructions': instructions,
    };
  }
}
