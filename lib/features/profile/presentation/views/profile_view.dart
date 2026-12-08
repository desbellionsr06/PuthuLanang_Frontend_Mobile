import 'package:flutter/material.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../state/app_state.dart';
import '../../../../widgets/animated_press_wrapper.dart';
import '../../../../widgets/app_card.dart';
import '../../../../widgets/entrance_motion.dart';
import '../../../ai_insight/presentation/views/ai_insight_view.dart';
import '../../../orders/presentation/views/orders_view.dart';
import '../viewmodels/profile_view_model.dart';
import 'notifications_view.dart';

class ProfileView extends StatefulWidget {
  final AppState state;
  final ProfileViewModel? viewModel;

  const ProfileView({
    super.key,
    required this.state,
    this.viewModel,
  });

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  late final ProfileViewModel _viewModel;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? getIt<ProfileViewModel>();
  }

  @override
  void dispose() {
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  void _showVipPaymentDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: brown2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Aktifkan / Perpanjang VIP Member',
          style: TextStyle(
              color: cream, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Nikmati prioritas antrean dan berbagai keuntungan eksklusif Puthu Lanang.\n\nBiaya Langganan: Rp 10.000',
          style: TextStyle(color: muted, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: muted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: green),
            onPressed: () {
              Navigator.pop(context);
              _viewModel.activateVip();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content:
                      Text('Pembayaran Rp 10.000 Berhasil! Status VIP Aktif.'),
                  backgroundColor: green,
                ),
              );
            },
            child: const Text('Bayar Rp 10.000',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showInfoDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: brown2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title,
            style: const TextStyle(
                color: cream, fontSize: 16, fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Text(content,
              style: const TextStyle(color: muted, fontSize: 13, height: 1.4)),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: green),
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _handleSyncAccount(BuildContext context) async {
    final ok = await _viewModel.syncAccountData(widget.state);
    if (!context.mounted) return;
    final msg = ok
        ? (_viewModel.syncMessage ?? 'Data akun berhasil disinkronkan.')
        : (_viewModel.errorMessage ?? 'Sinkronisasi gagal.');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: ok ? green : Colors.redAccent,
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: brown2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Keluar dari Akun?',
          style: TextStyle(
              color: cream, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Sesi JWT dan cache riwayat pesanan lokal akan dihapus dari perangkat ini.',
          style: TextStyle(color: muted, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: muted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              Navigator.pop(ctx);
              widget.state.logout();
            },
            child: const Text('Keluar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  int _countOrdersByStatus(bool Function(String status) matcher) {
    return widget.state.orderHistory.where((o) {
      final s = (o['status'] ?? '').toString().trim().toLowerCase();
      return matcher(s);
    }).length;
  }

  Widget _statBox(String label, int value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: brown,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: border),
        ),
        child: Column(
          children: [
            Text(
              '$value',
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(color: muted, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(IconData i, String s, VoidCallback onTap) {
    return AnimatedPressWrapper(
      pressedScale: 0.985,
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        child: Row(
          children: [
            Icon(i, color: gold, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                s,
                style: const TextStyle(
                  color: cream,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: muted, size: 18),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return ListenableBuilder(
      listenable: Listenable.merge([_viewModel, widget.state]),
      builder: (context, _) {
        final activeOrders = _countOrdersByStatus(
          (s) => s != 'selesai' && s != 'dibatalkan' && s != 'cancelled',
        );
        final completedOrders = _countOrdersByStatus((s) => s == 'selesai');
        final hasJwt =
            widget.state.jwtToken != null && widget.state.jwtToken!.isNotEmpty;
        final lastSync = widget.state.lastSyncedAt;
        final syncLabel = lastSync != null
            ? '${lastSync.hour.toString().padLeft(2, '0')}:${lastSync.minute.toString().padLeft(2, '0')} WIB'
            : 'Cache Lokal';

        return ListView(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 116 + bottomInset),
          children: [
            const EntranceMotion(
              index: 0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Profil Pelanggan',
                    style: TextStyle(
                      color: cream,
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    'Informasi akun & pengalaman Puthu Lanang.',
                    style: TextStyle(
                      color: muted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // KARTU PROFIL & VIP BUTTON
            EntranceMotion(
              index: 1,
              child: AppCard(
                child: Row(
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: green,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: gold.withValues(alpha: 0.55), width: 2),
                        boxShadow: [
                          BoxShadow(
                              color: green.withValues(alpha: 0.24),
                              blurRadius: 12,
                              offset: const Offset(0, 4)),
                        ],
                      ),
                      child: Text(
                        widget.state.userName.trim().isEmpty
                            ? 'P'
                            : widget.state.userName
                                .trim()
                                .split(RegExp(r'\s+'))
                                .take(2)
                                .map((word) => word.isEmpty ? '' : word[0])
                                .join()
                                .toUpperCase(),
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 18),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.state.userName.isEmpty
                                ? 'Pecinta Kuliner'
                                : widget.state.userName,
                            style: const TextStyle(
                              color: cream,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            widget.state.phone,
                            style: const TextStyle(
                              color: muted,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'ID #${widget.state.userId ?? '-'} • ${widget.state.userRole.toUpperCase()} • ${hasJwt ? 'JWT Aktif' : 'Sesi Lokal'}',
                            style: const TextStyle(
                              color: gold,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          AnimatedPressWrapper(
                            pressedScale: 0.95,
                            borderRadius: BorderRadius.circular(6),
                            onTap: () => _showVipPaymentDialog(context),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: _viewModel.isVip
                                    ? green.withValues(alpha: 0.2)
                                    : gold.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: (_viewModel.isVip ? green : gold)
                                      .withValues(alpha: 0.45),
                                ),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 200),
                                  child: Text(
                                    _viewModel.isVip
                                        ? '★ VIP Member (Aktif)'
                                        : '☆ Upgrade ke VIP Member (Rp 10.000)',
                                    key: ValueKey<bool>(_viewModel.isVip),
                                    maxLines: 1,
                                    style: TextStyle(
                                      color: _viewModel.isVip ? green : gold,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // RINGKASAN PESANAN & SINKRONISASI DATABASE
            EntranceMotion(
              index: 2,
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Aktivitas & Sinkronisasi Akun',
                          style: TextStyle(
                            color: cream,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Sinkron: $syncLabel',
                          style: const TextStyle(color: muted, fontSize: 10),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _statBox('Aktif', activeOrders, gold),
                        const SizedBox(width: 8),
                        _statBox('Selesai', completedOrders, green),
                        const SizedBox(width: 8),
                        _statBox(
                            'Total', widget.state.orderHistory.length, cream),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _viewModel.isSyncingProfile
                            ? null
                            : () => _handleSyncAccount(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: gold,
                          side: BorderSide(color: gold.withValues(alpha: 0.55)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        icon: _viewModel.isSyncingProfile
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: gold,
                                ),
                              )
                            : const Icon(Icons.sync_rounded, size: 16),
                        label: Text(
                          _viewModel.isSyncingProfile
                              ? 'Menyinkronkan dari Database...'
                              : 'Sinkronkan Profil & Order dari Database',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // AI SMART QUEUE ESTIMATOR -> AiInsightView (MVVM)
            EntranceMotion(
              index: 2,
              child: AnimatedPressWrapper(
                borderRadius: BorderRadius.circular(18),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AiInsightView(appState: widget.state),
                  ),
                ),
                child: const AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.auto_awesome, color: gold),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'AI Smart Queue & Menu Insight',
                              style: TextStyle(
                                  color: cream, fontWeight: FontWeight.bold),
                            ),
                          ),
                          Icon(Icons.chevron_right, color: gold, size: 18),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Cek prediksi antrean berbasis lokasi GPS & kurasi menu Gemini AI.',
                        style:
                            TextStyle(color: muted, fontSize: 11, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // MENU INTERAKTIF
            EntranceMotion(
              index: 3,
              child: AppCard(
                child: Column(
                  children: [
                    _row(
                      Icons.notifications_none,
                      'Notifikasi Gerai (${widget.state.unreadNotificationCount} baru)',
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              NotificationsView(state: widget.state),
                        ),
                      ),
                    ),
                    _row(
                      Icons.history,
                      'Riwayat Transaksi',
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OrdersView(state: widget.state),
                        ),
                      ),
                    ),
                    _row(
                      Icons.local_offer_outlined,
                      'Kupon Promo',
                      () => _showInfoDialog(
                        context,
                        'Kupon Promo Heritage 1935',
                        'Kode: PUTHUHEMAT10\n\nDiskon Spesial VIP Member\nPotongan Rp 10.000 dengan minimal transaksi Rp 50.000.',
                      ),
                    ),
                    _row(
                      Icons.shield_outlined,
                      'Ketentuan & Privasi',
                      () => _showInfoDialog(
                        context,
                        'Ketentuan & Privasi',
                        'Puthu Lanang Malang menjaga kerahasiaan data nomor WhatsApp dan transaksi Anda demi kenyamanan layanan pemesanan smart takeaway.',
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),

            // TOMBOL KELUAR
            EntranceMotion(
              index: 4,
              child: SizedBox(
                width: double.infinity,
                child: AnimatedPressWrapper(
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmLogout(context),
                    icon: const Icon(
                      Icons.logout,
                      color: Colors.redAccent,
                    ),
                    label: const Text(
                      'Keluar dari Akun',
                      style: TextStyle(
                        color: Colors.redAccent,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
