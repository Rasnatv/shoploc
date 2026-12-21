import 'privacypolicymodel.dart';

String _toStr(dynamic v) => v?.toString() ?? '';


class CancellationPolicyResponse {
  final String message;
  final String title;
  final List<PolicySectionModel> sections;

  const CancellationPolicyResponse({
    required this.message,
    required this.title,
    required this.sections,
  });

  factory CancellationPolicyResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final map =
    data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};
    final raw = map['sections'];
    final title = _toStr(map['title']);
    return CancellationPolicyResponse(
      message: _toStr(json['message']),
      title: title.isEmpty ? 'Cancellation Policy' : title,
      sections: raw is List
          ? raw
          .map((e) =>
          PolicySectionModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList()
          : <PolicySectionModel>[],
    );
  }
}