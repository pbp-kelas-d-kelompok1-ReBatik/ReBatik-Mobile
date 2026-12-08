import 'dropoff_point.dart';

// Metode penerimaan, sama dengan `Order.DeliveryMethod` di backend.
class DeliveryMethod {
  DeliveryMethod._();
  static const dropOff = 'DROP_OFF';
  static const courier = 'KURIR';
}

// Status pesanan, sama dengan `Order.Status` di backend.
class OrderStatus {
  OrderStatus._();
  static const pending = 'PENDING';
  static const processing = 'PROCESSING';
  static const ready = 'READY';
  static const completed = 'COMPLETED';
  static const cancelled = 'CANCELLED';
}

// Pesanan dari endpoint `/api/v1/marketplace/orders/`.
class MarketplaceOrder {
  final String id; // UUID
  final String referenceCode; // contoh: MP-1A2B3C4D
  final int productId;
  final String productName;
  final String? productImageUrl;
  final int unitPrice;
  final int quantity;
  final int subtotalPrice;
  final int discountAmount;
  final int totalPrice;
  final String? voucherCode;
  final String deliveryMethod;
  final String deliveryMethodDisplay;
  final DropOffPoint? dropoffPoint;
  final String address;
  final String whatsapp;
  final String notes;
  final String status;
  final String statusDisplay;
  final bool canCancel;
  final List<OrderStatusChange> statusHistory;
  final DateTime createdAt;

  const MarketplaceOrder({
    required this.id,
    required this.referenceCode,
    required this.productId,
    required this.productName,
    required this.productImageUrl,
    required this.unitPrice,
    required this.quantity,
    required this.subtotalPrice,
    required this.discountAmount,
    required this.totalPrice,
    required this.voucherCode,
    required this.deliveryMethod,
    required this.deliveryMethodDisplay,
    required this.dropoffPoint,
    required this.address,
    required this.whatsapp,
    required this.notes,
    required this.status,
    required this.statusDisplay,
    required this.canCancel,
    required this.statusHistory,
    required this.createdAt,
  });

  factory MarketplaceOrder.fromJson(Map<String, dynamic> json) =>
      MarketplaceOrder(
        id: json['id'] as String,
        referenceCode: json['reference_code'] as String,
        productId: json['product'] as int,
        productName: json['product_name'] as String,
        productImageUrl: _nonEmpty(json['product_image_url'] as String?),
        unitPrice: json['unit_price'] as int,
        quantity: json['quantity'] as int,
        subtotalPrice: json['subtotal_price'] as int,
        discountAmount: json['discount_amount'] as int? ?? 0,
        totalPrice: json['total_price'] as int,
        voucherCode: _nonEmpty(json['voucher_code'] as String?),
        deliveryMethod: json['delivery_method'] as String,
        deliveryMethodDisplay: json['delivery_method_display'] as String? ?? '',
        dropoffPoint: json['dropoff_point'] == null
            ? null
            : DropOffPoint.fromJson(
                json['dropoff_point'] as Map<String, dynamic>,
              ),
        address: json['address'] as String? ?? '',
        whatsapp: json['whatsapp'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
        status: json['status'] as String,
        statusDisplay: json['status_display'] as String? ?? '',
        canCancel: json['can_cancel'] as bool? ?? false,
        statusHistory: [
          for (final item in (json['status_history'] as List? ?? const []))
            OrderStatusChange.fromJson(item as Map<String, dynamic>),
        ],
        createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
      );

  bool get isDropOff => deliveryMethod == DeliveryMethod.dropOff;
  bool get isCancelled => status == OrderStatus.cancelled;
  bool get isCompleted => status == OrderStatus.completed;

  // Masih berjalan: belum selesai dan belum dibatalkan.
  bool get isOngoing => !isCancelled && !isCompleted;

  static String? _nonEmpty(String? value) =>
      (value == null || value.trim().isEmpty) ? null : value.trim();
}

// Satu baris riwayat status pesanan.
class OrderStatusChange {
  final String toStatus;
  final String toStatusDisplay;
  final DateTime changedAt;

  const OrderStatusChange({
    required this.toStatus,
    required this.toStatusDisplay,
    required this.changedAt,
  });

  factory OrderStatusChange.fromJson(Map<String, dynamic> json) =>
      OrderStatusChange(
        toStatus: json['to_status'] as String,
        toStatusDisplay: json['to_status_display'] as String? ?? '',
        changedAt: DateTime.parse(json['changed_at'] as String).toLocal(),
      );
}
