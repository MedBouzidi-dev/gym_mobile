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
    List<String> strings(dynamic value) {
      if (value is! List) return const <String>[];
      return value.map((item) {
        if (item is String) return item;
        if (item is Map) return (item['name'] ?? item['value'] ?? item.toString()).toString();
        return item.toString();
      }).toList();
    }

    return Exercice(
      exerciseId: (map['exerciseId'] ?? map['id'] ?? map['_id'])?.toString() ?? '',
      name: (map['name'] ?? map['title'])?.toString() ?? '',
      gifUrl: (map['gifUrl'] ?? map['gif'] ?? map['image'])?.toString() ?? '',
      bodyParts: strings(map['bodyParts'] ?? map['bodyPart'] ?? map['bodyPartsList']),
      equipments: strings(map['equipments'] ?? map['equipment']),
      targetMuscles: strings(map['targetMuscles'] ?? map['target']),
      secondaryMuscles: strings(map['secondaryMuscles'] ?? map['secondary']),
      instructions: strings(map['instructions'] ?? map['instructionsList']),
    );
  }

  Map<String, dynamic> toMap() => {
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
