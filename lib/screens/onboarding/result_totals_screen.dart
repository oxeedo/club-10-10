import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/goep_api_service.dart';
import '../../theme/app_theme.dart';
import 'review_submission_screen.dart';

class ResultTotalsScreen extends StatefulWidget {
  const ResultTotalsScreen({
    required this.pollingUnitCode,
    required this.assignmentId,
    required this.assignmentVersion,
    required this.officeId,
    required this.candidateSetVersion,
    required this.candidateIds,
    required this.evidenceIds,
    required this.sourceFormReference,
    required this.ballotsCast,
    required this.validVotes,
    required this.rejectedBallots,
    super.key,
  });

  final String pollingUnitCode;
  final String assignmentId;
  final String assignmentVersion;
  final Object? officeId;
  final String candidateSetVersion;
  final List<String> candidateIds;
  final List<String> evidenceIds;
  final String sourceFormReference;
  final int ballotsCast;
  final int validVotes;
  final int rejectedBallots;

  @override
  State<ResultTotalsScreen> createState() => _ResultTotalsScreenState();
}

class _ResultTotalsScreenState extends State<ResultTotalsScreen> {
  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

  final _optionAController = TextEditingController();
  final _optionBController = TextEditingController();
  final _clientSubmissionId = GoepApiService.newOpaqueId();
  final _idempotencyKey = GoepApiService.newOpaqueId();
  final _recordedAt = DateTime.now().toUtc().toIso8601String();

  int get _optionTotal =>
      (int.tryParse(_optionAController.text) ?? 0) +
      (int.tryParse(_optionBController.text) ?? 0);

  @override
  void dispose() {
    _optionAController.dispose();
    _optionBController.dispose();
    super.dispose();
  }

  void _reviewResult() {
    final optionA = int.tryParse(_optionAController.text);
    final optionB = int.tryParse(_optionBController.text);
    if (optionA == null ||
        optionB == null ||
        _optionTotal != widget.validVotes ||
        widget.validVotes + widget.rejectedBallots != widget.ballotsCast ||
        widget.assignmentVersion.isEmpty ||
        widget.officeId == null ||
        widget.candidateSetVersion.isEmpty ||
        widget.candidateIds.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Check that the vote totals match the source figures.'),
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReviewSubmissionScreen(
          pollingUnitCode: widget.pollingUnitCode,
          observationType: 'Polling result record',
          resultReference: widget.sourceFormReference,
          resultTotals: '$_optionTotal votes',
          submissionType: 'result-record',
          idempotencyKey: _idempotencyKey,
          submissionBody: {
            'client_submission_id': _clientSubmissionId,
            'device_recorded_at': _recordedAt,
            'evidence_ids': widget.evidenceIds,
            'assignment_id': apiIdValue(widget.assignmentId),
            'assignment_version': widget.assignmentVersion,
            'office_id': apiIdValue(widget.officeId.toString()),
            'candidate_set_version': widget.candidateSetVersion,
            'source_form_reference': widget.sourceFormReference,
            'ballots_cast': widget.ballotsCast,
            'valid_votes': widget.validVotes,
            'rejected_ballots': widget.rejectedBallots,
            'candidate_votes': [
              {
                'candidate_id': apiIdValue(widget.candidateIds[0]),
                'votes': optionA,
              },
              {
                'candidate_id': apiIdValue(widget.candidateIds[1]),
                'votes': optionB,
              },
            ],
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
                'Result totals and review',
                style: TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Compare every total with the source form.',
                style: TextStyle(color: _muted, fontSize: 11),
              ),
              const SizedBox(height: 10),
              const _OptionLabel('Option 1 votes *'),
              const SizedBox(height: 3),
              _OptionInput(
                controller: _optionAController,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 6),
              const _OptionLabel('Option 2 votes *'),
              const SizedBox(height: 3),
              _OptionInput(
                controller: _optionBController,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 4),
              _TotalInfoRow(label: 'Option total', value: '$_optionTotal'),
              _TotalInfoRow(
                label: 'Valid + rejected',
                value: '${widget.validVotes + widget.rejectedBallots}',
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4E4D3),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Not an official declaration',
                      style: TextStyle(
                        color: _wine,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Odoo reviewers validate submissions. No automatic publishing.',
                      style: TextStyle(
                        color: _muted,
                        fontSize: 12,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              _TotalsButton(
                label: 'Review result',
                filled: true,
                onPressed: _reviewResult,
              ),
              const SizedBox(height: 6),
              _TotalsButton(
                label: 'Back to figures',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionLabel extends StatelessWidget {
  const _OptionLabel(this.label);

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

class _OptionInput extends StatelessWidget {
  const _OptionInput({required this.controller, required this.onChanged});

  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: onChanged,
        style: const TextStyle(color: _muted, fontSize: 11),
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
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
        ),
      ),
    );
  }
}

class _TotalInfoRow extends StatelessWidget {
  const _TotalInfoRow({required this.label, required this.value});

  static const _border = Color(0xFFE7CDB8);
  static const _muted = Color(0xFF76594D);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 5),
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

class _TotalsButton extends StatelessWidget {
  const _TotalsButton({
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
