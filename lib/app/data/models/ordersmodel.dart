//
// String _toStr(dynamic v) => v?.toString() ?? '';
// int _toInt(dynamic v) => int.tryParse(_toStr(v)) ?? 0;
// double _toDouble(dynamic v) => double.tryParse(_toStr(v)) ?? 0.0;
// double? _toDoubleOrNull(dynamic v) =>
//     v == null ? null : double.tryParse(_toStr(v));
// bool _toBool(dynamic v) =>
//     v == true || v == 1 || _toStr(v) == '1' || _toStr(v) == 'true';
//
// final _tzRegex = RegExp(r'(Z|[+-]\d{2}:?\d{2})$');
//
// /// Parses server dates. If the string has no timezone ("2026-12-04 05:48:16")
// /// it is treated as UTC, then converted to the phone's local time.
// DateTime? _toDate(dynamic v) {
//   final s = _toStr(v).trim();
//   if (s.isEmpty) return null;
//   var iso = s.replaceFirst(' ', 'T');
//   if (!_tzRegex.hasMatch(iso)) iso = '${iso}Z';
//   return DateTime.tryParse(iso)?.toLocal();
// }
//
// /// Server flag if sent, otherwise true.
// /// The real conditions are checked in `canCancelNow`.
// bool _readCanCancel(Map<String, dynamic> json) {
//   for (final k in const [
//     'can_cancel',
//     'can_cancel_order',
//     'is_cancellable',
//     'cancellable',
//   ]) {
//     if (json.containsKey(k) && json[k] != null) return _toBool(json[k]);
//   }
//   return true;
// }
//
// // ---------------------------------------------------------------------------
// // item
// // ---------------------------------------------------------------------------
// class OrderItemModel {
//   final int productId;
//   final String productName;
//   final String image;
//   final String size;
//   final String color; // can be ""
//   final int quantity;
//   final double? listingPrice;
//   final double? sellingPrice;
//   final double? lineTotal;
//
//   const OrderItemModel({
//     required this.productId,
//     required this.productName,
//     required this.image,
//     required this.size,
//     required this.color,
//     required this.quantity,
//     this.listingPrice,
//     this.sellingPrice,
//     this.lineTotal,
//   });
//
//   bool get hasColor => color.trim().isNotEmpty;
//   bool get hasSize => size.trim().isNotEmpty;
//
//   factory OrderItemModel.fromJson(Map<String, dynamic> json) => OrderItemModel(
//     productId: _toInt(json['product_id']),
//     productName: _toStr(json['product_name']),
//     image: _toStr(json['image']),
//     size: _toStr(json['size']),
//     color: _toStr(json['color']),
//     quantity: _toInt(json['quantity']),
//     listingPrice: _toDoubleOrNull(json['listing_price']),
//     sellingPrice: _toDoubleOrNull(json['selling_price']),
//     lineTotal: _toDoubleOrNull(json['line_total']),
//   );
// }
//
// // ---------------------------------------------------------------------------
// // price details
// // ---------------------------------------------------------------------------
// class PriceDetails {
//   final double listing;
//   final double selling;
//   final double discount;
//   final double total;
//
//   const PriceDetails({
//     required this.listing,
//     required this.selling,
//     required this.discount,
//     required this.total,
//   });
//
//   static PriceDetails? fromJson(dynamic raw) {
//     if (raw is! Map) return null;
//     final j = Map<String, dynamic>.from(raw);
//     return PriceDetails(
//       listing: _toDouble(j['listing_price']),
//       selling: _toDouble(j['selling_price']),
//       discount: _toDouble(j['other_discount']),
//       total: _toDouble(j['total']),
//     );
//   }
// }
//
// // ---------------------------------------------------------------------------
// // shipping (delivery details)
// // ---------------------------------------------------------------------------
// class ShippingInfo {
//   final String name;
//   final String phone;
//   final String address;
//   final String city;
//   final String state;
//   final String pincode;
//   final String country;
//
//   const ShippingInfo({
//     required this.name,
//     required this.phone,
//     required this.address,
//     required this.city,
//     required this.state,
//     required this.pincode,
//     required this.country,
//   });
//
//   /// "dseter, kanhangad, kerala - 671531, India"
//   String get addressLine {
//     final parts = [address, city, state].where((e) => e.trim().isNotEmpty);
//     final base = parts.join(', ');
//     final pin = pincode.trim().isEmpty ? '' : ' - $pincode';
//     final c = country.trim().isEmpty ? '' : ', $country';
//     return '$base$pin$c';
//   }
//
//   static ShippingInfo? fromJson(dynamic raw) {
//     if (raw is! Map) return null;
//     final j = Map<String, dynamic>.from(raw);
//     return ShippingInfo(
//       name: _toStr(j['name']),
//       phone: _toStr(j['phone']),
//       address: _toStr(j['address']),
//       city: _toStr(j['city']),
//       state: _toStr(j['state']),
//       pincode: _toStr(j['pincode']),
//       country: _toStr(j['country']),
//     );
//   }
// }
//
// // ---------------------------------------------------------------------------
// // timeline step
// // ---------------------------------------------------------------------------
// class TimelineStep {
//   final String key;
//   final String label;
//   final String description;
//   final bool done;
//   final DateTime? at;
//
//   const TimelineStep({
//     required this.key,
//     required this.label,
//     required this.description,
//     required this.done,
//     this.at,
//   });
//
//   factory TimelineStep.fromJson(Map<String, dynamic> j) => TimelineStep(
//     key: _toStr(j['key']),
//     label: _toStr(j['label']),
//     description: _toStr(j['description']),
//     done: _toBool(j['done']),
//     at: _toDate(j['at']),
//   );
// }
//
// // ---------------------------------------------------------------------------
// // order
// // ---------------------------------------------------------------------------
// class OrderModel {
//   final int orderId;
//   final String orderNumber;
//   final String orderDateRaw;
//   final DateTime? orderDate; // local time
//   final double totalPrice;
//   final String status;
//   final String shippingAddress;
//   final List<OrderItemModel> items;
//
//   // ---- new (all optional) ----
//   final String paymentMethod;
//   final String paymentStatus; // paid | failed | pending ...
//   final PriceDetails? priceDetails;
//   final ShippingInfo? shipping;
//   final bool canCancel;
//   final DateTime? cancelUntil;
//   final String cancelMessage;
//   final DateTime? cancelledAt;
//   final String cancelReason;
//   final String refundStatus;
//   final List<TimelineStep> timeline;
//
//   const OrderModel({
//     required this.orderId,
//     required this.orderNumber,
//     required this.orderDateRaw,
//     required this.orderDate,
//     required this.totalPrice,
//     required this.status,
//     required this.shippingAddress,
//     required this.items,
//     this.paymentMethod = '',
//     this.paymentStatus = '',
//     this.priceDetails,
//     this.shipping,
//     this.canCancel = false,
//     this.cancelUntil,
//     this.cancelMessage = '',
//     this.cancelledAt,
//     this.cancelReason = '',
//     this.refundStatus = '',
//     this.timeline = const [],
//   });
//
//   // ---- getters ----
//   String get statusLower => status.trim().toLowerCase();
//   bool get isCancelled => statusLower == 'cancelled';
//   bool get isDelivered => statusLower == 'delivered';
//   bool get isPaymentFailed => paymentStatus.trim().toLowerCase() == 'failed';
//
//   /// "processing" -> "Processing". A cancelled order whose payment failed
//   /// is shown as "Payment Failed".
//   String get statusLabel {
//     if (isCancelled && isPaymentFailed) return 'Payment Failed';
//     return statusLower.isEmpty
//         ? ''
//         : statusLower[0].toUpperCase() + statusLower.substring(1);
//   }
//
//   // ---- payment ----
//   String get paymentStatusLower => paymentStatus.trim().toLowerCase();
//   bool get isPaid => paymentStatusLower == 'paid';
//   bool get isPaymentPending => paymentStatusLower == 'pending';
//   bool get hasPaymentInfo =>
//       paymentStatusLower.isNotEmpty || paymentMethod.trim().isNotEmpty;
//
//   /// "paid" -> "Paid", "failed" -> "Failed" ...
//   String get paymentStatusLabel => paymentStatusLower.isEmpty
//       ? ''
//       : paymentStatusLower[0].toUpperCase() + paymentStatusLower.substring(1);
//
//   /// "cod" -> "Cash on Delivery", "online" -> "Online Payment", else as sent.
//   String get paymentMethodLabel {
//     final m = paymentMethod.trim();
//     switch (m.toLowerCase()) {
//       case '':
//         return '';
//       case 'cod':
//         return 'Cash on Delivery';
//       case 'online':
//       case 'razorpay':
//       case 'prepaid':
//         return 'Online Payment';
//       default:
//         return m[0].toUpperCase() + m.substring(1);
//     }
//   }
//
//   // ---- cancel ----
//   static const cancelWindow = Duration(days: 2);
//
//   /// Server value if sent, otherwise order date + 2 days.
//   DateTime? get cancelDeadline => cancelUntil ?? orderDate?.add(cancelWindow);
//
//   /// Same as backend canBeCancelled(): processing + paid + within 2 days.
//   bool get canCancelNow {
//     final deadline = cancelDeadline;
//     return canCancel &&
//         statusLower == 'processing' &&
//         isPaid &&
//         deadline != null &&
//         DateTime.now().isBefore(deadline);
//   }
//
//   bool get hasRefundInfo => refundStatus.trim().isNotEmpty;
//
//   /// Copy used after a successful cancel so the list updates instantly.
//   OrderModel copyWith({
//     String? status,
//     String? paymentStatus,
//     bool? canCancel,
//     DateTime? cancelledAt,
//     String? cancelReason,
//     String? refundStatus,
//     List<TimelineStep>? timeline,
//   }) =>
//       OrderModel(
//         orderId: orderId,
//         orderNumber: orderNumber,
//         orderDateRaw: orderDateRaw,
//         orderDate: orderDate,
//         totalPrice: totalPrice,
//         status: status ?? this.status,
//         shippingAddress: shippingAddress,
//         items: items,
//         paymentMethod: paymentMethod,
//         paymentStatus: paymentStatus ?? this.paymentStatus,
//         priceDetails: priceDetails,
//         shipping: shipping,
//         canCancel: canCancel ?? this.canCancel,
//         cancelUntil: cancelUntil,
//         cancelMessage: cancelMessage,
//         cancelledAt: cancelledAt ?? this.cancelledAt,
//         cancelReason: cancelReason ?? this.cancelReason,
//         refundStatus: refundStatus ?? this.refundStatus,
//         timeline: timeline ?? this.timeline,
//       );
//
//   OrderItemModel? get firstItem => items.isEmpty ? null : items.first;
//   int get itemCount => items.length;
//   int get totalQuantity => items.fold(0, (sum, i) => sum + i.quantity);
//
//   /// Server timeline if present, otherwise built from `status`
//   /// so the detail page works before the backend sends `timeline`.
//   List<TimelineStep> get effectiveTimeline {
//     if (timeline.isNotEmpty) return timeline;
//
//     if (isCancelled) {
//       return [
//         TimelineStep(
//             key: 'placed',
//             label: 'Order Placed',
//             description: 'We received your order.',
//             done: true,
//             at: orderDate),
//         TimelineStep(
//             key: 'cancelled',
//             label: 'Cancelled',
//             description: 'This order was cancelled.',
//             done: true,
//             at: cancelledAt),
//       ];
//     }
//
//     const order = ['placed', 'processing', 'shipped', 'delivered'];
//     final current = switch (statusLower) {
//       'shipped' => 2,
//       'delivered' => 3,
//       'pending' => 0,
//       _ => 1, // processing / confirmed
//     };
//     const labels = ['Order Placed', 'Processing', 'Shipped', 'Delivered'];
//     const desc = [
//       'We received your order.',
//       'Your order is being prepared.',
//       'Your order is on the way.',
//       'Your order has been delivered.',
//     ];
//     return List.generate(
//       4,
//           (i) => TimelineStep(
//         key: order[i],
//         label: labels[i],
//         description: desc[i],
//         done: i <= current,
//         at: i == 0 ? orderDate : null,
//       ),
//     );
//   }
//
//   factory OrderModel.fromJson(Map<String, dynamic> json) {
//     final rawItems = json['items'];
//     final rawTimeline = json['timeline'];
//     final dateRaw = _toStr(json['order_date']);
//
//     return OrderModel(
//       orderId: _toInt(json['order_id']),
//       orderNumber: _toStr(json['order_number']),
//       orderDateRaw: dateRaw,
//       orderDate: _toDate(dateRaw),
//       totalPrice: _toDouble(json['total_price']),
//       status: _toStr(json['status']),
//       shippingAddress: _toStr(json['shipping_address']),
//       items: rawItems is List
//           ? rawItems
//           .whereType<Map>()
//           .map((e) => OrderItemModel.fromJson(Map<String, dynamic>.from(e)))
//           .toList()
//           : <OrderItemModel>[],
//       paymentMethod: _toStr(json['payment_method']),
//       paymentStatus: _toStr(json['payment_status']),
//       priceDetails: PriceDetails.fromJson(json['price_details']),
//       shipping: ShippingInfo.fromJson(json['shipping']),
//       canCancel: _readCanCancel(json),
//       cancelUntil: _toDate(json['cancel_until']),
//       cancelMessage: _toStr(json['cancel_message']),
//       cancelledAt: _toDate(json['cancelled_at']),
//       cancelReason: _toStr(json['cancel_reason']),
//       refundStatus: _toStr(json['refund_status']),
//       timeline: rawTimeline is List
//           ? rawTimeline
//           .whereType<Map>()
//           .map((e) => TimelineStep.fromJson(Map<String, dynamic>.from(e)))
//           .toList()
//           : <TimelineStep>[],
//     );
//   }
// }
//
// // ---------------------------------------------------------------------------
// // list response
// // ---------------------------------------------------------------------------
// class OrdersResponse {
//   final String message;
//   final List<OrderModel> orders;
//
//   const OrdersResponse({required this.message, required this.orders});
//
//   bool get isEmpty => orders.isEmpty;
//
//   factory OrdersResponse.fromJson(Map<String, dynamic> json) {
//     final raw = json['data'];
//     return OrdersResponse(
//       message: _toStr(json['message']),
//       orders: raw is List
//           ? raw
//           .whereType<Map>()
//           .map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e)))
//           .toList()
//           : <OrderModel>[],
//     );
//   }
// }
//
// // ---------------------------------------------------------------------------
// // cancel response   POST /order/cancel
// // ---------------------------------------------------------------------------
// class OrderCancelResponse {
//   final bool success; // status == "1"
//   final String message;
//   final int orderId;
//   final String orderNumber;
//   final String status; // "cancelled"
//   final DateTime? cancelledAt; // local time
//
//   const OrderCancelResponse({
//     required this.success,
//     required this.message,
//     required this.orderId,
//     required this.orderNumber,
//     required this.status,
//     this.cancelledAt,
//   });
//
//   factory OrderCancelResponse.fromJson(Map<String, dynamic> json) {
//     final d = json['data'] is Map
//         ? Map<String, dynamic>.from(json['data'] as Map)
//         : <String, dynamic>{};
//     return OrderCancelResponse(
//       success: _toStr(json['status']) == '1',
//       message: _toStr(json['message']),
//       orderId: _toInt(d['order_id']),
//       orderNumber: _toStr(d['order_number']),
//       status: _toStr(d['status']),
//       cancelledAt: _toDate(d['cancelled_at']),
//     );
//   }
// }
String _toStr(dynamic v) => v?.toString() ?? '';
int _toInt(dynamic v) => int.tryParse(_toStr(v)) ?? 0;
double _toDouble(dynamic v) => double.tryParse(_toStr(v)) ?? 0.0;
double? _toDoubleOrNull(dynamic v) =>
    v == null ? null : double.tryParse(_toStr(v));
