class LocalUser {
  final int? id;
  final String firstName;
  final String lastName;
  final String email;
  final int? age;
  final double? weightKg;
  final double? heightCm;
  final String fitnessGoal;

  const LocalUser({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.age,
    this.weightKg,
    this.heightCm,
    this.fitnessGoal = '',
  });

  String get fullName => '$firstName $lastName'.trim();

  Map<String, dynamic> toMap() => {
        'id': id,
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'age': age,
        'weight_kg': weightKg,
        'height_cm': heightCm,
        'fitness_goal': fitnessGoal,
      };

  factory LocalUser.fromMap(Map<String, dynamic> map) => LocalUser(
        id: map['id'] as int?,
        firstName: map['first_name']?.toString() ?? '',
        lastName: map['last_name']?.toString() ?? '',
        email: map['email']?.toString() ?? '',
        age: map['age'] as int?,
        weightKg: (map['weight_kg'] as num?)?.toDouble(),
        heightCm: (map['height_cm'] as num?)?.toDouble(),
        fitnessGoal: map['fitness_goal']?.toString() ?? '',
      );
}
