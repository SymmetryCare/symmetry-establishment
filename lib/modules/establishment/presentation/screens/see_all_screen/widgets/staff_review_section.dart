import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:symmetry_establishment/app/resources/color.dart';
import 'package:symmetry_establishment/app/resources/common_resources/common_theme_const.dart';
import 'package:symmetry_establishment/app/resources/value_manager.dart';
import 'package:symmetry_establishment/modules/establishment/data/api/managers/establishment_manager/staff_review_manager.dart';
import 'package:symmetry_establishment/modules/establishment/data/models/establishment_data/user/staff_review_settings.dart';

enum StaffReviewStatus { loading, noEmployee, notReviewer, ready, failed }

/// Task 6.1: state of the "Form types" / "Areas" / "Daily quota" section.
class StaffReviewController extends ChangeNotifier {
  StaffReviewStatus status = StaffReviewStatus.loading;
  List<StaffReviewOption> formGroups = const [];
  List<StaffReviewOption> areas = const [];
  final Set<String> selectedFormGroups = {};
  final Set<String> selectedOfficeIds = {};
  final TextEditingController quotaController = TextEditingController();
  String? quotaError;
  String? saveError;

  StaffReviewSettings _saved = const StaffReviewSettings();
  int _employeeId = 0;
  bool _disposed = false;

  bool get isReady => status == StaffReviewStatus.ready;

  /// [employeeId] is 0 when the user has no employee profile yet.
  Future<void> load(BuildContext context, int employeeId) async {
    _employeeId = employeeId;
    if (employeeId <= 0) {
      status = StaffReviewStatus.noEmployee;
      return;
    }
    try {
      if (!await isQaOrCoder(context, employeeId)) {
        status = StaffReviewStatus.notReviewer;
      } else {
        if (_disposed || !context.mounted) return;
        final groupsRequest = getReviewFormGroups(context);
        final areasRequest = getReviewAreas(context);
        final settingsRequest = getStaffReviewSettings(context, employeeId);
        await Future.wait([groupsRequest, areasRequest, settingsRequest]);
        formGroups = await groupsRequest;
        areas = await areasRequest;
        _saved = await settingsRequest;
        selectedFormGroups.addAll(_saved.formGroups);
        selectedOfficeIds.addAll(_saved.officeIds);
        quotaController.text = _saved.dailyQuota?.toString() ?? '';
        status = StaffReviewStatus.ready;
      }
    } catch (e) {
      debugPrint('Staff review settings: $e');
      status = StaffReviewStatus.failed;
    }
    _notify();
  }

  void toggle(Set<String> selected, String id, bool ticked) {
    ticked ? selected.add(id) : selected.remove(id);
    _notify();
  }

  bool validate() {
    quotaError = !isReady || isValidDailyQuota(quotaController.text)
        ? null
        : 'The daily quota is a whole number, 0 or more.';
    _notify();
    return quotaError == null;
  }

  /// Saves what changed. False when the server refused; [saveError] says why.
  /// Nothing is sent unless the saved settings were loaded first, so a failed
  /// load can never overwrite them with "all".
  Future<bool> save(BuildContext context) async {
    if (!isReady) return true;
    final settings = StaffReviewSettings(
      formGroups: {...selectedFormGroups},
      officeIds: {...selectedOfficeIds},
      dailyQuota: int.tryParse(quotaController.text.trim()),
    );
    if (settings.sameAs(_saved)) return true;
    saveError = null;
    try {
      await saveStaffReviewSettings(context, _employeeId, settings);
      _saved = settings;
      return true;
    } catch (e) {
      saveError = 'The user was saved, but the form types and areas were not. $e';
      _notify();
      return false;
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    quotaController.dispose();
    super.dispose();
  }
}

class StaffReviewSection extends StatelessWidget {
  const StaffReviewSection({super.key, required this.controller});

  final StaffReviewController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        switch (controller.status) {
          case StaffReviewStatus.notReviewer:
            return const SizedBox.shrink();
          case StaffReviewStatus.loading:
            return Center(
              child: SizedBox(
                height: AppSize.s20,
                width: AppSize.s20,
                child: CircularProgressIndicator(strokeWidth: 2, color: ColorManager.blueprime),
              ),
            );
          case StaffReviewStatus.noEmployee:
            return _hint(context, 'QA / Coder form types and areas can be set once this user has an employee profile.');
          case StaffReviewStatus.failed:
            return _hint(context, 'Could not load the form types and areas. Close and open the user to try again.');
          case StaffReviewStatus.ready:
            return _fields(context);
        }
      },
    );
  }

  Widget _fields(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Form types', style: AllPopupHeadings.customTextStyle(context)),
        _hint(context, 'Nothing ticked means all.'),
        _boxes(context, controller.formGroups, controller.selectedFormGroups),
        const SizedBox(height: AppSize.s10),
        Text('Areas', style: AllPopupHeadings.customTextStyle(context)),
        if (controller.areas.isEmpty)
          _hint(context, 'No areas yet — add offices in Company setup')
        else ...[
          _hint(context, 'Nothing ticked means all.'),
          _boxes(context, controller.areas, controller.selectedOfficeIds),
        ],
        const SizedBox(height: AppSize.s10),
        Text('Daily quota (optional)', style: AllPopupHeadings.customTextStyle(context)),
        const SizedBox(height: AppSize.s5),
        SizedBox(
          height: AppSize.s30,
          child: TextField(
            controller: controller.quotaController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: AllNoDataAvailable.customTextStyle(context),
            cursorColor: ColorManager.black,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: AppPadding.p10),
              enabledBorder: _border(),
              focusedBorder: _border(),
            ),
          ),
        ),
        if (controller.quotaError != null)
          Text(controller.quotaError!, style: CommonErrorMsg.customTextStyle(context)),
        if (controller.saveError != null)
          Text(controller.saveError!, style: CommonErrorMsg.customTextStyle(context)),
      ],
    );
  }

  OutlineInputBorder _border() => OutlineInputBorder(
        borderSide: BorderSide(color: ColorManager.containerBorderGrey, width: 1),
        borderRadius: BorderRadius.circular(8),
      );

  Widget _hint(BuildContext context, String text) =>
      Text(text, style: TextStyle(fontSize: 11, color: ColorManager.mediumgrey));

  Widget _boxes(BuildContext context, List<StaffReviewOption> options, Set<String> selected) {
    return Wrap(
      spacing: AppSize.s10,
      children: [
        for (final option in options)
          InkWell(
            onTap: () => controller.toggle(selected, option.id, !selected.contains(option.id)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Checkbox(
                  activeColor: ColorManager.blueprime,
                  visualDensity: VisualDensity.compact,
                  value: selected.contains(option.id),
                  onChanged: (ticked) => controller.toggle(selected, option.id, ticked ?? false),
                ),
                Flexible(child: Text(option.label, style: AllNoDataAvailable.customTextStyle(context))),
              ],
            ),
          ),
      ],
    );
  }
}
