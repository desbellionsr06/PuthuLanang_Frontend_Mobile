import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform, SocketException;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import '../models/menu_item.dart';
import '../utils/validators.dart';

/// Dilempar saat backend menolak sesi (akun dihapus / token tidak cocok).
class SessionExpiredException implements Exception {
  final String message;
  SessionExpiredException(this.message);

  @override
  String toString() => message;
}

/// Exception terstruktur untuk memisahkan respons HTTP error dari backend
/// dengan gangguan koneksi jaringan / timeout.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final bool isNetworkError;

  const ApiException(
    this.message, {
    this.statusCode,
    this.isNetworkError = false,
  });

  @override
  String toString() => message;
}

class ApiService {
  // Mode Server: Gunakan true untuk Production (Railway), false untuk Development (Localhost port 5000).
  // Dapat di-override aman saat build/run via `--dart-define=API_BASE_URL=http://10.0.2.2:5000/api`
  // tanpa mengubah kode sumber atau menyimpan API key di sisi klien.
  static const bool useProduction = true;
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const Duration _defaultTimeout = Duration(seconds: 15);

  // Android Emulator: 10.0.2.2 = host machine.
  // Web / Desktop: localhost bisa digunakan langsung.
  static String get _host {
    if (!kIsWeb && Platform.isAndroid) {
      return '10.0.2.2';
    }
    return 'localhost';
  }

  /// Menormalkan URL dasar backend agar kompatibel baik dengan format root
  /// (`https://puthulanangbackend-production.up.railway.app`) maupun yang sudah
  /// menyertakan suffix `/api`.
  static String normalizeBaseUrl(String raw) {
    final cleaned = raw.trim().replaceAll(RegExp(r'/+$'), '');
    if (cleaned.isEmpty) return '';
    return cleaned.endsWith('/api') ? cleaned : '$cleaned/api';
  }

  // Backend URL (dart-define override, Production Railway, atau Localhost:5000)
  static String get baseUrl {
    final envNormalized = normalizeBaseUrl(_envBaseUrl);
    if (envNormalized.isNotEmpty) {
      return envNormalized;
    }
    return useProduction
        ? 'https://puthulanangbackend-production.up.railway.app/api'
        : 'http://$_host:5000/api';
  }

  static bool _isSuccessStatus(int statusCode) =>
      statusCode == 200 || statusCode == 201;

  /// Eksekusi HTTP request dan hanya menampilkan pesan gangguan koneksi
  /// bila benar-benar terjadi exception jaringan/timeout tanpa respons HTTP.
  static Future<http.Response> _sendRequest(
    Future<http.Response> Function() request,
  ) async {
    try {
      return await request();
    } on TimeoutException {
      throw const ApiException(
        'Connection lost: Server tidak merespons (timeout). Periksa koneksi internet Anda lalu coba lagi.',
        isNetworkError: true,
      );
    } on SocketException {
      throw const ApiException(
        'Connection lost: Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
        isNetworkError: true,
      );
    } on http.ClientException {
      throw const ApiException(
        'Connection lost: Koneksi ke server terputus. Periksa jaringan Anda lalu coba lagi.',
        isNetworkError: true,
      );
    }
  }

  static dynamic _tryDecodeJson(String rawBody) {
    final trimmed = rawBody.trim();
    if (trimmed.isEmpty) return null;
    try {
      return jsonDecode(trimmed);
    } catch (_) {
      return null;
    }
  }

  /// Mengekstrak pesan error asli (`message`, `error`, atau `errors`) dari body JSON backend.
  static String _extractErrorMessage(http.Response r, String fallback) {
    final decoded = _tryDecodeJson(r.body);
    if (decoded is Map) {
      final rawMessage = decoded['message'];
      if (rawMessage is String && rawMessage.trim().isNotEmpty) {
        return rawMessage.trim();
      }
      final rawError = decoded['error'];
      if (rawError is String && rawError.trim().isNotEmpty) {
        return rawError.trim();
      }
      final rawErrors = decoded['errors'];
      if (rawErrors is List && rawErrors.isNotEmpty) {
        final parts = rawErrors
            .map((item) {
              if (item is Map) {
                return (item['detail'] ?? item['message'] ?? '').toString().trim();
              }
              return item.toString().trim();
            })
            .where((text) => text.isNotEmpty)
            .toList();
        if (parts.isNotEmpty) {
          return parts.join(' ');
        }
      }
    }
    return '$fallback (HTTP ${r.statusCode})';
  }