bool _toBool(dynamic v) =>
    v == true || v == 1 || _toStr(v) == '1' || _toStr(v) == 'true';

final _tzRegex = RegExp(r'(Z|[+-]\d{2}:?\d{2})$');

/// Parses server dates. If the string has no timezone ("2026-12-04 05:48:16")
/// it is treated as UTC, then converted to the phone's local time.
DateTime? _toDate(dynamic v) {
  final s = _toStr(v).trim();
  if (s.isEmpty) return null;
  var iso = s.replaceFirst(' ', 'T');
  if (!_tzRegex.hasMatch(iso)) iso = '${iso}Z';
  return DateTime.tryParse(iso)?.toLocal();
}

/// Server flag if sent, otherwise true.
/// The real conditions are checked in `canCancelNow`.
bool _readCanCancel(Map<String, dynamic> json) {
  for (final k in const [
    'can_cancel',
    'can_cancel_order',
    'is_cancellable',
    'cancellable',
  ]) {
    if (json.containsKey(k) && json[k] != null) return _toBool(json[k]);
  }
  return true;
}

// ---------------------------------------------------------------------------
// item
// ---------------------------------------------------------------------------
class OrderItemModel {
  final int productId;
  final String productName;
  final String image;
  final String size;
  final String color; // can be ""
  final int quantity;
  final double? listingPrice;
  final double? sellingPrice;
  final double? lineTotal;

