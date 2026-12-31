import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../theme/app_theme.dart';
import 'review_submission_screen.dart';

class PollingObservationScreen extends StatefulWidget {
  const PollingObservationScreen({
    required this.pollingUnitCode,
    required this.assignmentId,
    required this.assignmentVersion,
    super.key,
  });

  final String pollingUnitCode;
  final String assignmentId;
  final String assignmentVersion;

  @override
  State<PollingObservationScreen> createState() =>
      _PollingObservationScreenState();
}

class _PollingObservationScreenState extends State<PollingObservationScreen> {
  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);
  static const _observationTypes = [
    'Opening status',
    'Queue activity',
    'Accessibility',
    'Other observation',
  ];

  final _notesController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _observationType = _observationTypes.first;
  DateTime _observedAt = DateTime.now();

  @override
  void dispose() {
    _notesController.dispose();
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

  void _reviewObservation() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReviewSubmissionScreen(
          pollingUnitCode: widget.pollingUnitCode,
          observationType: _observationType,
          observedAt: _observedAt,
          notes: _notesController.text.trim(),
          submissionType: 'polling-observation',
          submissionBody: {
            'client_submission_id': 'DEMO-POLLING-OBSERVATION',
            'device_recorded_at': DateTime.now().toUtc().toIso8601String(),
            'assignment_id': widget.assignmentId,
            'assignment_version': widget.assignmentVersion.isEmpty
                ? '1'
                : widget.assignmentVersion,
            'observed_at': _observedAt.toUtc().toIso8601String(),
            'observation_type': _observationType,
            'notes': _notesController.text.trim(),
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
                  'Polling observation',
                  style: TextStyle(
                    color: Color(0xFF3B211E),
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Record a factual observation for this unit.',
                  style: TextStyle(color: _muted, fontSize: 11),
                ),
                const SizedBox(height: 10),
                _ObservationInfoRow(
                  label: 'Polling unit',
                  value: widget.pollingUnitCode,
                ),
                const SizedBox(height: 3),
                const _ObservationFieldLabel('Observation type *'),
                const SizedBox(height: 3),
                _ObservationDropdown(
                  value: _observationType,
                  items: _observationTypes,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _observationType = value);
                    }
                  },
                ),
                const SizedBox(height: 6),
                const _ObservationFieldLabel('Observed at *'),
                const SizedBox(height: 3),
                _ObservedAtField(
                  value: DateFormat('dd MMM · HH:mm').format(_observedAt),
                  onTap: _selectObservedAt,
                ),
                const SizedBox(height: 6),
                const _ObservationFieldLabel('Notes *'),
                const SizedBox(height: 3),
                TextFormField(
                  controller: _notesController,
                  minLines: 1,
                  maxLines: 2,
                  style: const TextStyle(color: _muted, fontSize: 11),
                  decoration: InputDecoration(
                    hintText: 'Describe what you observed',
                    hintStyle: const TextStyle(color: _muted, fontSize: 11),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 9,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(9),
                      borderSide: const BorderSide(color: _border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(9),
                      borderSide: const BorderSide(color: _border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(9),
                      borderSide: const BorderSide(color: _wine),
                    ),
                    errorStyle: const TextStyle(fontSize: 11),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Describe your observation'
                      : null,
                ),
                const Spacer(),
                _ObservationButton(
                  label: 'Review observation',
                  filled: true,
                  onPressed: _reviewObservation,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ObservationInfoRow extends StatelessWidget {
  const _ObservationInfoRow({required this.label, required this.value});

  static const _border = Color(0xFFE7CDB8);
  static const _muted = Color(0xFF76594D);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF3B211E),
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: _muted, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

class _ObservationFieldLabel extends StatelessWidget {
  const _ObservationFieldLabel(this.label);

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

class _ObservationDropdown extends StatelessWidget {
  const _ObservationDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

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
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(9),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down, color: _wine, size: 18),
          style: const TextStyle(color: _muted, fontSize: 11),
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

  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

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
            border: Border.all(color: _border),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            value,
            style: const TextStyle(color: _muted, fontSize: 11),
          ),
        ),
      ),
    );
  }
}

class _ObservationButton extends StatelessWidget {
  const _ObservationButton({
    required this.label,
    required this.onPressed,
    this.filled = false,
  });

  static const _wine = Color(0xFF8F292C);
  static const _border = Color(0xFFE7CDB8);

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
                backgroundColor: _wine,
                foregroundColor: Colors.white,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              onPressed: onPressed,
              child: Text(label, style: const TextStyle(fontSize: 12)),
            )
          : OutlinedButton(
              style: OutlinedButton.styleFrom(
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
                foregroundColor: _wine,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                side: const BorderSide(color: _border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              onPressed: onPressed,
              child: Text(label, style: const TextStyle(fontSize: 12)),
            ),
    );
  }
}
