import 'package:flutter_test/flutter_test.dart';
import 'package:symmetry_establishment/modules/establishment/data/models/establishment_data/user/staff_review_settings.dart';

void main() {
  test('reads the settings and sends the PUT body', () {
    final s = StaffReviewSettings.fromJson({
      'employeeId': 7,
      'formGroups': ['soc', 'roc'],
      'officeIds': ['OFF-1'],
      'dailyQuota': 5,
    });
    expect(s.toJson(), {
      'formGroups': ['soc', 'roc'],
      'officeIds': ['OFF-1'],
      'dailyQuota': 5,
    });
    expect(StaffReviewSettings.fromJson(null).toJson(), {'formGroups': [], 'officeIds': [], 'dailyQuota': null});
  });

  test('notices a change, not a reorder', () {
    const a = StaffReviewSettings(formGroups: {'soc', 'roc'}, dailyQuota: 5);
    expect(a.sameAs(const StaffReviewSettings(formGroups: {'roc', 'soc'}, dailyQuota: 5)), isTrue);
    expect(a.sameAs(const StaffReviewSettings(formGroups: {'soc'}, dailyQuota: 5)), isFalse);
    expect(a.sameAs(const StaffReviewSettings(formGroups: {'soc', 'roc'})), isFalse);
  });

  test('daily quota is empty or a whole number', () {
    expect(isValidDailyQuota(''), isTrue);
    expect(isValidDailyQuota(' 0 '), isTrue);
    expect(isValidDailyQuota('-1'), isFalse);
    expect(isValidDailyQuota('2.5'), isFalse);
  });

  test('finds the employee in a QA or coder list', () {
    final list = [
      {'employeeId': 7}
    ];
    expect(isInStaffList(list, 7), isTrue);
    expect(isInStaffList(list, 8), isFalse);
    expect(isInStaffList(null, 7), isFalse);
  });

  test('reads form types and areas', () {
    expect(StaffReviewOption.formGroups([{'key': 'soc', 'label': 'SOC'}]).single.label, 'SOC');
    expect(StaffReviewOption.areas([{'officeId': 'OFF-1', 'name': 'San Jose'}]).single.id, 'OFF-1');
    expect(StaffReviewOption.areas([]), isEmpty);
  });
}