  const OrderItemModel({
    required this.productId,
    required this.productName,
    required this.image,
    required this.size,
    required this.color,
    required this.quantity,
    this.listingPrice,
    this.sellingPrice,
    this.lineTotal,
  });

  bool get hasColor => color.trim().isNotEmpty;
  bool get hasSize => size.trim().isNotEmpty;

  factory OrderItemModel.fromJson(Map<String, dynamic> json) => OrderItemModel(
    productId: _toInt(json['product_id']),
    productName: _toStr(json['product_name']),
    image: _toStr(json['image']),
    size: _toStr(json['size']),
    color: _toStr(json['color']),
    quantity: _toInt(json['quantity']),
    listingPrice: _toDoubleOrNull(json['listing_price']),
    sellingPrice: _toDoubleOrNull(json['selling_price']),
    lineTotal: _toDoubleOrNull(json['line_total']),
  );
}

// ---------------------------------------------------------------------------
// price details
// ---------------------------------------------------------------------------
class PriceDetails {
  final double listing;
  final double selling;
  final double discount;
  final double total;

  const PriceDetails({
    required this.listing,
    required this.selling,
    required this.discount,
    required this.total,
  });

  static PriceDetails? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final j = Map<String, dynamic>.from(raw);
    return PriceDetails(
      listing: _toDouble(j['listing_price']),
      selling: _toDouble(j['selling_price']),
      discount: _toDouble(j['other_discount']),
      total: _toDouble(j['total']),
    );
  }
}

