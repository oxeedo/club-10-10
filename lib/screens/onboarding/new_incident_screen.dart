import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../services/goep_api_service.dart';
import '../../theme/app_theme.dart';
import 'review_submission_screen.dart';

class NewIncidentScreen extends StatefulWidget {
  const NewIncidentScreen({
    this.assignmentId,
    this.pollingUnitCode = '',
    super.key,
  });

  final String? assignmentId;
  final String pollingUnitCode;

  @override
  State<NewIncidentScreen> createState() => _NewIncidentScreenState();
}

class _NewIncidentScreenState extends State<NewIncidentScreen> {
  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);
  static const _categories = [
    'Operational incident',
    'Safety concern',
    'Access issue',
    'Other incident',
  ];
  static const _severities = ['Low', 'Medium', 'High'];

  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _clientSubmissionId = GoepApiService.newOpaqueId();
  final _idempotencyKey = GoepApiService.newOpaqueId();
  final _recordedAt = DateTime.now().toUtc().toIso8601String();
  String _category = _categories.first;
  String _severity = _severities.last;
  DateTime _occurredAt = DateTime.now();

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectOccurredAt() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _occurredAt,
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
      initialTime: TimeOfDay.fromDateTime(_occurredAt),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(primary: _wine),
        ),
        child: child!,
      ),
    );
    if (time == null || !mounted) return;

    setState(() {
      _occurredAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  void _reviewIncident() {
    if (!_formKey.currentState!.validate()) return;
    if (widget.assignmentId == null ||
        widget.assignmentId!.isEmpty ||
        widget.pollingUnitCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This incident needs an assigned scope and site.'),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReviewSubmissionScreen(
          pollingUnitCode: widget.pollingUnitCode,
          observationType: 'Incident report · $_category',
          observedAt: _occurredAt,
          notes: 'Severity: $_severity\n${_descriptionController.text.trim()}',
          submissionType: 'incident',
          idempotencyKey: _idempotencyKey,
          submissionBody: {
            'client_submission_id': _clientSubmissionId,
            'device_recorded_at': _recordedAt,
            'scope_id': apiIdValue(widget.assignmentId ?? ''),
            'category': _category,
            'severity': _severity,
            'site': widget.pollingUnitCode,
            'occurred_at': _occurredAt.toUtc().toIso8601String(),
            'description': _descriptionController.text.trim(),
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
                  'New incident',
                  style: TextStyle(
                    color: Color(0xFF3B211E),
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Record facts without putting anyone at risk.',
                  style: TextStyle(color: _muted, fontSize: 11),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE9AE),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'If there is immediate danger',
                        style: TextStyle(
                          color: _wine,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Use your approved emergency channel first.',
                        style: TextStyle(color: _muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                const _IncidentLabel('Category *'),
                const SizedBox(height: 3),
                _IncidentDropdown(
                  value: _category,
                  items: _categories,
                  onChanged: (value) {
                    if (value != null) setState(() => _category = value);
                  },
                ),
                const SizedBox(height: 6),
                const _IncidentLabel('Severity *'),
                const SizedBox(height: 3),
                _IncidentDropdown(
                  value: _severity,
                  items: _severities,
                  onChanged: (value) {
                    if (value != null) setState(() => _severity = value);
                  },
                ),
                const SizedBox(height: 6),
                const _IncidentLabel('Assigned unit'),
                const SizedBox(height: 3),
                Text(
                  widget.pollingUnitCode.isEmpty
                      ? 'Not linked'
                      : widget.pollingUnitCode,
                ),
                const SizedBox(height: 6),
                const _IncidentLabel('Occurred at *'),
                const SizedBox(height: 3),
                _OccurredAtField(
                  value: DateFormat('dd MMM · HH:mm').format(_occurredAt),
                  onTap: _selectOccurredAt,
                ),
                const SizedBox(height: 6),
                const _IncidentLabel('Description *'),
                const SizedBox(height: 3),
                TextFormField(
                  controller: _descriptionController,
                  minLines: 1,
                  maxLines: 2,
                  style: const TextStyle(color: _muted, fontSize: 11),
                  decoration: _descriptionDecoration(),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Describe the incident factually'
                      : null,
                ),
                const Spacer(),
                _IncidentButton(
                  label: 'Review incident',
                  filled: true,
                  onPressed: _reviewIncident,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IncidentLabel extends StatelessWidget {
  const _IncidentLabel(this.label);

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

class _IncidentDropdown extends StatelessWidget {
  const _IncidentDropdown({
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

class _OccurredAtField extends StatelessWidget {
  const _OccurredAtField({required this.value, required this.onTap});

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

InputDecoration _descriptionDecoration() {
  return InputDecoration(
    hintText: 'Describe the incident factually',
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

class _IncidentButton extends StatelessWidget {
  const _IncidentButton({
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
