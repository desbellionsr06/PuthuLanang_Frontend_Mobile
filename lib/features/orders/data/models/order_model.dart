import '../../domain/entities/order_entity.dart';

/// Data Model mapper (JSON <-> OrderEntity) untuk fitur Orders.
class OrderModel extends OrderEntity {
  const OrderModel({
    required super.id,
    required super.status,
    required super.total,
    required super.summaryItems,
    required super.pickupDate,
    required super.pickupTime,
    super.notes,
    super.paymentMethod,
    super.paymentStatus,
    super.antrean,
    super.qrCodeToken,
    super.estimatedMinutes,
    super.estimatedReadyAt,
    super.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: '${json['order_id'] ?? json['id'] ?? ''}',
      status: json['status']?.toString() ?? 'Sedang Dikukus',
      total: int.tryParse('${json['total'] ?? json['total_harga'] ?? 0}') ?? 0,
      summaryItems:
          json['summary_items']?.toString() ?? 'Pesanan Puthu Lanang',
      pickupDate: json['pickup_date']?.toString() ?? '',
      pickupTime: json['pickup_time']?.toString() ?? '',
      notes: json['notes']?.toString() ?? '',
      paymentMethod: json['payment_method']?.toString() ?? 'cash',
      paymentStatus: json['payment_status']?.toString() ?? 'pending',
      antrean: int.tryParse('${json['antrean']}'),
      qrCodeToken: (json['qr_code_token'] ?? json['qr_token'])?.toString(),
      estimatedMinutes: int.tryParse('${json['estimated_minutes']}'),
      estimatedReadyAt: json['estimated_ready_at']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': id,
      'status': status,
      'total': total,
      'summary_items': summaryItems,
      'pickup_date': pickupDate,
      'pickup_time': pickupTime,
      'notes': notes,
      'payment_method': paymentMethod,
      'payment_status': paymentStatus,
      if (antrean != null) 'antrean': antrean,
      if (qrCodeToken != null) 'qr_code_token': qrCodeToken,
      if (estimatedMinutes != null) 'estimated_minutes': estimatedMinutes,
      if (estimatedReadyAt != null) 'estimated_ready_at': estimatedReadyAt,
      if (createdAt != null) 'created_at': createdAt,
    };
  }
}
