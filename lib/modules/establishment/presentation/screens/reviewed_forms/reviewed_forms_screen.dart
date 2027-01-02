import 'package:flutter/material.dart';

import 'package:symmetry_establishment/app/resources/color.dart';
import 'package:symmetry_establishment/app/resources/font_manager.dart';
import 'package:symmetry_establishment/app/resources/value_manager.dart';
import 'package:symmetry_establishment/modules/establishment/data/api/managers/establishment_manager/reviewed_forms_manager.dart';
import 'package:symmetry_establishment/modules/establishment/data/models/establishment_data/company_identity/reviewed_form.dart';
import 'package:symmetry_establishment/modules/establishment/presentation/screens/manage/widgets/custom_icon_button_constant.dart';

/// Task 4.2: Establishment → Reviewed Forms. Which form types always go to QA
/// review; nothing changes until Save.
class ReviewedFormsScreen extends StatefulWidget {
  const ReviewedFormsScreen({super.key, this.load = getReviewedForms, this.save = saveReviewedForms});

  /// The API calls; tests pass their own.
  final Future<List<ReviewedForm>> Function(BuildContext) load;
  final Future<List<ReviewedForm>> Function(BuildContext, List<ReviewedForm>) save;

  @override
  State<ReviewedFormsScreen> createState() => _ReviewedFormsScreenState();
}

class _ReviewedFormsScreenState extends State<ReviewedFormsScreen> {
  List<ReviewedForm> _forms = const <ReviewedForm>[];
  bool _loading = true;
  bool _saving = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _retry() {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    _load();
  }

  Future<void> _load() async {
    try {
      final forms = await widget.load(context);
      if (!mounted) return;
      setState(() {
        _forms = forms;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = 'The reviewed forms could not be loaded.';
      });
    }
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      final saved = await widget.save(context, _forms);
      if (!mounted) return;
      setState(() => _forms = saved);
      messenger.showSnackBar(const SnackBar(content: Text('Reviewed forms saved')));
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _set(int index, bool reviewed) {
    setState(() => _forms = List<ReviewedForm>.of(_forms)..[index] = _forms[index].copyWith(reviewed: reviewed));
  }

  @override
  Widget build(BuildContext context) {
    final hintStyle = TextStyle(fontSize: FontSize.s12, color: ColorManager.mediumgrey);
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: MediaQuery.of(context).size.width / 26,
        vertical: AppPadding.p8,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE0E0E0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reviewed Forms',
              style: TextStyle(fontSize: FontSize.s14, fontWeight: FontWeight.w600, color: ColorManager.mediumgrey),
            ),
            const SizedBox(height: 4),
            Text(
              'Form types that always go to QA. A type turned off is completed when the clinician submits it. '
              'Changes apply to forms submitted after you save.',
              style: hintStyle,
            ),
            const SizedBox(height: 8),
            if (_loading)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: CircularProgressIndicator(color: ColorManager.blueprime),
                ),
              )
            else if (_loadError != null)
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(_loadError!, style: TextStyle(fontSize: FontSize.s12, color: Colors.red)),
                  TextButton(
                    onPressed: _retry,
                    child: Text('Try again', style: TextStyle(fontSize: FontSize.s12, color: ColorManager.blueprime)),
                  ),
                ],
              )
            else ...[
              for (int i = 0; i < _forms.length; i++) ...[
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  activeThumbColor: Colors.white,
                  activeTrackColor: ColorManager.blueprime,
                  title: Text(
                    _forms[i].label,
                    style: TextStyle(fontSize: FontSize.s14, color: ColorManager.mediumgrey),
                  ),
                  subtitle: _hint(_forms[i], hintStyle),
                  value: _forms[i].reviewed,
                  onChanged: _saving ? null : (v) => _set(i, v),
                ),
                const Divider(height: 1, color: Color(0xFFE0E0E0)),
              ],
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: CustomIconButton(
                  text: 'Save',
                  isNotPopUpButton: true,
                  onPressed: _save,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// The Visit Notes note, and the default when the switch differs from it.
  Widget? _hint(ReviewedForm form, TextStyle style) {
    final lines = <String>[
      if (form.formGroup == 'visitNotes')
        'Off by default. The Clinical Manager still reviews each clinician\'s set percentage.',
      if (form.reviewed != form.defaultReviewed) 'Default: ${form.defaultReviewed ? 'On' : 'Off'}',
    ];
    return lines.isEmpty ? null : Text(lines.join('\n'), style: style);
  }
}
