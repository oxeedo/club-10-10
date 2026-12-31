import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';
import 'add_evidence_screen.dart';
import 'result_totals_screen.dart';

class ResultRecordScreen extends StatefulWidget {
  const ResultRecordScreen({
    required this.pollingUnitCode,
    required this.assignmentId,
    required this.assignmentVersion,
    required this.officeId,
    required this.candidateSetVersion,
    required this.candidateIds,
    super.key,
  });

  final String pollingUnitCode;
  final String assignmentId;
  final String assignmentVersion;
  final Object? officeId;
  final String candidateSetVersion;
  final List<String> candidateIds;

  @override
  State<ResultRecordScreen> createState() => _ResultRecordScreenState();
}

class _ResultRecordScreenState extends State<ResultRecordScreen> {
  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

  final _sourceReferenceController = TextEditingController();
  final _ballotsCastController = TextEditingController();
  final _validVotesController = TextEditingController();
  final _rejectedBallotsController = TextEditingController();
  final List<String> _evidenceIds = [];

  @override
  void dispose() {
    _sourceReferenceController.dispose();
    _ballotsCastController.dispose();
    _validVotesController.dispose();
    _rejectedBallotsController.dispose();
    super.dispose();
  }

  void _enterOptionTotals() {
    if (_evidenceIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add an authorized source-form evidence file.'),
        ),
      );
      return;
    }
    final ballotsCast = int.tryParse(_ballotsCastController.text);
    final validVotes = int.tryParse(_validVotesController.text);
    final rejectedBallots = int.tryParse(_rejectedBallotsController.text);
    if (_sourceReferenceController.text.trim().isEmpty ||
        ballotsCast == null ||
        validVotes == null ||
        rejectedBallots == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Complete the source reference and counts.'),
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultTotalsScreen(
          pollingUnitCode: widget.pollingUnitCode,
          assignmentId: widget.assignmentId,
          assignmentVersion: widget.assignmentVersion,
          officeId: widget.officeId,
          candidateSetVersion: widget.candidateSetVersion,
          candidateIds: widget.candidateIds,
          evidenceIds: _evidenceIds,
          sourceFormReference: _sourceReferenceController.text,
          ballotsCast: ballotsCast,
          validVotes: validVotes,
          rejectedBallots: rejectedBallots,
        ),
      ),
    );
  }

  Future<void> _addEvidence() async {
    final evidenceId = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const AddEvidenceScreen()),
    );
    if (!mounted || evidenceId == null) return;
    setState(() => _evidenceIds.add(evidenceId));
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
                'Enter result record',
                style: TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Transcribe the figures from the source form.',
                style: TextStyle(color: _muted, fontSize: 11),
              ),
              const SizedBox(height: 10),
              _ResultInfoRow(
                label: 'Polling unit',
                value: widget.pollingUnitCode,
              ),
              const SizedBox(height: 3),
              const _ResultFieldLabel('Source form ref *'),
              const SizedBox(height: 3),
              _ResultTextField(
                controller: _sourceReferenceController,
                keyboardType: TextInputType.text,
              ),
              const SizedBox(height: 6),
              const _ResultFieldLabel('Ballots cast *'),
              const SizedBox(height: 3),
              _ResultTextField(
                controller: _ballotsCastController,
                keyboardType: TextInputType.number,
                numeric: true,
              ),
              const SizedBox(height: 6),
              const _ResultFieldLabel('Valid votes *'),
              const SizedBox(height: 3),
              _ResultTextField(
                controller: _validVotesController,
                keyboardType: TextInputType.number,
                numeric: true,
              ),
              const SizedBox(height: 6),
              const _ResultFieldLabel('Rejected ballots *'),
              const SizedBox(height: 3),
              _ResultTextField(
                controller: _rejectedBallotsController,
                keyboardType: TextInputType.number,
                numeric: true,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: _border),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Votes by option',
                      style: TextStyle(
                        color: Color(0xFF3B211E),
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Configure rows from the approved result form.',
                      style: TextStyle(color: _muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              _ResultButton(
                label: _evidenceIds.isEmpty
                    ? 'Add source evidence'
                    : 'Evidence added (${_evidenceIds.length})',
                onPressed: _addEvidence,
              ),
              const SizedBox(height: 6),
              _ResultButton(
                label: 'Enter option totals',
                filled: true,
                onPressed: _enterOptionTotals,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultInfoRow extends StatelessWidget {
  const _ResultInfoRow({required this.label, required this.value});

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

class _ResultFieldLabel extends StatelessWidget {
  const _ResultFieldLabel(this.label);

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

class _ResultTextField extends StatelessWidget {
  const _ResultTextField({
    required this.controller,
    required this.keyboardType,
    this.numeric = false,
  });

  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

  final TextEditingController controller;
  final TextInputType keyboardType;
  final bool numeric;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: numeric
            ? [FilteringTextInputFormatter.digitsOnly]
            : null,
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

class _ResultButton extends StatelessWidget {
  const _ResultButton({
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
