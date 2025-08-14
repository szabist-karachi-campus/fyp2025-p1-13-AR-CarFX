class AuthResponse {
  final int statusCode;
  final String username;
  final String email;

  AuthResponse({
    required this.statusCode,
    required this.username,
    required this.email,
  });
}
