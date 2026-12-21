String _toStr(dynamic v) => v?.toString() ?? '';

/// DELETE /account/delete   body: {"reason": "..."}
class DeleteAccountRequest {
  final String reason;
  const DeleteAccountRequest({required this.reason});

  Map<String, dynamic> toJson() => {'reason': reason};
}

/// { "status": "1", "status_code": "200",
///   "message": "Account deleted successfully.", "data": {} }
class DeleteAccountResponse {
  final bool success; // status == "1"
  final String statusCode;
  final String message;

  const DeleteAccountResponse({
    required this.success,
    required this.statusCode,
    required this.message,
  });

  factory DeleteAccountResponse.fromJson(Map<String, dynamic> json) {
    return DeleteAccountResponse(
      success: _toStr(json['status']) == '1',
      statusCode: _toStr(json['status_code']),
      message: _toStr(json['message']),
    );
  }
}