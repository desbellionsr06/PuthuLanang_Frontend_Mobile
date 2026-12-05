import 'package:flutter/foundation.dart';
import '../../../../services/api_service.dart' show SessionExpiredException;
import '../../../../state/app_state.dart';
import '../../domain/usecases/get_notifications.dart';
import '../../domain/usecases/mark_notifications_read.dart';

/// ViewModel (MVVM + ChangeNotifier) untuk fitur Profil, Sinkronisasi User & Notifikasi.
class ProfileViewModel extends ChangeNotifier {
  final GetNotifications _getNotifications;
  final MarkNotificationsRead _markNotificationsRead;

  ProfileViewModel({
    required GetNotifications getNotifications,
    required MarkNotificationsRead markNotificationsRead,
  })  : _getNotifications = getNotifications,
        _markNotificationsRead = markNotificationsRead;

  bool _isVip = true;
  bool _isRefreshing = false;
  bool _isSyncingProfile = false;
  String? _errorMessage;
  String? _syncMessage;

  bool get isVip => _isVip;
  bool get isRefreshing => _isRefreshing;
  bool get isSyncingProfile => _isSyncingProfile;
  String? get errorMessage => _errorMessage;
  String? get syncMessage => _syncMessage;

  void activateVip() {
    _isVip = true;
    notifyListeners();
  }

  /// Menyinkronkan data profil user, riwayat pesanan, dan notifikasi dari server MySQL.
  Future<bool> syncAccountData(AppState appState) async {
    _isSyncingProfile = true;
    _errorMessage = null;
    _syncMessage = null;
    notifyListeners();

    try {
      await appState.syncProfileFromServer();
      await appState.loadOrderHistory();
      await appState.refreshNotifications();
      _syncMessage = 'Profil & riwayat pesanan tersinkronisasi dengan database.';
      return true;
    } on SessionExpiredException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Gagal menyinkronkan data akun dari server.';
      return false;
    } finally {
      _isSyncingProfile = false;
      notifyListeners();
    }
  }

  Future<void> syncAndReadNotifications(AppState appState) async {
    final jwt = appState.jwtToken;
    if (jwt == null || jwt.isEmpty) return;

    _isRefreshing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final rows = await _getNotifications.execute(token: jwt);
      await _markNotificationsRead.execute(token: jwt);
      appState.setNotificationsRead(rows);
    } catch (_) {
      _errorMessage = 'Gagal menyinkronkan notifikasi dari server.';
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }
}
