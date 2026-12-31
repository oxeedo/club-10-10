import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../theme/app_theme.dart';
import 'review_submission_screen.dart';

class NewFieldReportScreen extends StatefulWidget {
  const NewFieldReportScreen({
    this.assignmentId,
    this.pollingUnitCode = '',
    super.key,
  });

  final String? assignmentId;
  final String pollingUnitCode;

  @override
  State<NewFieldReportScreen> createState() => _NewFieldReportScreenState();
}

class _NewFieldReportScreenState extends State<NewFieldReportScreen> {
  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);
  static const _reportTypes = [
    'Site readiness',
    'Queue activity',
    'Accessibility',
    'Other observation',
  ];

  final _formKey = GlobalKey<FormState>();
  final _observationController = TextEditingController();
  String _reportType = _reportTypes.first;
  DateTime _observedAt = DateTime.now();

  @override
  void dispose() {
    _observationController.dispose();
    super.dispose();
  }

  Future<void> _selectObservedAt() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _observedAt,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(primary: _wine),
        ),
        child: child!,
      ),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_observedAt),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(primary: _wine),
        ),
        child: child!,
      ),
    );
    if (time == null || !mounted) return;

    setState(() {
      _observedAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  void _reviewReport() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReviewSubmissionScreen(
          pollingUnitCode: widget.pollingUnitCode,
          observationType: _reportType,
          observedAt: _observedAt,
          notes: _observationController.text.trim(),
          submissionType: 'field-report',
          submissionBody: {
            'client_submission_id': 'DEMO-FIELD-REPORT',
            'device_recorded_at': DateTime.now().toUtc().toIso8601String(),
            'scope_id': widget.assignmentId ?? 'demo-unit-1',
            'report_type': _reportType,
            'site': widget.pollingUnitCode.isEmpty
                ? 'PU-001'
                : widget.pollingUnitCode,
            'occurred_at': _observedAt.toUtc().toIso8601String(),
            'narrative': _observationController.text.trim(),
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        'assets/img/logo-icon.png',
                        width: 30,
                        height: 30,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Club 10:10',
                      style: TextStyle(
                        color: AppTheme.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'New field report',
                  style: TextStyle(
                    color: Color(0xFF3B211E),
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Capture what you observed.',
                  style: TextStyle(color: _muted, fontSize: 11),
                ),
                const SizedBox(height: 10),
                const _FieldLabel('Report type *'),
                const SizedBox(height: 3),
                _ReportDropdown(
                  value: _reportType,
                  items: _reportTypes,
                  onChanged: (value) {
                    if (value != null) setState(() => _reportType = value);
                  },
                ),
                const SizedBox(height: 6),
                const _FieldLabel('Assigned unit'),
                const SizedBox(height: 3),
                Text(
                  widget.pollingUnitCode.isEmpty
                      ? 'Not linked'
                      : widget.pollingUnitCode,
                ),
                const SizedBox(height: 6),
                const _FieldLabel('Observed at *'),
                const SizedBox(height: 3),
                _ObservedAtField(
                  value: DateFormat('dd MMM · HH:mm').format(_observedAt),
                  onTap: _selectObservedAt,
                ),
                const SizedBox(height: 6),
                const _FieldLabel('Observation *'),
                const SizedBox(height: 3),
                TextFormField(
                  controller: _observationController,
                  minLines: 1,
                  maxLines: 2,
                  style: const TextStyle(color: _muted, fontSize: 11),
                  decoration: _inputDecoration('Describe what you saw'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Describe what you observed'
                      : null,
                ),
                const Spacer(),
                _ReportButton(label: 'Review report', onPressed: _reviewReport),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: Color(0xFF3B211E),
        fontSize: 12,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _ReportDropdown extends StatelessWidget {
  const _ReportDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE7CDB8)),
        borderRadius: BorderRadius.circular(9),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: Color(0xFF8F292C),
            size: 18,
          ),
          style: const TextStyle(color: Color(0xFF76594D), fontSize: 11),
          items: items
              .map((item) => DropdownMenuItem(value: item, child: Text(item)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _ObservedAtField extends StatelessWidget {
  const _ObservedAtField({required this.value, required this.onTap});

  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Container(
          height: 36,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE7CDB8)),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            value,
            style: const TextStyle(color: Color(0xFF76594D), fontSize: 11),
          ),
        ),
      ),
    );
  }
}

InputDecoration _inputDecoration(String hint) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Color(0xFF76594D), fontSize: 11),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(color: Color(0xFFE7CDB8)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(color: Color(0xFFE7CDB8)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(color: Color(0xFF8F292C)),
    ),
    errorStyle: const TextStyle(fontSize: 11),
  );
}

class _ReportButton extends StatelessWidget {
  const _ReportButton({
    required this.label,
    required this.onPressed,
    this.filled = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: filled
          ? ElevatedButton(
              style: ElevatedButton.styleFrom(
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
                backgroundColor: const Color(0xFF8F292C),
                foregroundColor: Colors.white,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              onPressed: onPressed,
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            )
          : OutlinedButton(
              style: OutlinedButton.styleFrom(
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
                foregroundColor: const Color(0xFF8F292C),
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                side: const BorderSide(color: Color(0xFFE7CDB8)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              onPressed: onPressed,
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
    );
  }
}
