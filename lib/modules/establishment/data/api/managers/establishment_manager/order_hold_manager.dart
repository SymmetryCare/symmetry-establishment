import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';

import 'package:symmetry_establishment/app/services/api/api.dart';
import 'package:symmetry_establishment/modules/establishment/data/models/establishment_data/company_identity/order_hold_settings.dart';

/// Task 3.3: Establishment → Visits → Physician Order hold switches.
const String _path = '/order-hold-settings';

/// GET /order-hold-settings (both off when none are saved).
Future<OrderHoldSettings> getOrderHoldSettings(BuildContext context) async {
  final response = await Api(context).get(path: _path);
  return OrderHoldSettings.fromJson(response.data);
}

/// PUT /order-hold-settings (admins). Throws the server's message as text.
Future<OrderHoldSettings> saveOrderHoldSettings(BuildContext context, OrderHoldSettings settings) async {
  try {
    final response = await Api(context).put(path: _path, data: settings.toJson());
    return OrderHoldSettings.fromJson(response.data);
  } on DioException catch (e) {
    throw orderHoldErrorMessage(e.response?.data, e.response?.statusCode);
  }
}
