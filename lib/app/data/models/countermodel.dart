/// GET /cart/count and GET /wishlist/count
/// { "status": "1", "status_code": "200", "message": "...", "data": { "count": 0 } }
class CountResponse {
  final String status;
  final String statusCode;
  final String message;
  final int count;

  const CountResponse({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.count,
  });

  factory CountResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final rawCount = data is Map ? data['count'] : null;
    return CountResponse(
      status: json['status']?.toString() ?? '',
      statusCode: json['status_code']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      count: rawCount is int ? rawCount : int.tryParse('$rawCount') ?? 0,
    );
  }
}