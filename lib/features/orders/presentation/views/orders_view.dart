import 'package:flutter/material.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../state/app_state.dart';
import '../../../../views/midtrans_payment_webview.dart';
import '../../../../widgets/animated_press_wrapper.dart';
import '../../../../widgets/app_card.dart';
import '../../../../widgets/entrance_motion.dart';
import '../../../checkout/presentation/views/takeaway_view.dart';
import '../viewmodels/orders_view_model.dart';

/// Halaman Riwayat Transaksi (MVVM View).
class OrdersView extends StatefulWidget {
  final AppState state;
  final OrdersViewModel? viewModel;

  const OrdersView({
    super.key,
    required this.state,
    this.viewModel,
  });

  @override
  State<OrdersView> createState() => _OrdersViewState();
}

class _OrdersViewState extends State<OrdersView> {
  late final OrdersViewModel _viewModel;
  late final bool _ownsViewModel;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? getIt<OrdersViewModel>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.refreshOrderHistory(widget.state);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  String _formatDateTime(dynamic raw) {
    final date = DateTime.tryParse('$raw')?.toLocal();
    if (date == null) return '';
    return '${_two(date.day)}/${_two(date.month)}/${date.year} ${_two(date.hour)}:${_two(date.minute)}';
  }

  String _formatPickupDate(dynamic raw) {
    final date = DateTime.tryParse('$raw');
    if (date == null) return '$raw';
    return '${_two(date.day)}/${_two(date.month)}/${date.year}';
  }

  (String, Color) _statusStyle(dynamic raw) {
    final status = (raw?.toString().trim().isNotEmpty ?? false)
        ? raw.toString().trim()
        : 'Sedang Dikukus';
    switch (status.toLowerCase()) {
      case 'selesai':
        return ('Selesai', green);
      case 'sedang dikukus':
      case 'diproses':
      case 'processing':
        return ('Sedang Dikukus', gold);
      case 'dibatalkan':
      case 'cancelled':
        return ('Dibatalkan', Colors.redAccent);
      default:
        return (status, muted);
    }
  }

