import 'package:flutter/material.dart';

import '../../services/goep_api_service.dart';
import '../../theme/app_theme.dart';

class AmendReturnedEntryScreen extends StatefulWidget {
  const AmendReturnedEntryScreen({
    required this.reference,
    required this.submissionId,
    required this.expectedVersion,
    required this.replacementKind,
    required this.replacementData,
    super.key,
  });

  final String reference;
  final String? submissionId;
  final Object? expectedVersion;
  final String replacementKind;
  final Map<String, dynamic> replacementData;

  @override
  State<AmendReturnedEntryScreen> createState() =>
      _AmendReturnedEntryScreenState();
}

class _AmendReturnedEntryScreenState extends State<AmendReturnedEntryScreen> {
  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

  final _formKey = GlobalKey<FormState>();
  final _correctionNoteController = TextEditingController();
  final _api = GoepApiService();
  final _clientSubmissionId = GoepApiService.newOpaqueId();
  final _idempotencyKey = GoepApiService.newOpaqueId();
  final _recordedAt = DateTime.now().toUtc().toIso8601String();
  Map<String, dynamic>? _pendingBody;
  bool _isSubmitting = false;
  String? _error;

  @override
  void dispose() {
    _correctionNoteController.dispose();
    super.dispose();
  }

  Future<void> _submitAmendment() async {
    if (!_formKey.currentState!.validate()) return;
    final submissionId = widget.submissionId;
    if (submissionId == null ||
        widget.expectedVersion == null ||
        widget.replacementData.isEmpty) {
      setState(
        () => _error =
            'Cannot amend without the server submission ID, version, and original data.',
      );
      return;
    }
    setState(() {
      _isSubmitting = true;
      _error = null;
    });
    try {
      final replacementData = {
        ...widget.replacementData,
        'client_submission_id':
            widget.replacementData['client_submission_id'] ??
            _clientSubmissionId,
        'device_recorded_at':
            widget.replacementData['device_recorded_at'] ?? _recordedAt,
        'correction_note': _correctionNoteController.text.trim(),
      };
      _pendingBody ??= {
        'expected_version': widget.expectedVersion,
        'replacement': {
          'kind': widget.replacementKind,
          'data': replacementData,
        },
      };
      final response = await _api.amendSubmission(
        id: submissionId,
        body: _pendingBody!,
        idempotencyKey: _idempotencyKey,
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw StateError(apiErrorMessage(response));
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Amendment submitted for review.')),
        );
        Navigator.pop(context);
      }
    } on Object catch (error) {
      if (mounted) {
        setState(
          () => _error = error.toString().replaceFirst('Bad state: ', ''),
        );
      }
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
                  'Amend returned entry',
                  style: TextStyle(
                    color: Color(0xFF3B211E),
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Use the reviewer’s feedback to correct the record.',
                  style: TextStyle(color: _muted, fontSize: 11),
                ),
                const SizedBox(height: 12),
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
                        'Correction requested',
                        style: TextStyle(
                          color: _wine,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Check that the correct meeting was selected.',
                        style: TextStyle(color: _muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: _border)),
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Original reference',
                          style: TextStyle(
                            color: Color(0xFF3B211E),
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          widget.reference,
                          style: const TextStyle(color: _muted, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: _border),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Editable fields',
                        style: TextStyle(
                          color: Color(0xFF3B211E),
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Only fields allowed for correction are unlocked.',
                        style: TextStyle(color: _muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Correction note *',
                  style: TextStyle(
                    color: Color(0xFF3B211E),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                TextFormField(
                  controller: _correctionNoteController,
                  minLines: 1,
                  maxLines: 2,
                  style: const TextStyle(color: _muted, fontSize: 11),
                  decoration: InputDecoration(
                    hintText: 'Explain what changed',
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
                      ? 'Explain what changed'
                      : null,
                ),
                const Spacer(),
                _AmendButton(
                  label: _isSubmitting ? 'Submitting…' : 'Submit amendment',
                  filled: true,
                  onPressed: _isSubmitting ? null : _submitAmendment,
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      _error!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                const SizedBox(height: 6),
                _AmendButton(
                  label: 'Open original',
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AmendButton extends StatelessWidget {
  const _AmendButton({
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
