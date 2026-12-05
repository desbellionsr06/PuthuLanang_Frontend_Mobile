/// Entity murni untuk profil pengguna yang tersinkronisasi dengan database.
class UserProfile {
  final int userId;
  final String name;
  final String phone;
  final String role;
  final bool isVip;
  final bool hasActiveJwt;
  final int activeOrdersCount;
  final int completedOrdersCount;

  const UserProfile({
    required this.userId,
    required this.name,
    required this.phone,
    this.role = 'customer',
    this.isVip = true,
    this.hasActiveJwt = false,
    this.activeOrdersCount = 0,
    this.completedOrdersCount = 0,
  });

  /// Mengambil inisial maksimal 2 huruf untuk avatar profil.
  String get initials {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'P';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

/// Entity murni untuk notifikasi gerai.
class AppNotification {
  final int id;
  final String title;
  final String body;
  final bool isRead;
  final String? createdAt;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.isRead,
    this.createdAt,
  });
}
