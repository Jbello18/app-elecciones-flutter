class AuthUser {
  final String id;
  final String email;
  final String? fullName;
  final String role;

  const AuthUser({
    required this.id,
    required this.email,
    this.fullName,
    this.role = 'estudiante',
  });

  bool get isAdmin => role.toLowerCase() == 'admin';
  bool get isEstudiante => !isAdmin;
}