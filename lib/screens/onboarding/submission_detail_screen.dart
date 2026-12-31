import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'amend_returned_entry_screen.dart';

class SubmissionDetailScreen extends StatefulWidget {
  const SubmissionDetailScreen({
    required this.reference,
    required this.status,
    required this.timeline,
    this.submissionId,
    super.key,
  });

  final String reference;
  final String status;
  final String timeline;
  final String? submissionId;

  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

  @override
  State<SubmissionDetailScreen> createState() => _SubmissionDetailScreenState();
}

class _SubmissionDetailScreenState extends State<SubmissionDetailScreen> {
  Map<String, dynamic>? _submission;
  String? _error;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _submission = {
      'id': widget.submissionId ?? 'DEMO-S012',
      'reference': widget.reference,
      'status': widget.status,
      'timeline': widget.timeline,
    };
  }

  Future<void> _loadSubmission() async {
    setState(() => _error = null);
  }

  void _editReturnedEntry() {
    final rawReplacementData =
        _submission?['replacement_data'] ??
        _submission?['data'] ??
        _submission?['payload'];
    final replacementData = rawReplacementData is Map<String, dynamic>
        ? rawReplacementData
        : const <String, dynamic>{};
    final expectedVersion =
        _submission?['version'] ?? _submission?['expected_version'];
    final replacementKind =
        (_submission?['kind'] ??
                _submission?['submission_type'] ??
                _submission?['type'] ??
                'attendance')
            .toString();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AmendReturnedEntryScreen(
          reference: widget.reference,
          submissionId: widget.submissionId,
          expectedVersion: expectedVersion,
          replacementKind: replacementKind,
          replacementData: replacementData,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final status =
        (_submission?['status'] ?? _submission?['state'] ?? widget.status)
            .toString();
    final feedback =
        (_submission?['feedback'] ??
                _submission?['reviewer_feedback'] ??
                'No reviewer feedback returned.')
            .toString();
    return Scaffold(
      backgroundColor: SubmissionDetailScreen._background,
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
              const SizedBox(height: 8),
              const Text(
                'Submission detail',
                style: TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Reference ${widget.reference}',
                style: const TextStyle(
                  color: SubmissionDetailScreen._muted,
                  fontSize: 11,
                ),
              ),
              if (_isLoading) const LinearProgressIndicator(),
              if (_error != null)
                TextButton(onPressed: _loadSubmission, child: Text(_error!)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4E4D3),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      status,
                      style: const TextStyle(
                        color: SubmissionDetailScreen._wine,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _submission == null
                          ? 'Server status not yet fetched'
                          : 'Response received from Odoo',
                      style: const TextStyle(
                        color: SubmissionDetailScreen._muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              _SubmissionInfoRow(
                label: 'Received at',
                value:
                    (_submission?['received_at'] ??
                            _submission?['created_at'] ??
                            '—')
                        .toString(),
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: SubmissionDetailScreen._border),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Timeline',
                      style: TextStyle(
                        color: Color(0xFF3B211E),
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      (_submission?['timeline'] ?? widget.timeline).toString(),
                      style: const TextStyle(
                        color: SubmissionDetailScreen._muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: SubmissionDetailScreen._border),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Reviewer feedback',
                      style: TextStyle(
                        color: Color(0xFF3B211E),
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      feedback,
                      style: const TextStyle(
                        color: SubmissionDetailScreen._muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (status.toLowerCase().contains('return'))
                _SubmissionDetailButton(
                  label: 'Edit returned entry',
                  filled: true,
                  onPressed: _editReturnedEntry,
                ),
              const SizedBox(height: 6),
              _SubmissionDetailButton(
                label: 'Back to submissions',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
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
          bottom: BorderSide(color: SubmissionDetailScreen._border),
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
                color: SubmissionDetailScreen._muted,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubmissionDetailButton extends StatelessWidget {
  const _SubmissionDetailButton({
    required this.label,
    required this.onPressed,
    this.filled = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final ButtonStyle style = filled
        ? ElevatedButton.styleFrom(
            textStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
            backgroundColor: SubmissionDetailScreen._wine,
            foregroundColor: Colors.white,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9),
            ),
          )
        : OutlinedButton.styleFrom(
            textStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
            foregroundColor: SubmissionDetailScreen._wine,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            side: const BorderSide(color: SubmissionDetailScreen._border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9),
            ),
          );
    return SizedBox(
      height: 48,
      child: filled
          ? ElevatedButton(
              style: style,
              onPressed: onPressed,
              child: Text(label),
            )
          : OutlinedButton(
              style: style,
              onPressed: onPressed,
              child: Text(label),
            ),
    );
  }
}
