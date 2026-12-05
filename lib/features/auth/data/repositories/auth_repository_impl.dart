import 'package:shared_preferences/shared_preferences.dart';
import '../../../../services/api_service.dart';
import '../../../../utils/validators.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';

/// Implementasi Repository (Data Layer) untuk fitur Auth.
/// Menghubungkan ApiService (REST API Railway) & SharedPreferences (persistensi sesi).
class AuthRepositoryImpl implements AuthRepository {
  @override
  Future<AuthSession> login({
    required String phone,
    required String password,
  }) async {
    final normalizedPhone = Validators.normalizePhone(phone);
    final result = await ApiService.login(normalizedPhone, password);
    final data = result['data'] as Map<String, dynamic>? ?? const {};
    final id = int.tryParse('${data['id']}');
    if (id == null) {
      throw StateError('Data akun dari server tidak valid.');
    }

    return AuthSession(
      userId: id,
      name: data['nama'] as String? ?? 'Pecinta Kuliner',
      phone: data['no_whatsapp']?.toString() ?? normalizedPhone,
      role: data['role']?.toString() ?? 'customer',
      token: data['token'] as String? ?? 'server-token-$normalizedPhone',
      jwtToken: data['jwt_token'] as String?,
      loginTimestamp: DateTime.now().millisecondsSinceEpoch,
    );
  }

  @override
  Future<Map<String, dynamic>> sendOtp({
    required String phone,
    required String type,
  }) {
    return ApiService.sendOtp(Validators.normalizePhone(phone), type: type);
  }

  @override
  Future<Map<String, dynamic>> verifyOtp({
    required String phone,
    required String otpCode,
    String? name,
    String? password,
    required bool isRegister,
  }) {
    return ApiService.verifyOtp(
      phone: Validators.normalizePhone(phone),
      otpCode: otpCode.trim(),
      name: name?.trim(),
      password: password,
      isRegister: isRegister,
    );
  }

  @override
  Future<Map<String, dynamic>> forgotPassword({
    required String phone,
    required String otpCode,
    required String newPassword,
  }) {
    return ApiService.forgotPassword(
      phone: Validators.normalizePhone(phone),
      otpCode: otpCode.trim(),
      newPassword: newPassword,
    );
  }

  @override
  Future<Map<String, dynamic>> verifySession(String jwtToken) async {
    final response = await ApiService.verifySession(jwtToken);
    final userMap = response['user'];
    if (userMap is Map) {
      return Map<String, dynamic>.from(userMap);
    }
    return const {};
  }

  @override
  Future<void> saveSession(AuthSession session) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('user_id', session.userId);
    await prefs.setString('token', session.token);
    await prefs.setString('name', session.name);
    await prefs.setString('phone', session.phone);
    await prefs.setString('role', session.role);
    await prefs.setInt('login_timestamp', session.loginTimestamp);
    if (session.jwtToken != null && session.jwtToken!.isNotEmpty) {
      await prefs.setString('jwt_token', session.jwtToken!);
    }
  }

  @override
  Future<AuthSession?> loadPersistedSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final userId = prefs.getInt('user_id');
    if (token == null || userId == null) return null;

    return AuthSession(
      userId: userId,
      name: prefs.getString('name') ?? '',
      phone: prefs.getString('phone') ?? '',
      role: prefs.getString('role') ?? 'customer',
      token: token,
      jwtToken: prefs.getString('jwt_token'),
      loginTimestamp: prefs.getInt('login_timestamp') ?? 0,
    );
  }

  @override
  Future<void> clearPersistedSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    await prefs.remove('token');
    await prefs.remove('jwt_token');
    await prefs.remove('name');
    await prefs.remove('phone');
    await prefs.remove('role');
    await prefs.remove('login_timestamp');
  }
}
