// lib/features/health/models/user.dart
class User {
  final String id;
  final String name;
  final String role; // 'veterinarian', 'employee', 'admin'

  User({
    required this.id,
    required this.name,
    required this.role,
  });
}