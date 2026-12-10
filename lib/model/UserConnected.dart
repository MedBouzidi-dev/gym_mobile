class UserConnected{
 int id;
 String firstName;
 String lastName;
 String email;

  UserConnected({
required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
  });

factory UserConnected.fromJson(Map<String, dynamic> json) {
  return UserConnected(
    id: int.tryParse(json['id'].toString()) ?? 0,
    firstName: json['firstName'] ?? '',
    lastName: json['lastName'] ?? '',
    email: json['email'] ?? '',
  );
}
}