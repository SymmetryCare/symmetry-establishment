import 'package:flutter_test/flutter_test.dart';
import 'package:symmetry_establishment/modules/establishment/data/models/establishment_data/company_identity/order_hold_settings.dart';

void main() {
  test('reads the two switches; off when missing', () {
    final s = OrderHoldSettings.fromJson({'holdFrequencyVisits': true, 'holdNewDisciplineFirstVisit': false, 'saved': true});
    expect(s.holdFrequencyVisits, isTrue);
    expect(s.holdNewDisciplineFirstVisit, isFalse);
    final none = OrderHoldSettings.fromJson(null);
    expect(none.holdFrequencyVisits, isFalse);
    expect(none.holdNewDisciplineFirstVisit, isFalse);
  });

  test('sends only the two switches', () {
    final s = const OrderHoldSettings().copyWith(holdNewDisciplineFirstVisit: true);
    expect(s.toJson(), {'holdFrequencyVisits': false, 'holdNewDisciplineFirstVisit': true});
  });

  test('shows the server message, or says only an admin can change it', () {
    expect(orderHoldErrorMessage({'message': 'Only an admin can change the order hold settings.'}, 403),
        'Only an admin can change the order hold settings.');
    expect(orderHoldErrorMessage(null, 403), contains('admin'));
    expect(orderHoldErrorMessage('x', 500), contains('not saved'));
  });
}
