import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';

import 'package:symmetry_establishment/app/services/api/api.dart';
import 'package:symmetry_establishment/modules/establishment/data/models/establishment_data/company_identity/reviewed_form.dart';

/// Task 4.2: Establishment → Reviewed Forms.
const String _path = '/review-queue/reviewed-forms';

/// GET /review-queue/reviewed-forms (every form type, in the server's order).
Future<List<ReviewedForm>> getReviewedForms(BuildContext context) async {
  final response = await Api(context).get(path: _path);
  return ReviewedForm.listFromJson(response.data);
}

/// PUT /review-queue/reviewed-forms with all rows (agency admins and QA
/// Managers). Throws the server's message as text.
Future<List<ReviewedForm>> saveReviewedForms(BuildContext context, List<ReviewedForm> forms) async {
  try {
    final response = await Api(context).put(
      path: _path,
      data: <String, dynamic>{'settings': [for (final form in forms) form.toJson()]},
    );
    return ReviewedForm.listFromJson(response.data);
  } on DioException catch (e) {
    throw reviewedFormsErrorMessage(e.response?.data, e.response?.statusCode);
  }
}
