import 'package:flutter_test/flutter_test.dart';
import 'package:puthu_lanang_flutter/features/auth/domain/entities/auth_session.dart';
import 'package:puthu_lanang_flutter/features/auth/domain/repositories/auth_repository.dart';
import 'package:puthu_lanang_flutter/features/auth/domain/usecases/restore_auth_session.dart';
import 'package:puthu_lanang_flutter/features/auth/domain/usecases/sync_user_session.dart';
import 'package:puthu_lanang_flutter/services/api_service.dart';
import 'package:puthu_lanang_flutter/utils/validators.dart';

class _FakeAuthRepository implements AuthRepository {
  AuthSession? persisted;
  Map<String, dynamic> serverUserResponse = const {};
  bool throwSessionExpired = false;
  bool cleared = false;

  @override
  Future<AuthSession> login({required String phone, required String password}) {
    throw UnimplementedError();
  }

  @override
  Future<Map<String, dynamic>> sendOtp(
      {required String phone, required String type}) {
    throw UnimplementedError();
  }

  @override
  Future<Map<String, dynamic>> verifyOtp({
    required String phone,
    required String otpCode,
    String? name,
    String? password,
    required bool isRegister,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<Map<String, dynamic>> forgotPassword({
    required String phone,
    required String otpCode,
    required String newPassword,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<Map<String, dynamic>> verifySession(String jwtToken) async {
    if (throwSessionExpired) {
      throw SessionExpiredException('Token kedaluwarsa');
    }
    return serverUserResponse;
  }

  @override
  Future<void> saveSession(AuthSession session) async {
    persisted = session;
  }

  @override
  Future<AuthSession?> loadPersistedSession() async => persisted;

  @override
  Future<void> clearPersistedSession() async {
    cleared = true;
    persisted = null;
  }
}

void main() {
  group('Validators (Auth Input)', () {
    test('normalizes Indonesian WhatsApp numbers with +62 or dashes', () {
      expect(Validators.normalizePhone('+62 812-3456-7890'), '081234567890');
      expect(Validators.normalizePhone('0812 3456 7890'), '081234567890');
      expect(Validators.phone('+62 812-3456-7890'), isNull);
      expect(Validators.phone('12345'), isNotNull);
    });

    test('validates password and confirmPassword', () {
      expect(Validators.password('12345', minLength: 6), isNotNull);
      expect(Validators.password('123456', minLength: 6), isNull);
      expect(Validators.confirmPassword('123456', '123456'), isNull);
      expect(Validators.confirmPassword('abcdef', '123456'), isNotNull);
    });

    test('validates 4-digit OTP code', () {
      expect(Validators.otp('4829'), isNull);
      expect(Validators.otp('48'), isNotNull);
      expect(Validators.otp('abcd'), isNotNull);
    });
  });

  group('ApiService Base URL Normalization', () {
    test('defaults to Railway production backend with /api suffix', () {
      expect(
        ApiService.baseUrl,
        'https://puthulanangbackend-production.up.railway.app/api',
      );
    });

    test('normalizes dart-define API_BASE_URL with or without /api suffix', () {
      expect(
        ApiService.normalizeBaseUrl(
          'https://puthulanangbackend-production.up.railway.app',
        ),
        'https://puthulanangbackend-production.up.railway.app/api',
      );
      expect(
        ApiService.normalizeBaseUrl(
          'https://puthulanangbackend-production.up.railway.app/',
        ),
        'https://puthulanangbackend-production.up.railway.app/api',
      );
      expect(
        ApiService.normalizeBaseUrl(
          'https://puthulanangbackend-production.up.railway.app/api/',
        ),
        'https://puthulanangbackend-production.up.railway.app/api',
      );
    });
  });

  group('AuthSession & RestoreAuthSession', () {
    test('effectiveToken prioritizes JWT over legacy token', () {
      const withJwt = AuthSession(
        userId: 1,
        name: 'Rendy',
        phone: '081234567890',
        token: 'server-token-081234567890',
        jwtToken: 'eyJhbGciOiJIUzI1NiJ9.payload.sig',
        loginTimestamp: 1000,
      );
      expect(withJwt.hasJwtToken, isTrue);
      expect(withJwt.effectiveToken, 'eyJhbGciOiJIUzI1NiJ9.payload.sig');

      const legacyOnly = AuthSession(
        userId: 1,
        name: 'Rendy',
        phone: '081234567890',
        token: 'server-token-081234567890',
        loginTimestamp: 1000,
      );
      expect(legacyOnly.hasJwtToken, isFalse);
      expect(legacyOnly.effectiveToken, 'server-token-081234567890');
    });

    test('syncs updated user name and role from database during session restore',
        () async {
      final repo = _FakeAuthRepository()
        ..persisted = AuthSession(
          userId: 10,
          name: 'Nama Lama',
          phone: '081234567890',
          token: 'server-token-081234567890',
          jwtToken: 'valid.jwt.token',
          loginTimestamp: DateTime.now().millisecondsSinceEpoch,
        )
        ..serverUserResponse = {
          'id': 10,
          'nama': 'Muhammad Rendy Ramadhani',
          'no_whatsapp': '081234567890',
          'role': 'customer',
        };

      final restored = await RestoreAuthSession(repo).execute();
      expect(restored, isNotNull);
      expect(restored!.name, 'Muhammad Rendy Ramadhani');
      expect(repo.persisted!.name, 'Muhammad Rendy Ramadhani');
    });

    test('clears persisted session when backend rejects expired JWT', () async {
      final repo = _FakeAuthRepository()
        ..persisted = AuthSession(
          userId: 10,
          name: 'Rendy',
          phone: '081234567890',
          token: 'server-token-081234567890',
          jwtToken: 'expired.jwt.token',
          loginTimestamp: DateTime.now().millisecondsSinceEpoch,
        )
        ..throwSessionExpired = true;

      final restored = await RestoreAuthSession(repo).execute();
      expect(restored, isNull);
      expect(repo.cleared, isTrue);
    });

    test('SyncUserSession updates persisted profile from verify-session',
        () async {
      final repo = _FakeAuthRepository()
        ..serverUserResponse = {
          'id': 10,
          'nama': 'Rendy Updated',
          'no_whatsapp': '089988776655',
          'role': 'customer',
        };

      final current = AuthSession(
        userId: 10,
        name: 'Rendy',
        phone: '081234567890',
        token: 'server-token-081234567890',
        jwtToken: 'valid.jwt.token',
        loginTimestamp: DateTime.now().millisecondsSinceEpoch,
      );

      final synced = await SyncUserSession(repo).execute(current);
      expect(synced.name, 'Rendy Updated');
      expect(synced.phone, '089988776655');
    });
  });
}