// ---------------------------------------------------------------------------
// shipping (delivery details)
// ---------------------------------------------------------------------------
class ShippingInfo {
  final String name;
  final String phone;
  final String address;
  final String city;
  final String state;
  final String pincode;
  final String country;

  const ShippingInfo({
    required this.name,
    required this.phone,
    required this.address,
    required this.city,
    required this.state,
    required this.pincode,
    required this.country,
  });

  /// "dseter, kanhangad, kerala - 671531, India"
  String get addressLine {
    final parts = [address, city, state].where((e) => e.trim().isNotEmpty);
    final base = parts.join(', ');
    final pin = pincode.trim().isEmpty ? '' : ' - $pincode';
    final c = country.trim().isEmpty ? '' : ', $country';
    return '$base$pin$c';
  }

  static ShippingInfo? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final j = Map<String, dynamic>.from(raw);
    return ShippingInfo(
      name: _toStr(j['name']),
      phone: _toStr(j['phone']),
      address: _toStr(j['address']),
      city: _toStr(j['city']),
      state: _toStr(j['state']),
      pincode: _toStr(j['pincode']),
      country: _toStr(j['country']),
    );
  }
}

// ---------------------------------------------------------------------------
// timeline step
// ---------------------------------------------------------------------------
class TimelineStep {
  final String key;
  final String label;
  final String description;
  final bool done;
  final DateTime? at;

