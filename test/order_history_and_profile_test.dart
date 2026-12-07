import 'package:flutter_test/flutter_test.dart';
import 'package:puthu_lanang_flutter/features/orders/data/models/order_model.dart';
import 'package:puthu_lanang_flutter/features/orders/domain/repositories/orders_repository.dart';
import 'package:puthu_lanang_flutter/features/orders/domain/usecases/process_digital_payment.dart';
import 'package:puthu_lanang_flutter/features/orders/presentation/viewmodels/orders_view_model.dart';
import 'package:puthu_lanang_flutter/features/profile/domain/entities/user_profile.dart';
import 'package:puthu_lanang_flutter/views/midtrans_payment_webview.dart';

class _StubOrdersRepository implements OrdersRepository {
  @override
  Future<void> completeOrder({
    required String orderId,
    required int userId,
    required String token,
  }) async {}

  @override
  Future<Map<String, dynamic>> createPaymentOrder({
    required int userId,
    required String token,
    required String pickupTime,
    required String pickupDate,
    required List<Map<String, dynamic>> items,
    required int total,
    required String notes,
    required String paymentMethod,
  }) async =>
      const {};

  @override
  Future<Map<String, dynamic>> getInvoice(String orderId) async => const {};

  @override
  Future<List<Map<String, dynamic>>> getOrders({
    required int userId,
    required String token,
  }) async =>
      const [];
}

void main() {
  group('OrderModel (Backend MySQL Contract)', () {
    test('parses GET /api/orders row and serializes back to JSON', () {
      final order = OrderModel.fromJson({
        'id': 'ORD-77',
        'order_id': 'ORD-77',
        'qr_code_token': 'PL-2026-55110',
        'antrean': 64,
        'status': 'Sedang Dikukus',
        'total': 54000,
        'payment_method': 'qris',
        'payment_status': 'pending',
        'summary_items': '2x Puthu Bambu, 1x Klepon',
        'pickup_date': '2026-12-06',
        'pickup_time': '18:00 - 18:30 WIB',
        'notes': 'Pisahkan kelapa',
      });

      expect(order.id, 'ORD-77');
      expect(order.antrean, 64);
      expect(order.qrCodeToken, 'PL-2026-55110');
      expect(order.isActive, isTrue);
      expect(order.isCompleted, isFalse);

      final map = order.toJson();
      expect(map['order_id'], 'ORD-77');
      expect(map['antrean'], 64);
      expect(map['qr_code_token'], 'PL-2026-55110');
    });
  });

  group('OrdersViewModel (Filter, Search & Metrics)', () {
    final sampleOrders = <Map<String, dynamic>>[
      {
        'id': 'ORD-101',
        'status': 'Sedang Dikukus',
        'total': 36000,
        'summary_items': '2x Puthu Bambu',
        'payment_method': 'cash',
      },
      {
        'id': 'ORD-102',
        'status': 'Selesai',
        'total': 50000,
        'summary_items': '1x Paket Tampah Mini',
        'payment_method': 'qris',
      },
      {
        'id': 'ORD-103',
        'status': 'Dibatalkan',
        'total': 18000,
        'summary_items': '1x Cenil Pelangi',
        'payment_method': 'transfer',
      },
    ];

    test('filters by status and search query accurately', () {
      final vm = OrdersViewModel(
        processDigitalPayment: ProcessDigitalPayment(_StubOrdersRepository()),
      );

      expect(vm.countActive(sampleOrders), 1);
      expect(vm.countCompleted(sampleOrders), 1);
      expect(vm.totalSpent(sampleOrders), 86000);

      vm.setStatusFilter(OrderStatusFilter.selesai);
      expect(vm.filterOrders(sampleOrders).length, 1);
      expect(vm.filterOrders(sampleOrders).first['id'], 'ORD-102');

      vm.setStatusFilter(OrderStatusFilter.semua);
      vm.setSearchQuery('puthu');
      expect(vm.filterOrders(sampleOrders).length, 1);
      expect(vm.filterOrders(sampleOrders).first['id'], 'ORD-101');

      vm.clearFilters();
      expect(vm.filterOrders(sampleOrders).length, 3);
    });
  });

  group('UserProfile Entity', () {
    test('derives initials properly for single and multi-word names', () {
      const p1 = UserProfile(
        userId: 5,
        name: 'Muhammad Rendy Ramadhani',
        phone: '081234567890',
        hasActiveJwt: true,
      );
      expect(p1.initials, 'MR');

      const p2 = UserProfile(
        userId: 6,
        name: 'Rendy',
        phone: '081234567890',
      );
      expect(p2.initials, 'R');
    });
  });

  group('MidtransPaymentWebView Callback Detection', () {
    test('detects settlement, finish path, and custom scheme callbacks', () {
      expect(
        MidtransPaymentWebView.isFinishCallbackUrl(
          'https://example.com/?order_id=ORD-55&status_code=200&transaction_status=settlement',
        ),
        isTrue,
      );
      expect(
        MidtransPaymentWebView.isFinishCallbackUrl(
          'https://puthulanangbackend-production.up.railway.app/payment/finish?order_id=ORD-55',
        ),
        isTrue,
      );
      expect(
        MidtransPaymentWebView.isFinishCallbackUrl(
          'puthulanang://payment/finish',
        ),
        isTrue,
      );
    });

    test('does not falsely close on active Midtrans Snap checkout URL', () {
      expect(
        MidtransPaymentWebView.isFinishCallbackUrl(
          'https://app.sandbox.midtrans.com/snap/v4/redirection/abc-123-def',
        ),
        isFalse,
      );
    });
  });
}
