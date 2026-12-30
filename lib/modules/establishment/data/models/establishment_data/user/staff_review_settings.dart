/// Task 6.1: form types, areas and daily quota of one QA / coder
/// (GET / PUT /review-queue/staff-settings/:employeeId). Empty lists mean all.
class StaffReviewSettings {
  const StaffReviewSettings({
    this.formGroups = const <String>{},
    this.officeIds = const <String>{},
    this.dailyQuota,
  });

  /// Form type keys (soc, roc, ...).
  final Set<String> formGroups;

  /// Offices (areas).
  final Set<String> officeIds;

  /// Null = no quota.
  final int? dailyQuota;

  factory StaffReviewSettings.fromJson(dynamic json) {
    if (json is! Map) return const StaffReviewSettings();
    Set<String> strings(dynamic list) =>
        list is List ? list.map((e) => '$e').toSet() : <String>{};
    final quota = json['dailyQuota'];
    return StaffReviewSettings(
      formGroups: strings(json['formGroups']),
      officeIds: strings(json['officeIds']),
      dailyQuota: quota is num ? quota.toInt() : null,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'formGroups': formGroups.toList(),
        'officeIds': officeIds.toList(),
        'dailyQuota': dailyQuota,
      };

  bool sameAs(StaffReviewSettings other) =>
      dailyQuota == other.dailyQuota &&
      formGroups.length == other.formGroups.length &&
      formGroups.containsAll(other.formGroups) &&
      officeIds.length == other.officeIds.length &&
      officeIds.containsAll(other.officeIds);
}

/// One tick box: a form type or an area.
class StaffReviewOption {
  const StaffReviewOption(this.id, this.label);

  final String id;
  final String label;

  /// GET /review-queue/form-groups
  static List<StaffReviewOption> formGroups(dynamic json) => <StaffReviewOption>[
        if (json is List)
          for (final item in json)
            if (item is Map) StaffReviewOption('${item['key']}', '${item['label'] ?? item['key']}'),
      ];

  /// GET /review-queue/areas
  static List<StaffReviewOption> areas(dynamic json) => <StaffReviewOption>[
        if (json is List)
          for (final item in json)
            if (item is Map) StaffReviewOption('${item['officeId']}', '${item['name'] ?? item['officeId']}'),
      ];
}

/// Whether [employeeId] is in a GET /review-queue/staff list.
bool isInStaffList(dynamic json, int employeeId) =>
    json is List && json.any((e) => e is Map && e['employeeId'] == employeeId);

/// Empty is allowed (no quota); anything else must be a whole number, 0 or more.
bool isValidDailyQuota(String text) {
  final value = text.trim();
  if (value.isEmpty) return true;
  final number = int.tryParse(value);
  return number != null && number >= 0;
}

/// What the server said went wrong (its `message`), or a plain fallback.
String staffReviewErrorMessage(dynamic body, int? statusCode) {
  final message = body is Map ? body['message'] : null;
  if (message is List && message.isNotEmpty) return message.join(', ');
  if (message != null && '$message'.isNotEmpty) return '$message';
  if (statusCode == 403) return 'Only the QA Manager or an admin can change this.';
  return 'Please try again.';
}
