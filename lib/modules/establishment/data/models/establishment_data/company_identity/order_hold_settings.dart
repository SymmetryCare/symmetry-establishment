/// Task 3.3: the agency's two switches for holding a Physician Order's visits
/// until the physician signs it (GET / PUT /order-hold-settings). A verbal
/// order counts as signed. Wound care orders always wait; supplies and
/// medication changes never do (client meeting, 28 Dec 2026). Both switches
/// are off until an admin saves them.
class OrderHoldSettings {
  const OrderHoldSettings({
    this.holdFrequencyVisits = false,
    this.holdNewDisciplineFirstVisit = false,
  });

  /// Visits a Physician Order's Edit Frequencies adds wait for the signature.
  final bool holdFrequencyVisits;

  /// A new discipline's first visit waits for the signature.
  final bool holdNewDisciplineFirstVisit;

  factory OrderHoldSettings.fromJson(dynamic json) {
    if (json is! Map) return const OrderHoldSettings();
    return OrderHoldSettings(
      holdFrequencyVisits: json['holdFrequencyVisits'] == true,
      holdNewDisciplineFirstVisit: json['holdNewDisciplineFirstVisit'] == true,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'holdFrequencyVisits': holdFrequencyVisits,
        'holdNewDisciplineFirstVisit': holdNewDisciplineFirstVisit,
      };

  OrderHoldSettings copyWith({bool? holdFrequencyVisits, bool? holdNewDisciplineFirstVisit}) => OrderHoldSettings(
        holdFrequencyVisits: holdFrequencyVisits ?? this.holdFrequencyVisits,
        holdNewDisciplineFirstVisit: holdNewDisciplineFirstVisit ?? this.holdNewDisciplineFirstVisit,
      );
}

/// What the server said went wrong (its `message`), or a plain fallback.
String orderHoldErrorMessage(dynamic body, int? statusCode) {
  final message = body is Map ? body['message'] : null;
  if (message is List && message.isNotEmpty) return message.join(', ');
  if (message != null && '$message'.isNotEmpty) return '$message';
  if (statusCode == 403) return 'Only an admin can change the order hold settings.';
  return 'The setting was not saved. Please try again.';
}
