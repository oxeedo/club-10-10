import 'package:flutter/material.dart';

import '../../services/goep_api_service.dart';
import '../../theme/app_theme.dart';
import 'support_request_screen.dart';

class ReceiptConfirmationScreen extends StatefulWidget {
  const ReceiptConfirmationScreen({
    super.key,
    required this.benefitId,
    required this.benefitVersion,
    required this.benefitLabel,
  });

  final String benefitId;
  final String benefitVersion;
  final String benefitLabel;

  @override
  State<ReceiptConfirmationScreen> createState() =>
      _ReceiptConfirmationScreenState();
}

class _ReceiptConfirmationScreenState extends State<ReceiptConfirmationScreen> {
  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);
  static const _outcomes = [
    'Received in full',
    'Partially received',
    'Not received',
  ];

  final _api = GoepApiService();
  final _noteController = TextEditingController();
  String _outcome = _outcomes.first;
  final _clientSubmissionId = GoepApiService.newOpaqueId();
  final _idempotencyKey = GoepApiService.newOpaqueId();
  final _recordedAt = DateTime.now().toUtc().toIso8601String();
  Map<String, dynamic>? _pendingBody;
  bool _isSubmitting = false;
  String? _error;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submitReceipt() async {
    setState(() {
      _isSubmitting = true;
      _error = null;
    });
    try {
      _pendingBody ??= {
        'client_submission_id': _clientSubmissionId,
        'device_recorded_at': _recordedAt,
        'benefit_id': apiIdValue(widget.benefitId),
        'benefit_version': widget.benefitVersion,
        'outcome': switch (_outcome) {
          'Partially received' => 'partial',
          'Not received' => 'not_received',
          _ => 'received_full',
        },
        'note': _noteController.text.trim(),
      };
      final response = await _api.submitBenefitReceipt(
        body: _pendingBody!,
        idempotencyKey: _idempotencyKey,
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw StateError(apiErrorMessage(response));
      }
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Receipt recorded'),
          content: const Text(
            'Your receipt was submitted. This does not indicate payment approval or verification.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Done'),
            ),
          ],
        ),
      );
      if (mounted) Navigator.pop(context);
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

  void _reviewConfirmation() {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/support-request'),
        builder: (_) => SupportRequestScreen(benefitId: widget.benefitId),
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
                'Confirm receipt',
                style: TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Confirm only what you received.',
                style: TextStyle(color: _muted, fontSize: 11),
              ),
              const SizedBox(height: 10),
              _ReceiptInfoRow(label: 'Benefit', value: widget.benefitLabel),
              const SizedBox(height: 3),
              const Text(
                'Receipt outcome *',
                style: TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              DropdownButtonFormField<String>(
                value: _outcome,
                decoration: _fieldDecoration(),
                icon: const Icon(Icons.keyboard_arrow_down, size: 16),
                style: const TextStyle(color: _muted, fontSize: 10),
                items: _outcomes
                    .map(
                      (outcome) => DropdownMenuItem(
                        value: outcome,
                        child: Text(outcome),
                      ),
                    )
                    .toList(),
                onChanged: _pendingBody == null
                    ? (outcome) {
                        if (outcome != null) {
                          setState(() => _outcome = outcome);
                        }
                      }
                    : null,
              ),
              const SizedBox(height: 6),
              const Text(
                'Note',
                style: TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              TextFormField(
                controller: _noteController,
                enabled: _pendingBody == null,
                style: const TextStyle(color: _muted, fontSize: 10),
                decoration: _fieldDecoration(hintText: 'Optional'),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              const SizedBox(height: 7),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4E4D3),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Not a payment approval',
                      style: TextStyle(
                        color: _wine,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'This confirms receipt only.',
                      style: TextStyle(color: _muted, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                height: 34,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _wine,
                    foregroundColor: Colors.white,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  onPressed: _isSubmitting ? null : _reviewConfirmation,
                  child: Text(
                    _isSubmitting ? 'Submitting…' : 'Review confirmation',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static InputDecoration _fieldDecoration({String? hintText}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: _muted, fontSize: 10),
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: _border),
        borderRadius: BorderRadius.circular(9),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: _wine),
        borderRadius: BorderRadius.circular(9),
      ),
    );
  }
}

class _ReceiptInfoRow extends StatelessWidget {
  const _ReceiptInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _ReceiptStyles.border)),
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
              style: const TextStyle(color: _ReceiptStyles.muted, fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }
}

abstract final class _ReceiptStyles {
  static const border = Color(0xFFE7CDB8);
  static const muted = Color(0xFF76594D);
}
