class User {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String password;
  final String role; // 'admin' or 'user'
  final DateTime joinDate;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
    required this.role,
    required this.joinDate,
  });
}