  Widget _buildStatusBadge(dynamic rawStatus) {
    final (label, color) = _statusStyle(rawStatus);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style:
            TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: brown,
          appBar: AppBar(
            title: const Text(
              'Riwayat Transaksi',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
            backgroundColor: brown,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: _viewModel.isLoading
                ? const Center(
                    key: ValueKey('orders-loading'),
                    child: CircularProgressIndicator(color: gold),
                  )
                : RefreshIndicator(
                    key: const ValueKey('orders-loaded'),
                    color: gold,
                    backgroundColor: brown2,
                    onRefresh: () =>
                        _viewModel.refreshOrderHistory(widget.state),
                    child: _buildList(),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildList() {
    final allOrders = widget.state.orderHistory;
    final orders = _viewModel.filterOrders(allOrders);
    final activeCount = _viewModel.countActive(allOrders);
    final completedCount = _viewModel.countCompleted(allOrders);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        // Ringkasan Statistik Riwayat Pesanan
        Row(
          children: [
            _buildSummaryPill('Aktif', '$activeCount', gold),
            const SizedBox(width: 8),
            _buildSummaryPill('Selesai', '$completedCount', green),
            const SizedBox(width: 8),
            _buildSummaryPill('Total', '${allOrders.length}', cream),
          ],
        ),
        const SizedBox(height: 12),

        // Kolom Pencarian Pesanan
        TextField(
          controller: _searchController,
          onChanged: _viewModel.setSearchQuery,
          style: const TextStyle(color: cream, fontSize: 12),
          decoration: InputDecoration(
            hintText: 'Cari ID pesanan (ORD-...), menu, atau status...',
            hintStyle: const TextStyle(color: muted, fontSize: 12),
            prefixIcon:
                const Icon(Icons.search_rounded, color: muted, size: 18),
            suffixIcon: _viewModel.searchQuery.isNotEmpty
                ? IconButton(
                    icon:
                        const Icon(Icons.close_rounded, color: muted, size: 16),
                    onPressed: () {
                      _searchController.clear();
                      _viewModel.setSearchQuery('');
                    },
                  )
                : null,
            filled: true,
            fillColor: brown2,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: gold),
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Filter Status Pesanan
        SizedBox(
          height: 34,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: OrderStatusFilter.values.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, idx) {
              final f = OrderStatusFilter.values[idx];
              final selected = _viewModel.statusFilter == f;
              return ChoiceChip(
                label: Text(f.label),
                selected: selected,
                selectedColor: green,
                backgroundColor: brown2,
                side: BorderSide(color: selected ? green : border),
                labelStyle: TextStyle(
                  color: selected ? Colors.white : muted,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
                onSelected: (_) => _viewModel.setStatusFilter(f),
              );
            },
          ),
        ),
        const SizedBox(height: 12),

        if (_viewModel.errorMessage != null)
          _buildNotice(_viewModel.errorMessage!),
        if (orders.isEmpty)
          _buildEmpty(
            isFiltered: allOrders.isNotEmpty &&
                (_viewModel.statusFilter != OrderStatusFilter.semua ||
                    _viewModel.searchQuery.trim().isNotEmpty),
          )
        else
          for (var i = 0; i < orders.length; i++) ...[
            EntranceMotion(
              index: i,
              child: _buildOrderCard(orders[i]),
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }

  Widget _buildSummaryPill(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: brown2,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(color: muted, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildNotice(String message) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.redAccent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off, color: Colors.redAccent, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message,
                style: const TextStyle(color: Colors.redAccent, fontSize: 11)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty({bool isFiltered = false}) {
    return Padding(
      padding: const EdgeInsets.only(top: 64),
      child: Column(
        children: [
          Icon(
            isFiltered ? Icons.filter_alt_off_rounded : Icons.history,
            color: muted,
            size: 48,
          ),
          const SizedBox(height: 12),
          Text(
            isFiltered
                ? 'Tidak ada pesanan sesuai filter/pencarian.'
                : 'Belum ada transaksi tersimpan.',
            style: const TextStyle(
                color: cream, fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 6),
          Text(
            isFiltered
                ? 'Ubah kata kunci pencarian atau reset filter untuk melihat seluruh riwayat pesanan.'
                : 'Pesanan jajanan tradisional Puthu Lanang yang telah dibuat akan muncul di sini.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: muted, fontSize: 12, height: 1.4),
          ),
          if (isFiltered) ...[
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () {
                _searchController.clear();
                _viewModel.clearFilters();
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: gold,
                side: const BorderSide(color: gold),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Reset Filter', style: TextStyle(fontSize: 12)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    final summary =
        (order['summary_items']?.toString().trim().isNotEmpty ?? false)
            ? order['summary_items'].toString()
            : 'Pesanan Puthu Lanang';
    final total = int.tryParse('${order['total']}') ?? 0;
    final notes = order['notes']?.toString() ?? '';

    final rawStatus = (order['status'] ?? '').toString().toLowerCase();
    final isProcessing = rawStatus == 'diproses' ||
        rawStatus == 'processing' ||
        rawStatus == 'sedang dikukus';
    final estMinutes = order['estimated_minutes'];
    final estReadyAt = order['estimated_ready_at']?.toString();
    final antrean = order['antrean'];
    final paymentMethod =
        (order['payment_method'] ?? 'cash').toString().toUpperCase();
    final paymentStatus = (order['payment_status'] ?? 'pending').toString();
    final snapRedirectUrl = (order['snap_redirect_url'] ?? order['payment_url'])
            ?.toString()
            .trim() ??
        '';
    final canResumeMidtrans = paymentMethod != 'CASH' &&
        (rawStatus == 'menunggu pembayaran' ||
            paymentStatus.toLowerCase() == 'pending') &&
        snapRedirectUrl.isNotEmpty;
    final orderId = '${order['order_id'] ?? order['id'] ?? ''}';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            label: 'Pesanan $orderId',
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pesanan',
                        style: TextStyle(color: muted, fontSize: 9),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        orderId,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: gold,
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                if (antrean != null) ...[
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(
                      color: gold.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Antrean #$antrean',
                      style: const TextStyle(
                          color: gold,
                          fontSize: 10,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                _buildStatusBadge(order['status']),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text(_formatDateTime(order['created_at']),
              style: const TextStyle(color: muted, fontSize: 11)),
          if (isProcessing) ...[
            Container(
              margin: const EdgeInsets.only(top: 8, bottom: 4),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: gold.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: gold.withValues(alpha: 0.5)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.soup_kitchen_rounded, color: gold, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pesanan sedang dikukus • Estimasi siap ±${estMinutes ?? 15} menit',
                          style: const TextStyle(
                              color: gold,
                              fontWeight: FontWeight.bold,
                              fontSize: 11),
                        ),
                        if (estReadyAt != null && estReadyAt.isNotEmpty) ...[
                          const SizedBox(height: 1),
                          Text(
                            'Estimasi jam siap: $estReadyAt',
                            style: const TextStyle(color: cream, fontSize: 10),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Text(summary,
              style: const TextStyle(
                  color: cream, fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 6),
          Text(
            'Ambil: ${_formatPickupDate(order['pickup_date'])} • ${order['pickup_time']}',
            style: const TextStyle(color: muted, fontSize: 11),
          ),
          const SizedBox(height: 4),
          Text(
            'Pembayaran: $paymentMethod ($paymentStatus)',
            style: const TextStyle(color: muted, fontSize: 10.5),
          ),
          if (notes.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text('Catatan: $notes',
                style: const TextStyle(color: muted, fontSize: 11)),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(color: border, height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total', style: TextStyle(color: muted, fontSize: 12)),
              Text(
                rupiah(total),
                style: const TextStyle(
                    color: gold, fontWeight: FontWeight.w900, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (canResumeMidtrans) ...[
            SizedBox(
              width: double.infinity,
              child: AnimatedPressWrapper(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final finished = await MidtransPaymentWebView.open(
                      context,
                      paymentUrl: snapRedirectUrl,
                      orderId: orderId,
                    );
                    if (!mounted) return;
                    await _viewModel.refreshOrderHistory(widget.state);
                    if (!mounted) return;
                    if (finished) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'Pembayaran Midtrans selesai. Status pesanan diperbarui!'),
                          backgroundColor: green,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.payment_rounded, size: 16),
                  label: const Text(
                    'Lanjut ke Pembayaran Midtrans',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: gold,
                    foregroundColor: brown,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _viewModel.isLoadingInvoice || orderId.isEmpty
                      ? null
                      : () async {
                          final ok = await _viewModel.openOrderTicket(
                              widget.state, orderId);
                          if (!mounted) return;
                          if (ok) {
                            Navigator.pop(context);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content:
                                    Text('Detail E-Tiket tidak ditemukan.'),
                                backgroundColor: Colors.redAccent,
                              ),
                            );
                          }
                        },
                  icon: const Icon(Icons.qr_code_2_rounded, size: 16),
                  label: const Text('E-Tiket',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: gold,
                    side: BorderSide(color: gold.withValues(alpha: 0.6)),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AnimatedPressWrapper(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      widget.state.reorderFromMap(order);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TakeawayView(state: widget.state),
                        ),
                      );
                    },
                    icon: const Icon(Icons.replay_rounded, size: 16),
                    label: const Text('Pesan Lagi',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
