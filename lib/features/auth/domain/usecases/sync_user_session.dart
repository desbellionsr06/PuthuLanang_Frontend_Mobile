import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

/// Use Case: Menyinkronkan data profil pengguna terbaru dari database MySQL
/// menggunakan endpoint `POST /api/auth/verify-session` dengan JWT aktif.
class SyncUserSession {
  final AuthRepository _repository;

  const SyncUserSession(this._repository);

  Future<AuthSession> execute(AuthSession currentSession) async {
    final jwt = currentSession.jwtToken;
    if (jwt == null || jwt.trim().isEmpty) {
      throw StateError('Token JWT tidak tersedia. Silakan masuk ulang.');
    }

    final serverUser = await _repository.verifySession(jwt);
    final updatedSession = currentSession.copyWith(
      name: serverUser['nama']?.toString().trim().isNotEmpty == true
          ? serverUser['nama'].toString().trim()
          : currentSession.name,
      phone: serverUser['no_whatsapp']?.toString().trim().isNotEmpty == true
          ? serverUser['no_whatsapp'].toString().trim()
          : currentSession.phone,
      role: serverUser['role']?.toString().trim().isNotEmpty == true
          ? serverUser['role'].toString().trim()
          : currentSession.role,
    );

    await _repository.saveSession(updatedSession);
    return updatedSession;
  }
}