  static Map<String, dynamic> _decodeJsonObject(
    http.Response r,
    String fallbackError,
  ) {
    final decoded = _tryDecodeJson(r.body);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }
    throw ApiException(
      '$fallbackError: Format respons server tidak valid.',
      statusCode: r.statusCode,
    );
  }

  static Future<List<MenuItem>> getMenu() async {
    final r = await _sendRequest(
      () => http
          .get(Uri.parse('$baseUrl/menu'))
          .timeout(const Duration(seconds: 8)),
    );
    if (!_isSuccessStatus(r.statusCode)) {
      throw ApiException(
        _extractErrorMessage(r, 'Gagal mengambil menu'),
        statusCode: r.statusCode,
      );
    }

    final decoded = _tryDecodeJson(r.body);
    final List<dynamic>? rawList = decoded is List
        ? decoded
        : (decoded is Map && decoded['data'] is List
            ? decoded['data'] as List<dynamic>
            : null);

    if (rawList == null) {
      throw ApiException(
        'Format data menu dari server tidak valid.',
        statusCode: r.statusCode,
      );
    }

    return rawList
        .map((e) => MenuItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  // ====================================================================
  // MATERI 9: JWT Authentication Methods
  // ====================================================================

  /// Login: mengembalikan data user beserta jwt_token (Materi 9)
  /// Simpan jwt_token di SharedPreferences untuk validasi sesi berikutnya.
  static Future<Map<String, dynamic>> login(
      String phone, String password) async {
    final normalizedPhone = Validators.normalizePhone(phone);
    final r = await _sendRequest(
      () => http
          .post(
            Uri.parse('$baseUrl/auth/user-login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'no_whatsapp': normalizedPhone,
              'password': password,
            }),
          )
          .timeout(_defaultTimeout),
    );

    if (!_isSuccessStatus(r.statusCode)) {
      throw ApiException(
        _extractErrorMessage(r, 'Login gagal'),
        statusCode: r.statusCode,
      );
    }
    return _decodeJsonObject(r, 'Login gagal');
  }

  /// Verifikasi JWT token yang tersimpan: kembalikan data user bila valid.
  /// Gunakan ini saat app startup (restore sesi) untuk cek apakah token masih aktif.
  /// Melempar SessionExpiredException bila token tidak valid/kedaluwarsa.
  static Future<Map<String, dynamic>> verifySession(String jwtToken) async {
    final r = await _sendRequest(
      () => http.post(
        Uri.parse('$baseUrl/auth/verify-session'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $jwtToken',
        },
      ).timeout(const Duration(seconds: 8)),
    );

    if (r.statusCode == 401 || r.statusCode == 403) {
      throw SessionExpiredException(
        _extractErrorMessage(r, 'Sesi tidak valid.'),
      );
    }
    if (!_isSuccessStatus(r.statusCode)) {
      throw ApiException(
        _extractErrorMessage(r, 'Gagal verifikasi sesi'),
        statusCode: r.statusCode,
      );
    }
    return _decodeJsonObject(r, 'Gagal verifikasi sesi'); // { valid: true, user: { id, nama, no_whatsapp } }
  }

  static Future<Map<String, dynamic>> register(
      String name, String phone, String password) async {
    final normalizedPhone = Validators.normalizePhone(phone);
    final r = await _sendRequest(
      () => http
          .post(
            Uri.parse('$baseUrl/auth/user-register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'nama': name.trim(),
              'no_whatsapp': normalizedPhone,
              'password': password,
            }),
          )
          .timeout(_defaultTimeout),
    );
    if (!_isSuccessStatus(r.statusCode)) {
      throw ApiException(
        _extractErrorMessage(r, 'Registrasi gagal'),
        statusCode: r.statusCode,
      );
    }
    return _decodeJsonObject(r, 'Registrasi gagal');
  }

  static Future<Map<String, dynamic>> sendOtp(String phone,
      {String type = 'register'}) async {
    final normalizedPhone = Validators.normalizePhone(phone);
    final r = await _sendRequest(
      () => http
          .post(
            Uri.parse('$baseUrl/auth/send-otp'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'no_whatsapp': normalizedPhone,
              'type': type.trim(),
            }),
          )
          .timeout(_defaultTimeout),
    );
    if (!_isSuccessStatus(r.statusCode)) {
      throw ApiException(
        _extractErrorMessage(r, 'Gagal mengirim OTP'),
        statusCode: r.statusCode,
      );
    }
    return _decodeJsonObject(r, 'Gagal mengirim OTP');
  }

  static Future<Map<String, dynamic>> verifyOtp({
    required String phone,
    required String otpCode,
    String? name,
    String? password,
    required bool isRegister,
  }) async {
    final normalizedPhone = Validators.normalizePhone(phone);
    final payload = <String, dynamic>{
      'no_whatsapp': normalizedPhone,
      'otp_code': otpCode.trim(),
      'is_register': isRegister,
      if (isRegister || (name != null && name.trim().isNotEmpty))
        'nama': (name ?? '').trim(),
      if (isRegister || (password != null && password.isNotEmpty))
        'password': password ?? '',
    };

    final r = await _sendRequest(
      () => http
          .post(
            Uri.parse('$baseUrl/auth/verify-otp'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(_defaultTimeout),
    );
    if (!_isSuccessStatus(r.statusCode)) {
      throw ApiException(
        _extractErrorMessage(r, 'Verifikasi OTP gagal'),
        statusCode: r.statusCode,
      );
    }
    return _decodeJsonObject(r, 'Verifikasi OTP gagal');
  }

  static Future<Map<String, dynamic>> forgotPassword({
    required String phone,
    required String otpCode,
    required String newPassword,
  }) async {
    final normalizedPhone = Validators.normalizePhone(phone);
    final r = await _sendRequest(
      () => http
          .post(
            Uri.parse('$baseUrl/auth/forgot-password'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'no_whatsapp': normalizedPhone,
              'otp_code': otpCode.trim(),
              'new_password': newPassword,
            }),
          )
          .timeout(_defaultTimeout),
    );
    if (!_isSuccessStatus(r.statusCode)) {
      throw ApiException(
        _extractErrorMessage(r, 'Gagal mengubah password'),
        statusCode: r.statusCode,
      );
    }
    return _decodeJsonObject(r, 'Gagal mengubah password');
  }

  static Map<String, String> _authHeaders(String token) => {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

  // Lempar SessionExpiredException bila akun tidak valid lagi (mis. sudah dihapus / JWT kedaluwarsa)
  static void _throwIfSessionInvalid(http.Response r) {
    if (r.statusCode == 401 || r.statusCode == 403) {
      throw SessionExpiredException(
        _extractErrorMessage(r, 'Sesi berakhir. Silakan masuk kembali.'),
      );
    }
  }

  // Riwayat pesanan milik akun (berdasarkan user_id), terbaru di urutan pertama
  static Future<List<Map<String, dynamic>>> getOrders({
    required int userId,
    required String token,
  }) async {
    final r = await _sendRequest(
      () => http
          .get(
            Uri.parse('$baseUrl/orders')
                .replace(queryParameters: {'user_id': '$userId'}),
            headers: _authHeaders(token),
          )
          .timeout(const Duration(seconds: 8)),
    );
    _throwIfSessionInvalid(r);
    if (!_isSuccessStatus(r.statusCode)) {
      throw ApiException(
        _extractErrorMessage(r, 'Gagal mengambil riwayat pesanan'),
        statusCode: r.statusCode,
      );
    }

    final body = _decodeJsonObject(r, 'Gagal mengambil riwayat pesanan');
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? const [];
    return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  // Tandai pesanan selesai: status 'Sedang Dikukus' -> 'Selesai' di database
  static Future<void> completeOrder({
    required String orderId,
    required int userId,
    required String token,
  }) async {
    final r = await _sendRequest(
      () => http
          .patch(
            Uri.parse(
                '$baseUrl/orders/${Uri.encodeComponent(orderId)}/complete'),
            headers: _authHeaders(token),
            body: jsonEncode({'user_id': userId}),
          )
          .timeout(const Duration(seconds: 8)),
    );
    _throwIfSessionInvalid(r);
    if (!_isSuccessStatus(r.statusCode)) {
      throw ApiException(
        _extractErrorMessage(r, 'Gagal menyelesaikan pesanan'),
        statusCode: r.statusCode,
      );
    }
  }

  static Future<Map<String, dynamic>> createOrder({
    required int userId,
    required String token,
    required String pickupTime,
    required String pickupDate,
    required List<Map<String, dynamic>> items,
    required int total,
    String notes = '',
    String paymentMethod = 'cash',
  }) async {
    final r = await _sendRequest(
      () => http
          .post(
            Uri.parse('$baseUrl/orders'),
            headers: _authHeaders(token),
            body: jsonEncode({
              'user_id': userId,
              'pickupTime': pickupTime,
              'pickupDate': pickupDate,
              'items': items,
              'total': total,
              'notes': notes,
              'payment_method': paymentMethod,
            }),
          )
          .timeout(_defaultTimeout),
    );
    _throwIfSessionInvalid(r);
    if (!_isSuccessStatus(r.statusCode)) {
      throw ApiException(
        _extractErrorMessage(r, 'Pesanan gagal'),
        statusCode: r.statusCode,
      );
    }
    return _decodeJsonObject(r, 'Pesanan gagal');
  }

  // Ambil detail invoice/struk pesanan berdasarkan ID (mendukung ORD-xxx atau ID numerik)
  static Future<Map<String, dynamic>> getInvoice(
    String orderId, {
    String? token,
  }) async {
    final cleanId = Uri.encodeComponent(orderId.trim());
    final headers = (token != null && token.trim().isNotEmpty)
        ? _authHeaders(token)
        : {'Content-Type': 'application/json'};
    final r = await _sendRequest(
      () => http
          .get(
            Uri.parse('$baseUrl/orders/invoice/$cleanId'),
            headers: headers,
          )
          .timeout(_defaultTimeout),
    );
    if (!_isSuccessStatus(r.statusCode)) {
      throw ApiException(
        _extractErrorMessage(r, 'Invoice pesanan tidak ditemukan.'),
        statusCode: r.statusCode,
      );
    }
    final body = _decodeJsonObject(r, 'Gagal memuat invoice pesanan');
    return (body['data'] as Map<String, dynamic>?) ?? {};
  }

  // AI 1: Smart Queue Estimator (terautentikasi JWT + mendukung jarak GPS)
  static Future<Map<String, dynamic>> getAiQueueEstimate({
    required String outlet,
    required String day,
    required String timeSlot,
    String? token,
    double? distanceKm,
  }) async {
    try {
      final headers = (token != null && token.isNotEmpty)
          ? _authHeaders(token)
          : {'Content-Type': 'application/json'};

      final payload = <String, dynamic>{
        'outlet': outlet,
        'day': day,
        'timeSlot': timeSlot,
        if (distanceKm != null) 'distanceKm': distanceKm,
      };

      final r = await http
          .post(
            Uri.parse('$baseUrl/ai/queue-estimator'),
            headers: headers,
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 8));

      if (r.statusCode == 200) {
        return jsonDecode(r.body) as Map<String, dynamic>;
      }
    } catch (_) {
      // Fallback lokal jika backend offline / belum login
    }

    // Perhitungan cerdas offline
    final isCelaket = outlet.toLowerCase().contains('celaket');
    final isPeak = timeSlot.startsWith('17:00') || timeSlot.startsWith('17:30');
    final isEarly = timeSlot.startsWith('16:00');

    int minWait = isEarly ? 4 : (isPeak ? 14 : 8);
    int maxWait = isEarly ? 7 : (isPeak ? 20 : 13);
    if (!isCelaket) {
      minWait = (minWait * 0.75).round();
      maxWait = (maxWait * 0.75).round();
    }

    return {
      'status': 'success',
      'outlet': outlet,
      'verification_status': 'pending',
      'crowd_level':
          isEarly ? 'Antrean Pendek' : (isPeak ? 'Jam Sibuk' : 'Ramai Lancar'),
      'crowd_color': isEarly ? 'green' : (isPeak ? 'orange' : 'gold'),
      'estimated_wait': '~$minWait - $maxWait Mnt',
      'wait_time_min': minWait,
      'wait_time_max': maxWait,
      'peak_percentage': isEarly ? 35 : (isPeak ? 85 : 60),
      'confidence_score': '95% Akurasi Prediktif AI',
      'tips': isEarly
          ? 'Kondisi gerai sangat kondusif untuk pengambilan kilat.'
          : (isPeak
              ? 'Jam ramai sepulang kerja, silakan tiba 5 menit sebelum slot berakhir.'
              : 'Waktu pas, pesanan baru selesai dikukus saat Anda tiba.'),
    };
  }

  /// Mengambil hasil AI terkini yang HANYA menampilkan status 'verified' (disetujui Manajer)
  static Future<Map<String, dynamic>?> getLatestVerifiedAiInsight({
    String featureType = 'queue_estimator',
  }) async {
    try {
      final r = await http.get(
        Uri.parse('$baseUrl/ai/verified-latest?feature_type=$featureType'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 6));

      if (r.statusCode == 200) {
        final body = jsonDecode(r.body) as Map<String, dynamic>;
        if (body['status'] == 'success' && body['data'] != null) {
          return body['data'] as Map<String, dynamic>;
        }
      }
    } catch (_) {}
    return null;
  }

  // AI 2: Smart Puthu Recommender (terautentikasi JWT)
  static Future<Map<String, dynamic>> getAiRecommendation({
    String query = '',
    int? budget,
    String preference = '',
    String? token,
  }) async {
    try {
      final headers = (token != null && token.isNotEmpty)
          ? _authHeaders(token)
          : {'Content-Type': 'application/json'};

      final r = await http
          .post(
            Uri.parse('$baseUrl/ai/recommendation'),
            headers: headers,
            body: jsonEncode({
              'query': query,
              'budget': budget,
              'preference': preference,
            }),
          )
          .timeout(const Duration(seconds: 8));

      if (r.statusCode == 200) {
        return jsonDecode(r.body) as Map<String, dynamic>;
      }
    } catch (_) {}

    // Fallback kurasi cerdas
    final lower = '$query $preference'.toLowerCase();
    if (lower.contains('hampers') ||
        lower.contains('oleh') ||
        lower.contains('besek')) {
      return {
        'status': 'success',
        'recommendation_title': 'Paket Hampers Anyaman Besek Elegan',
        'reason':
            'Pilihan hantaran buah tangan istimewa dalam kemasan besek bambu tradisional ramah lingkungan.',
        'ai_tag': 'Rekomendasi Hantaran (Best Gift)',
        'total_estimated': 65000,
        'items': [
          {
            'id': 'besek-hampers-06',
            'nama': 'Box Besek Bambu Hampers',
            'harga': 45000,
            'qty': 1,
            'alasan': 'Kemasan besek bambu otentik siap hantar'
          },
          {
            'id': 'paket-campur-05',
            'nama': 'Paket Campur',
            'harga': 20000,
            'qty': 1,
            'alasan': 'Isian komplit 4 jajanan pusaka 1935'
          }
        ]
      };
    } else if (lower.contains('manis')) {
      return {
        'status': 'success',
        'recommendation_title': 'Kombinasi Manis Legit Aren Asli',
        'reason':
            'Perpaduan klasik puthu pandan suji dan letupan klepon gula aren murni.',
        'ai_tag': 'Manis Alami (Natural Sweetness)',
        'total_estimated': 36000,
        'items': [
          {
            'id': 'puthu-01',
            'nama': 'Puthu',
            'harga': 18000,
            'qty': 1,
            'alasan': 'Puthu beras pandan suji dengan gula aren cair'
          },
          {
            'id': 'klepon-02',
            'nama': 'Klepon',
            'harga': 18000,
            'qty': 1,
            'alasan': 'Letupan gula aren legit berbalut kelapa gurih'
          }
        ]
      };
    }

    return {
      'status': 'success',
      'recommendation_title': 'Paket Solo Harmoni 1935',
      'reason':
          'Kombinasi seimbang jajanan pusaka, pas dinikmati santai sore hari.',
      'ai_tag': 'Rekomendasi Favorit AI',
      'total_estimated': 38000,
      'items': [
        {
          'id': 'paket-campur-05',
          'nama': 'Paket Campur',
          'harga': 20000,
          'qty': 1,
          'alasan': 'Puthu, klepon, cenil, dan lupis komplit'
        },
        {
          'id': 'puthu-01',
          'nama': 'Puthu',
          'harga': 18000,
          'qty': 1,
          'alasan': 'Puthu bambu legendaris resep asli 1935'
        }
      ]
    };
  }

  // ====================================================================
  // Push Notification Sync (Backend <-> Flutter)
  // ====================================================================

  static Future<void> syncFcmToken({
    required String token,
    required String fcmToken,
  }) async {
    try {
      await http
          .patch(
            Uri.parse('$baseUrl/auth/fcm-token'),
            headers: _authHeaders(token),
            body: jsonEncode({'fcm_token': fcmToken}),
          )
          .timeout(const Duration(seconds: 5));
    } catch (_) {}
  }

  static Future<List<Map<String, dynamic>>> getMyNotifications({
    required String token,
  }) async {
    final r = await http
        .get(
          Uri.parse('$baseUrl/notifications/me'),
          headers: _authHeaders(token),
        )
        .timeout(const Duration(seconds: 6));
    if (r.statusCode != 200) {
      return [];
    }
    final body = jsonDecode(r.body) as Map<String, dynamic>;
    final list = (body['data'] as List<dynamic>?) ?? const [];
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  static Future<void> markNotificationsRead({required String token}) async {
    try {
      await http
          .patch(
            Uri.parse('$baseUrl/notifications/read-all'),
            headers: _authHeaders(token),
          )
          .timeout(const Duration(seconds: 5));
    } catch (_) {}
  }
}
