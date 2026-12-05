/// Entity murni untuk sesi autentikasi pengguna.
class AuthSession {
  final int userId;
  final String name;
  final String phone;
  final String role;
  final String token;
  final String? jwtToken;
  final int loginTimestamp;

  const AuthSession({
    required this.userId,
    required this.name,
    required this.phone,
    this.role = 'customer',
    required this.token,
    this.jwtToken,
    required this.loginTimestamp,
  });

  /// Mengembalikan JWT token bila tersedia, atau fallback ke token legacy.
  String get effectiveToken =>
      (jwtToken != null && jwtToken!.trim().isNotEmpty) ? jwtToken! : token;

  bool get hasJwtToken => jwtToken != null && jwtToken!.trim().isNotEmpty;

  AuthSession copyWith({
    int? userId,
    String? name,
    String? phone,
    String? role,
    String? token,
    String? jwtToken,
    int? loginTimestamp,
  }) {
    return AuthSession(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      token: token ?? this.token,
      jwtToken: jwtToken ?? this.jwtToken,
      loginTimestamp: loginTimestamp ?? this.loginTimestamp,
    );
  }
}