  const TimelineStep({
    required this.key,
    required this.label,
    required this.description,
    required this.done,
    this.at,
  });

  factory TimelineStep.fromJson(Map<String, dynamic> j) => TimelineStep(
    key: _toStr(j['key']),
    label: _toStr(j['label']),
    description: _toStr(j['description']),
    done: _toBool(j['done']),
    at: _toDate(j['at']),
  );
}

// ---------------------------------------------------------------------------
// order
// ---------------------------------------------------------------------------
class OrderModel {
  final int orderId;
  final String orderNumber;
  final String orderDateRaw;
  final DateTime? orderDate; // local time
  final double totalPrice;
  final String status;
  final String shippingAddress;
  final List<OrderItemModel> items;

  // ---- new (all optional) ----
  final String paymentMethod;
  final String paymentStatus; // paid | failed | pending ...
  final PriceDetails? priceDetails;
  final ShippingInfo? shipping;
  final bool canCancel;
  final DateTime? cancelUntil;
  final String cancelMessage;
  final DateTime? cancelledAt;
  final String cancelReason;
  final String refundStatus;
  final List<TimelineStep> timeline;

  /// Signed invoice PDF link from the server. "" when there is no invoice.
  final String invoiceUrl;

  const OrderModel({
    required this.orderId,
    required this.orderNumber,
    required this.orderDateRaw,
    required this.orderDate,
    required this.totalPrice,
    required this.status,
    required this.shippingAddress,
    required this.items,
    this.paymentMethod = '',
    this.paymentStatus = '',
    this.priceDetails,
    this.shipping,
    this.canCancel = false,
    this.cancelUntil,
    this.cancelMessage = '',
    this.cancelledAt,
    this.cancelReason = '',
    this.refundStatus = '',
    this.timeline = const [],
    this.invoiceUrl = '',
  });

