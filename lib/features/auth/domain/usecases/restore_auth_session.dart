import '../../../../services/api_service.dart';
import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

/// Use Case: Memulihkan sesi tersimpan saat aplikasi dibuka kembali (maks. 30 hari + cek JWT)
/// sekaligus menyinkronkan data profil terbaru (nama, no_whatsapp, role) dari database MySQL.
class RestoreAuthSession {
  final AuthRepository _repository;

  const RestoreAuthSession(this._repository);

  Future<AuthSession?> execute() async {
    final session = await _repository.loadPersistedSession();
    if (session == null) return null;

    if (session.loginTimestamp > 0) {
      final loginDate =
          DateTime.fromMillisecondsSinceEpoch(session.loginTimestamp);
      if (DateTime.now().difference(loginDate).inDays > 30) {
        await _repository.clearPersistedSession();
        return null;
      }
    }

    if (session.hasJwtToken) {
      try {
        final serverUser = await _repository.verifySession(session.jwtToken!);
        if (serverUser.isNotEmpty) {
          final synced = session.copyWith(
            name: serverUser['nama']?.toString().trim().isNotEmpty == true
                ? serverUser['nama'].toString().trim()
                : session.name,
            phone: serverUser['no_whatsapp']?.toString().trim().isNotEmpty == true
                ? serverUser['no_whatsapp'].toString().trim()
                : session.phone,
            role: serverUser['role']?.toString().trim().isNotEmpty == true
                ? serverUser['role'].toString().trim()
                : session.role,
          );
          await _repository.saveSession(synced);
          return synced;
        }
      } on SessionExpiredException {
        await _repository.clearPersistedSession();
        return null;
      } catch (_) {
        // Backend tidak terjangkau -> tetap izinkan sesi offline lokal
      }
    }

    return session;
  }
}
