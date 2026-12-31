import 'package:flutter/material.dart';

import '../../services/goep_api_service.dart';
import '../../theme/app_theme.dart';
import '../onboarding/add_evidence_screen.dart';

class MeetingReportScreen extends StatefulWidget {
  const MeetingReportScreen({
    required this.meetingId,
    required this.meetingVersion,
    required this.meetingTitle,
    super.key,
  });

  final int meetingId;
  final String meetingVersion;
  final String meetingTitle;

  @override
  State<MeetingReportScreen> createState() => _MeetingReportScreenState();
}

class _MeetingReportScreenState extends State<MeetingReportScreen> {
  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

  final _formKey = GlobalKey<FormState>();
  final _summaryController = TextEditingController();
  final _decisionsController = TextEditingController();
  final _followUpsController = TextEditingController();
  final _api = GoepApiService();
  final _clientSubmissionId = GoepApiService.newOpaqueId();
  final _idempotencyKey = GoepApiService.newOpaqueId();
  final _recordedAt = DateTime.now().toUtc().toIso8601String();
  bool _isSubmitting = false;
  bool _submitted = false;
  String? _submitError;
  Map<String, dynamic>? _pendingBody;

  @override
  void dispose() {
    _summaryController.dispose();
    _decisionsController.dispose();
    _followUpsController.dispose();
    super.dispose();
  }

  Future<void> _submitReport() async {
    if (!_formKey.currentState!.validate()) return;

    if (_submitted || _isSubmitting) return;
    _pendingBody ??= {
      'client_submission_id': _clientSubmissionId,
      'device_recorded_at': _recordedAt,
      'meeting_id': widget.meetingId,
      'meeting_version': widget.meetingVersion,
      'summary': [
        _summaryController.text.trim(),
        'Decisions: ${_decisionsController.text.trim()}',
        if (_followUpsController.text.trim().isNotEmpty)
          'Follow-ups: ${_followUpsController.text.trim()}',
      ].join('\n'),
    };

    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });
    try {
      final response = await _api.submitMeetingReport(
        body: _pendingBody!,
        idempotencyKey: _idempotencyKey,
      );
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw StateError(apiErrorMessage(response));
      }
      if (!mounted) return;
      setState(() => _submitted = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Meeting report receipt stored by the server.'),
        ),
      );
    } on Object catch (error) {
      if (!mounted) return;
      setState(
        () => _submitError = error.toString().replaceFirst('Bad state: ', ''),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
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
                      'GOEP',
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
                  'Meeting report',
                  style: TextStyle(
                    color: Color(0xFF3B211E),
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Capture outcomes from an assigned meeting.',
                  style: TextStyle(color: _muted, fontSize: 11),
                ),
                const SizedBox(height: 8),
                _MeetingReportInfoRow(
                  label: 'Meeting',
                  value: widget.meetingTitle,
                ),
                const SizedBox(height: 3),
                const _MeetingReportLabel('Meeting summary *'),
                const SizedBox(height: 3),
                _MeetingReportField(
                  controller: _summaryController,
                  hint: 'Summarize what took place',
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter a meeting summary'
                      : null,
                ),
                const SizedBox(height: 6),
                const _MeetingReportLabel('Decisions *'),
                const SizedBox(height: 3),
                _MeetingReportField(
                  controller: _decisionsController,
                  hint: 'Record agreed decisions',
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Record the agreed decisions'
                      : null,
                ),
                const SizedBox(height: 6),
                const _MeetingReportLabel('Proposed follow-ups'),
                const SizedBox(height: 3),
                _MeetingReportField(
                  controller: _followUpsController,
                  hint: 'Describe next actions',
                ),
                const SizedBox(height: 8),
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    onTap: null,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      height: 46,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        border: Border.all(color: _border),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.centerLeft,
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Evidence',
                            style: TextStyle(
                              color: Color(0xFF3B211E),
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Optional, if enabled',
                            style: TextStyle(color: _muted, fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                _MeetingReportButton(
                  label: 'Add evidence',
                  filled: true,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AddEvidenceScreen(),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                _MeetingReportButton(
                  label: _isSubmitting
                      ? 'Submitting...'
                      : _submitted
                      ? 'Report submitted'
                      : 'Review report',
                  onPressed: _submitted || _isSubmitting
                      ? null
                      : _submitReport,
                ),
                if (_submitError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      _submitError!,
                      style: const TextStyle(color: Colors.red, fontSize: 11),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MeetingReportInfoRow extends StatelessWidget {
  const _MeetingReportInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _MeetingReportStyles.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF3B211E),
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: _MeetingReportStyles.muted,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MeetingReportLabel extends StatelessWidget {
  const _MeetingReportLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: Color(0xFF3B211E),
        fontSize: 10,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _MeetingReportField extends StatelessWidget {
  const _MeetingReportField({
    required this.controller,
    required this.hint,
    this.validator,
  });

  final TextEditingController controller;
  final String hint;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      minLines: 1,
      maxLines: 2,
      style: const TextStyle(color: Color(0xFF76594D), fontSize: 10),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF76594D), fontSize: 10),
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
        errorStyle: const TextStyle(fontSize: 9),
      ),
      validator: validator,
    );
  }
}

class _MeetingReportButton extends StatelessWidget {
  const _MeetingReportButton({
    required this.label,
    required this.onPressed,
    this.filled = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: filled
          ? ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _MeetingReportStyles.wine,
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
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            )
          : OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: _MeetingReportStyles.wine,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                side: const BorderSide(color: _MeetingReportStyles.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              onPressed: onPressed,
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
    );
  }
}

abstract final class _MeetingReportStyles {
  static const wine = Color(0xFF8F292C);
  static const muted = Color(0xFF76594D);
  static const border = Color(0xFFE7CDB8);
}
