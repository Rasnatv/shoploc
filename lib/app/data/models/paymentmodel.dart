
int _toInt(dynamic v) =>
    int.tryParse(v?.toString() ?? '') ??
        (double.tryParse(v?.toString() ?? '')?.round() ?? 0);
double _toDouble(dynamic v) => double.tryParse(v?.toString() ?? '') ?? 0.0;
String _toStr(dynamic v) => v?.toString() ?? '';
Map<String, dynamic> _asMap(dynamic v) =>
    v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

/// TODO: confirm the COD value with your backend developer.
class PaymentMethod {
  PaymentMethod._();
  static const String online = 'online';
  static const String cod = 'cod';
}

/// TODO: confirm the cart value with your backend developer.
class OrderType {
  OrderType._();
  static const String buyNow = 'buy_now';
  static const String cart = 'cart';
}

/// Body of POST /order/place
class PlaceOrderRequest {
  final String type;
  final int addressId;
  final String paymentMethod;
  final int? productId;
  final int? colorId;
  final String? size;
  final int? quantity;

  const PlaceOrderRequest._({
    required this.type,
    required this.addressId,
    required this.paymentMethod,
    this.productId,
    this.colorId,
    this.size,
    this.quantity,
  });

  factory PlaceOrderRequest.buyNow({
    required int addressId,
    required String paymentMethod,
    required int productId,
    required int colorId,
    required String size,
    required int quantity,
  }) =>
      PlaceOrderRequest._(
        type: OrderType.buyNow,
        addressId: addressId,
        paymentMethod: paymentMethod,
        productId: productId,
        colorId: colorId,
        size: size,
        quantity: quantity,
      );

  factory PlaceOrderRequest.cart({
    required int addressId,
    required String paymentMethod,
  }) =>
      PlaceOrderRequest._(
        type: OrderType.cart,
        addressId: addressId,
        paymentMethod: paymentMethod,
      );

  Map<String, dynamic> toJson() => {
    'type': type,
    'address_id': addressId,
    'payment_method': paymentMethod,
    if (productId != null) 'product_id': productId,
    if (colorId != null) 'color_id': colorId,
    if (size != null) 'size': size,
    if (quantity != null) 'quantity': quantity,
  };
}

/// Response of POST /order/place
class PlaceOrderResponse {
  final int orderId;
  final String orderNumber;
  final String paymentMethod;
  final double subtotal;
  final double tax;
  final double totalAmount;
  final String paymentUrl;
  final String message;

  const PlaceOrderResponse({
    required this.orderId,
    required this.orderNumber,
    required this.paymentMethod,
    required this.subtotal,
    required this.tax,
    required this.totalAmount,
    required this.paymentUrl,
    required this.message,
  });

  bool get needsPayment => paymentUrl.isNotEmpty;

  factory PlaceOrderResponse.fromJson(Map<String, dynamic> json) {
    final d = _asMap(json['data']);
    return PlaceOrderResponse(
      orderId: _toInt(d['order_id']),
      orderNumber: _toStr(d['order_number']),
      paymentMethod: _toStr(d['payment_method']),
      subtotal: _toDouble(d['subtotal']),
      tax: _toDouble(d['tax']),
      totalAmount: _toDouble(d['total_amount']),
      paymentUrl: _toStr(d['payment_url']),
      message: _toStr(json['message']),
    );
  }
}

/// Response of POST /order/payment-status
class PaymentStatusResponse {
  final int orderId;
  final String orderNumber;
  final String paymentStatus;
  final String orderStatus;
  final String message;

  const PaymentStatusResponse({
    required this.orderId,
    required this.orderNumber,
    required this.paymentStatus,
    required this.orderStatus,
    required this.message,
  });

  String get _p => paymentStatus.toLowerCase();
  String get _o => orderStatus.toLowerCase();

  /// TODO: confirm the exact "paid" word with your backend developer.
  bool get isPaid => const [
    'paid', 'success', 'successful', 'completed', 'captured', 'complete'
  ].contains(_p);

  bool get isFailed =>
      _p == 'failed' || _p == 'cancelled' || _p == 'refunded' || _o == 'cancelled';

  bool get isPending => !isPaid && !isFailed;

  bool get isCancelled => _o == 'cancelled';

  factory PaymentStatusResponse.fromJson(Map<String, dynamic> json) {
    final d = _asMap(json['data']);
    return PaymentStatusResponse(
      orderId: _toInt(d['order_id']),
      orderNumber: _toStr(d['order_number']),
      paymentStatus: _toStr(d['payment_status'] ?? d['status']),
      orderStatus: _toStr(d['order_status']),
      // only the order's own message; the top-level "Payment status fetched."
      // is a generic API text and must not be shown to the user
      message: _toStr(d['message']),
    );
  }
}