  // ---- getters ----
  String get statusLower => status.trim().toLowerCase();
  bool get isCancelled => statusLower == 'cancelled';
  bool get isDelivered => statusLower == 'delivered';
  bool get isPaymentFailed => paymentStatus.trim().toLowerCase() == 'failed';

  /// "processing" -> "Processing". A cancelled order whose payment failed
  /// is shown as "Payment Failed".
  String get statusLabel {
    if (isCancelled && isPaymentFailed) return 'Payment Failed';
    return statusLower.isEmpty
        ? ''
        : statusLower[0].toUpperCase() + statusLower.substring(1);
  }

  // ---- payment ----
  String get paymentStatusLower => paymentStatus.trim().toLowerCase();
  bool get isPaid => paymentStatusLower == 'paid';
  bool get isPaymentPending => paymentStatusLower == 'pending';
  bool get hasPaymentInfo =>
      paymentStatusLower.isNotEmpty || paymentMethod.trim().isNotEmpty;

  /// "paid" -> "Paid", "failed" -> "Failed" ...
  String get paymentStatusLabel => paymentStatusLower.isEmpty
      ? ''
      : paymentStatusLower[0].toUpperCase() + paymentStatusLower.substring(1);

  /// "cod" -> "Cash on Delivery", "online" -> "Online Payment", else as sent.
  String get paymentMethodLabel {
    final m = paymentMethod.trim();
    switch (m.toLowerCase()) {
      case '':
        return '';
      case 'cod':
        return 'Cash on Delivery';
      case 'online':
      case 'razorpay':
      case 'prepaid':
        return 'Online Payment';
      default:
        return m[0].toUpperCase() + m.substring(1);
    }
  }

  // ---- invoice ----
  /// True when the server sent a downloadable invoice link.
  bool get hasInvoice => invoiceUrl.trim().isNotEmpty;

  // ---- cancel ----
  static const cancelWindow = Duration(days: 2);

  /// Server value if sent, otherwise order date + 2 days.
  DateTime? get cancelDeadline => cancelUntil ?? orderDate?.add(cancelWindow);

  /// Same as backend canBeCancelled(): processing + paid + within 2 days.
  bool get canCancelNow {
    final deadline = cancelDeadline;
    return canCancel &&
        statusLower == 'processing' &&
        isPaid &&
        deadline != null &&
        DateTime.now().isBefore(deadline);
  }

  bool get hasRefundInfo => refundStatus.trim().isNotEmpty;

  /// Copy used after a successful cancel so the list updates instantly.
  OrderModel copyWith({
    String? status,
    String? paymentStatus,
    bool? canCancel,
    DateTime? cancelledAt,
    String? cancelReason,
    String? refundStatus,
    List<TimelineStep>? timeline,
  }) =>
      OrderModel(
        orderId: orderId,
        orderNumber: orderNumber,
        orderDateRaw: orderDateRaw,
        orderDate: orderDate,
        totalPrice: totalPrice,
        status: status ?? this.status,
        shippingAddress: shippingAddress,
        items: items,
        paymentMethod: paymentMethod,
        paymentStatus: paymentStatus ?? this.paymentStatus,
        priceDetails: priceDetails,
        shipping: shipping,
        canCancel: canCancel ?? this.canCancel,
        cancelUntil: cancelUntil,
        cancelMessage: cancelMessage,
        cancelledAt: cancelledAt ?? this.cancelledAt,
        cancelReason: cancelReason ?? this.cancelReason,
        refundStatus: refundStatus ?? this.refundStatus,
        timeline: timeline ?? this.timeline,
        invoiceUrl: invoiceUrl,
      );

  OrderItemModel? get firstItem => items.isEmpty ? null : items.first;
  int get itemCount => items.length;
  int get totalQuantity => items.fold(0, (sum, i) => sum + i.quantity);

