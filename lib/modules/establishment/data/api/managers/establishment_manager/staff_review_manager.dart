import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';

import 'package:symmetry_establishment/app/services/api/api.dart';
import 'package:symmetry_establishment/modules/establishment/data/models/establishment_data/user/staff_review_settings.dart';

/// Task 6.1: Establishment → user popup → form types and areas of a QA / coder.
const String _path = '/review-queue';

/// Whether the employee is a QA or a coder. Which employee type ids those are
/// is server configuration, so the server's own QA and coder lists are asked.
Future<bool> isQaOrCoder(BuildContext context, int employeeId) async {
  final api = Api(context);
  final lists = await Future.wait([
    for (final type in ['qa', 'coder'])
      api.getWithQueryParam(path: '$_path/staff', queryParameters: {'type': type}),
  ]);
  return lists.any((response) => isInStaffList(response.data, employeeId));
}

Future<List<StaffReviewOption>> getReviewFormGroups(BuildContext context) async {
  final response = await Api(context).get(path: '$_path/form-groups');
  return StaffReviewOption.formGroups(response.data);
}

Future<List<StaffReviewOption>> getReviewAreas(BuildContext context) async {
  final response = await Api(context).get(path: '$_path/areas');
  return StaffReviewOption.areas(response.data);
}

Future<StaffReviewSettings> getStaffReviewSettings(BuildContext context, int employeeId) async {
  final response = await Api(context).get(path: '$_path/staff-settings/$employeeId');
  return StaffReviewSettings.fromJson(response.data);
}

/// PUT (QA Manager or admin). Throws the server's message as text.
Future<void> saveStaffReviewSettings(BuildContext context, int employeeId, StaffReviewSettings settings) async {
  try {
    await Api(context).put(path: '$_path/staff-settings/$employeeId', data: settings.toJson());
  } on DioException catch (e) {
    throw staffReviewErrorMessage(e.response?.data, e.response?.statusCode);
  }
}
