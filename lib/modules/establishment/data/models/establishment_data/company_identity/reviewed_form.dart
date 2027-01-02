/// Task 4.2: one form type's "always goes to QA review" setting
/// (GET / PUT /review-queue/reviewed-forms).
class ReviewedForm {
  const ReviewedForm({
    required this.formGroup,
    required this.label,
    required this.reviewed,
    required this.defaultReviewed,
  });

  final String formGroup;
  final String label;

  /// On: the form goes to QA. Off: it is completed on submit.
  final bool reviewed;
  final bool defaultReviewed;

  static List<ReviewedForm> listFromJson(dynamic json) => <ReviewedForm>[
        if (json is List)
          for (final item in json)
            if (item is Map)
              ReviewedForm(
                formGroup: '${item['formGroup']}',
                label: '${item['label']}',
                reviewed: item['reviewed'] == true,
                defaultReviewed: item['defaultReviewed'] == true,
              ),
      ];

  Map<String, dynamic> toJson() => <String, dynamic>{'formGroup': formGroup, 'reviewed': reviewed};

  ReviewedForm copyWith({bool? reviewed}) => ReviewedForm(
        formGroup: formGroup,
        label: label,
        reviewed: reviewed ?? this.reviewed,
        defaultReviewed: defaultReviewed,
      );
}

/// What the server said went wrong (its `message`), or a plain fallback.
String reviewedFormsErrorMessage(dynamic body, int? statusCode) {
  final message = body is Map ? body['message'] : null;
  if (message is List && message.isNotEmpty) return message.join(', ');
  if (message != null && '$message'.isNotEmpty) return '$message';
  if (statusCode == 403) return 'Only an admin or QA Manager can change the reviewed forms.';
  return 'The reviewed forms were not saved. Please try again.';
}
