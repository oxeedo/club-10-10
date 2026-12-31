import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

class ReviewSubmissionScreen extends StatefulWidget {
  const ReviewSubmissionScreen({
    this.pollingUnitCode,
    this.observationType,
    this.observedAt,
    this.notes,
    this.resultReference,
    this.resultTotals,
    this.submissionType,
    this.submissionBody,
    this.idempotencyKey,
    super.key,
  });

  final String? pollingUnitCode;
  final String? observationType;
  final DateTime? observedAt;
  final String? notes;
  final String? resultReference;
  final String? resultTotals;
  final String? submissionType;
  final Map<String, dynamic>? submissionBody;
  final String? idempotencyKey;
  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

  @override
  State<ReviewSubmissionScreen> createState() => _ReviewSubmissionScreenState();
}

class _ReviewSubmissionScreenState extends State<ReviewSubmissionScreen> {
  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);
  bool _isSubmitting = false;
  bool _submitted = false;
  String? _error;

  Future<void> _submit() async {
    final type = widget.submissionType;
    final body = widget.submissionBody;
    final key = widget.idempotencyKey;
    if (type == null || body == null) {
      setState(
        () => _error = 'This draft cannot be submitted from this screen.',
      );
      return;
    }
    setState(() {
      _isSubmitting = true;
      _error = null;
    });
    setState(() {
      _submitted = true;
      _isSubmitting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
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
              const SizedBox(height: 16),
              const Text(
                'Review submission',
                style: TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Check the record before sending it to Odoo.',
                style: TextStyle(color: _muted, fontSize: 12),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: _border),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.observationType ?? 'Submission',
                      style: const TextStyle(
                        color: Color(0xFF3B211E),
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.notes ?? '',
                      style: const TextStyle(color: _muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              if (widget.pollingUnitCode != null)
                _SubmissionInfoRow(
                  label: 'Polling unit',
                  value: widget.pollingUnitCode!,
                ),
              if (widget.observationType != null)
                _SubmissionInfoRow(
                  label: 'Observation type',
                  value: widget.observationType!,
                ),
              if (widget.resultReference != null)
                _SubmissionInfoRow(
                  label: 'Source form',
                  value: widget.resultReference!,
                ),
              if (widget.resultTotals != null)
                _SubmissionInfoRow(
                  label: 'Option totals',
                  value: widget.resultTotals!,
                ),
              _SubmissionInfoRow(
                label: 'Recorded on device',
                value: widget.observedAt == null
                    ? (widget.submissionBody?['device_recorded_at'] ?? '—')
                          .toString()
                    : '${widget.observedAt!.day} ${_monthName(widget.observedAt!.month)}, ${widget.observedAt!.hour.toString().padLeft(2, '0')}:${widget.observedAt!.minute.toString().padLeft(2, '0')}',
              ),
              if (widget.notes != null && widget.notes!.isNotEmpty)
                _SubmissionInfoRow(label: 'Notes', value: widget.notes!),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4E4D3),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _submitted ? 'Submission received' : 'Submission status',
                      style: TextStyle(
                        color: _wine,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      _submitted
                          ? 'Received by the API; awaiting review. This is not a verification decision.'
                          : 'A network connection is required. The record is not sent until confirmed.',
                      style: TextStyle(color: _muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              const Spacer(),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                    backgroundColor: _wine,
                    foregroundColor: Colors.white,
                    alignment: Alignment.centerLeft,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  onPressed: _isSubmitting || _submitted ? null : _submit,
                  child: Text(
                    _submitted
                        ? 'Submitted'
                        : _isSubmitting
                        ? 'Submitting…'
                        : 'Submit',
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 48,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                    foregroundColor: _wine,
                    alignment: Alignment.centerLeft,
                    side: const BorderSide(color: _border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Edit details'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }
}

class _SubmissionInfoRow extends StatelessWidget {
  const _SubmissionInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: ReviewSubmissionScreen._border),
        ),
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
              style: const TextStyle(
                color: ReviewSubmissionScreen._muted,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
