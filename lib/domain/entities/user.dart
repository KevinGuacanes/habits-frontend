/// Entidad de usuario completa.
class User {
  final int id;
  final String firstName;
  final String lastName;
  final DateTime? birthDate;
  final int gender;
  final String username;
  final String role;
  final bool isActive;
  final int totalHabits;

  const User({
    this.id = 0,
    required this.firstName,
    required this.lastName,
    this.birthDate,
    this.gender = 0,
    required this.username,
    this.role = 'User',
    this.isActive = true,
    this.totalHabits = 0,
  });

  String get displayName => '$firstName $lastName'.trim();

  /// Edad calculada desde la fecha de nacimiento.
  int get age {
    if (birthDate == null) return 0;
    final now = DateTime.now();
    int a = now.year - birthDate!.year;
    if (now.month < birthDate!.month ||
        (now.month == birthDate!.month && now.day < birthDate!.day)) {
      a--;
    }
    return a;
  }

  String get genderLabel {
    switch (gender) {
      case 1:
        return 'Masculino';
      case 2:
        return 'Femenino';
      case 3:
        return 'Otro';
      default:
        return 'No especificado';
    }
  }

  bool get isAdminRole => role == 'Admin';

  /// Crea User desde JSON del backend.
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int? ?? 0,
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      birthDate: json['birthDate'] != null
          ? DateTime.tryParse(json['birthDate'] as String)
          : null,
      gender: json['gender'] as int? ?? 0,
      username: json['username'] as String? ?? '',
      role: json['role'] as String? ?? 'User',
      isActive: json['isActive'] as bool? ?? true,
      totalHabits: json['totalHabits'] as int? ?? 0,
    );
  }
}
