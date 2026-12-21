String _toStr(dynamic v) => v?.toString() ?? '';

class UpdateProfileRequest {
  final String name;
  const UpdateProfileRequest({required this.name});
  Map<String, dynamic> toJson() => {'name': name};
}

class UpdateProfileResponse {
  final String message;
  final String name;
  final String email;

  const UpdateProfileResponse({
    required this.message,
    required this.name,
    required this.email,
  });

  factory UpdateProfileResponse.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] is Map) ? json['data'] as Map : const {};
    return UpdateProfileResponse(
      message: _toStr(json['message']),
      name: _toStr(data['name']),
      email: _toStr(data['email']),
    );
  }
}