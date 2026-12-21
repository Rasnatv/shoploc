
double _toDouble(dynamic v) => double.tryParse(v?.toString() ?? '') ?? 0.0;
int _toInt(dynamic v) =>
    int.tryParse(v?.toString() ?? '') ??
        (double.tryParse(v?.toString() ?? '')?.round() ?? 0);
String _toStr(dynamic v) => v?.toString() ?? '';

Map<String, dynamic> _asMap(dynamic v) =>
    v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

/// One line of GET /order/preview  ->  data.items[]
/// { product_id, name, image, size, quantity, price, offer_price,
///   shipping_charge, item_total }
/// price / offer_price arrive as strings ("2.00", ""), the rest as numbers.
class OrderPreviewItem {
  final int productId;
  final String name;
  final String image;
  final String size;
  final int quantity;
  final double price;
  final double offerPrice;
  final double shippingCharge;
  final double itemTotal;

  const OrderPreviewItem({
    required this.productId,
    required this.name,
    required this.image,
    required this.size,
    required this.quantity,
    required this.price,
    required this.offerPrice,
    required this.shippingCharge,
    required this.itemTotal,
  });

  bool get hasOffer => offerPrice > 0 && offerPrice < price;

  /// Price of ONE piece that the customer pays.
  double get unitPrice => hasOffer ? offerPrice : price;

  factory OrderPreviewItem.fromJson(Map<String, dynamic> json) {
    final qty = _toInt(json['quantity']);
    final price = _toDouble(json['price']);
    final offer = _toDouble(json['offer_price']);
    final unit = (offer > 0 && offer < price) ? offer : price;
    return OrderPreviewItem(
      productId: _toInt(json['product_id']),
      name: _toStr(json['name']),
      image: _toStr(json['image']),
      size: _toStr(json['size']),
      quantity: qty,
      price: price,
      offerPrice: offer,
      shippingCharge: _toDouble(json['shipping_charge']),
      itemTotal: json['item_total'] == null
          ? unit * qty
          : _toDouble(json['item_total']),
    );
  }
}

/// GET /order/preview
/// { status, status_code, message,
///   data: { items: [...], total_items: 1, subtotal: 2 } }
class OrderPreviewResponse {
  final bool success;
  final int statusCode;
  final String message;
  final List<OrderPreviewItem> items;
  final int totalItems;
  final double subtotal;

  const OrderPreviewResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    required this.items,
    required this.totalItems,
    required this.subtotal,
  });

  bool get isEmpty => items.isEmpty;

  /// Total pieces (sum of quantities).
  int get pieces => items.fold(0, (s, i) => s + i.quantity);

  /// Sum of the per-item shipping charges (info only; the amount actually
  /// charged comes from GET /checkout/summary).
  double get itemsShipping =>
      items.fold<double>(0, (s, i) => s + i.shippingCharge);

  factory OrderPreviewResponse.fromJson(Map<String, dynamic> json) {
    final map = _asMap(json['data']);
    final raw = map['items'];
    final items = raw is List
        ? raw
        .whereType<Map>()
        .map((e) =>
        OrderPreviewItem.fromJson(Map<String, dynamic>.from(e)))
        .toList()
        : <OrderPreviewItem>[];
    return OrderPreviewResponse(
      success: _toStr(json['status']) == '1',
      statusCode: _toInt(json['status_code']),
      message: _toStr(json['message']),
      items: items,
      totalItems: map['total_items'] == null
          ? items.length
          : _toInt(map['total_items']),
      subtotal: map['subtotal'] == null
          ? items.fold<double>(0, (a, b) => a + b.itemTotal)
          : _toDouble(map['subtotal']),
    );
  }
}

/// GET /checkout/summary
/// { status, status_code, message,
///   data: { subtotal: 2, shipping_charge: 2, total_amount: 4 } }
class CheckoutSummaryResponse {
  final bool success;
  final int statusCode;
  final String message;
  final double subtotal;
  final double shippingCharge;
  final double totalAmount;

  const CheckoutSummaryResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    required this.subtotal,
    required this.shippingCharge,
    required this.totalAmount,
  });

  factory CheckoutSummaryResponse.fromJson(Map<String, dynamic> json) {
    final map = _asMap(json['data']);
    return CheckoutSummaryResponse(
      success: _toStr(json['status']) == '1',
      statusCode: _toInt(json['status_code']),
      message: _toStr(json['message']),
      subtotal: _toDouble(map['subtotal']),
      shippingCharge: _toDouble(map['shipping_charge']),
      totalAmount: _toDouble(map['total_amount']),
    );
  }
}