  /// Server timeline if present, otherwise built from `status`
  /// so the detail page works before the backend sends `timeline`.
  List<TimelineStep> get effectiveTimeline {
    if (timeline.isNotEmpty) return timeline;

    if (isCancelled) {
      return [
        TimelineStep(
            key: 'placed',
            label: 'Order Placed',
            description: 'We received your order.',
            done: true,
            at: orderDate),
        TimelineStep(
            key: 'cancelled',
            label: 'Cancelled',
            description: 'This order was cancelled.',
            done: true,
            at: cancelledAt),
      ];
    }

    const order = ['placed', 'processing', 'shipped', 'delivered'];
    final current = switch (statusLower) {
      'shipped' => 2,
      'delivered' => 3,
      'pending' => 0,
      _ => 1, // processing / confirmed
    };
    const labels = ['Order Placed', 'Processing', 'Shipped', 'Delivered'];
    const desc = [
      'We received your order.',
      'Your order is being prepared.',
      'Your order is on the way.',
      'Your order has been delivered.',
    ];
    return List.generate(
      4,
          (i) => TimelineStep(
        key: order[i],
        label: labels[i],
        description: desc[i],
        done: i <= current,
        at: i == 0 ? orderDate : null,
      ),
    );
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final rawTimeline = json['timeline'];
    final dateRaw = _toStr(json['order_date']);

    return OrderModel(
      orderId: _toInt(json['order_id']),
      orderNumber: _toStr(json['order_number']),
      orderDateRaw: dateRaw,
      orderDate: _toDate(dateRaw),
      totalPrice: _toDouble(json['total_price']),
      status: _toStr(json['status']),
      shippingAddress: _toStr(json['shipping_address']),
      items: rawItems is List
          ? rawItems
          .whereType<Map>()
          .map((e) => OrderItemModel.fromJson(Map<String, dynamic>.from(e)))
          .toList()
          : <OrderItemModel>[],
      paymentMethod: _toStr(json['payment_method']),
      paymentStatus: _toStr(json['payment_status']),
      priceDetails: PriceDetails.fromJson(json['price_details']),
      shipping: ShippingInfo.fromJson(json['shipping']),
      canCancel: _readCanCancel(json),
      cancelUntil: _toDate(json['cancel_until']),
      cancelMessage: _toStr(json['cancel_message']),
      cancelledAt: _toDate(json['cancelled_at']),
      cancelReason: _toStr(json['cancel_reason']),
      refundStatus: _toStr(json['refund_status']),
      timeline: rawTimeline is List
          ? rawTimeline
          .whereType<Map>()
          .map((e) => TimelineStep.fromJson(Map<String, dynamic>.from(e)))
          .toList()
          : <TimelineStep>[],
      invoiceUrl: _toStr(json['invoice_url']),
    );
  }
}

// ---------------------------------------------------------------------------
// list response
// ---------------------------------------------------------------------------
class OrdersResponse {
  final String message;
  final List<OrderModel> orders;

  const OrdersResponse({required this.message, required this.orders});

  bool get isEmpty => orders.isEmpty;

  factory OrdersResponse.fromJson(Map<String, dynamic> json) {
    final raw = json['data'];
    return OrdersResponse(
      message: _toStr(json['message']),
      orders: raw is List
          ? raw
          .whereType<Map>()
          .map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e)))
          .toList()
          : <OrderModel>[],
    );
  }
}

// ---------------------------------------------------------------------------
// cancel response   POST /order/cancel
// ---------------------------------------------------------------------------
class OrderCancelResponse {
  final bool success; // status == "1"
  final String message;
  final int orderId;
  final String orderNumber;
  final String status; // "cancelled"
  final DateTime? cancelledAt; // local time

  const OrderCancelResponse({
    required this.success,
    required this.message,
    required this.orderId,
    required this.orderNumber,
    required this.status,
    this.cancelledAt,
  });

  factory OrderCancelResponse.fromJson(Map<String, dynamic> json) {
    final d = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : <String, dynamic>{};
    return OrderCancelResponse(
      success: _toStr(json['status']) == '1',
      message: _toStr(json['message']),
      orderId: _toInt(d['order_id']),
      orderNumber: _toStr(d['order_number']),
      status: _toStr(d['status']),
      cancelledAt: _toDate(d['cancelled_at']),
    );
  }
}