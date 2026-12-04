
String _toStr(dynamic v) => v?.toString() ?? '';
double _toDouble(dynamic v) => double.tryParse(_toStr(v).trim()) ?? 0.0;
int _toInt(dynamic v) => int.tryParse(_toStr(v).trim()) ?? 0;

/// data: { product_price, shipping_charge, total_amount }
class PriceSummaryModel {
  final double productPrice;
  final double shippingCharge;
  final double totalAmount;

  const PriceSummaryModel({
    required this.productPrice,
    required this.shippingCharge,
    required this.totalAmount,
  });

  factory PriceSummaryModel.fromJson(Map<String, dynamic> json) =>
      PriceSummaryModel(
        productPrice: _toDouble(json['product_price']),
        shippingCharge: _toDouble(json['shipping_charge']),
        totalAmount: _toDouble(json['total_amount']),
      );
}

/// { status, status_code, message, data: { ... } }
class PriceSummaryResponse {
  final bool success;
  final int statusCode;
  final String message;
  final PriceSummaryModel summary;

  const PriceSummaryResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    required this.summary,
  });

  factory PriceSummaryResponse.fromJson(Map<String, dynamic> json) {
    final raw = json['data'];
    return PriceSummaryResponse(
      success: _toStr(json['status']) == '1',
      statusCode: _toInt(json['status_code']),
      message: _toStr(json['message']),
      summary: PriceSummaryModel.fromJson(
          raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{}),
    );
  }
}