import 'package:flutter/material.dart';

import '../../services/goep_api_service.dart';
import '../../theme/app_theme.dart';
import 'receipt_confirmation_screen.dart';
import 'support_request_screen.dart';

class BenefitDetailScreen extends StatefulWidget {
  const BenefitDetailScreen({super.key, required this.benefitId});

  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

  final String benefitId;

  @override
  State<BenefitDetailScreen> createState() => _BenefitDetailScreenState();
}

class _BenefitDetailScreenState extends State<BenefitDetailScreen> {
  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

  final _api = GoepApiService();
  Map<String, dynamic>? _benefit;
  String? _error;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBenefit();
  }

  Future<void> _loadBenefit() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await _api.getBenefit(widget.benefitId);
      if (response.statusCode != 200) {
        throw StateError(apiErrorMessage(response));
      }
      if (mounted)
        setState(() => _benefit = apiPayload(decodeApiObject(response)));
    } on Object catch (error) {
      if (mounted) {
        setState(
          () => _error = error.toString().replaceFirst('Bad state: ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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
                'Benefit detail',
                style: TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                (_benefit?['title'] ?? _benefit?['name'] ?? 'Demo supplies')
                    .toString(),
                style: const TextStyle(color: _muted, fontSize: 11),
              ),
              const SizedBox(height: 10),
              _BenefitDetailInfoRow(
                label: 'Reference',
                value: (_benefit?['reference'] ?? 'DEMO-B014').toString(),
              ),
              _BenefitDetailInfoRow(
                label: 'Quantity issued',
                value:
                    (_benefit?['quantity'] ??
                            _benefit?['amount'] ??
                            '2 kits')
                        .toString(),
              ),
              _BenefitDetailInfoRow(
                label: 'Status',
                value: (_benefit?['status'] ?? 'Receipt pending').toString(),
              ),
              if (_isLoading) const LinearProgressIndicator(),
              if (_error != null)
                TextButton(onPressed: _loadBenefit, child: Text(_error!)),
              const SizedBox(height: 6),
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
                      'Report a discrepancy',
                      style: TextStyle(
                        color: Color(0xFF3B211E),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'If this is not what you received, do not confirm it.',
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
                  onPressed: () => Navigator.push<void>(
                    context,
                    MaterialPageRoute<void>(
                      settings: const RouteSettings(
                        name: '/receipt-confirmation',
                      ),
                      builder: (_) => ReceiptConfirmationScreen(
                        benefitId: widget.benefitId,
                        benefitVersion: (_benefit?['version'] ?? '')
                            .toString(),
                        benefitLabel:
                            (_benefit?['title'] ??
                                    _benefit?['name'] ??
                                    'Demo supplies')
                                .toString(),
                      ),
                    ),
                  ),
                  child: const Text(
                    'Acknowledge receipt',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 34,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _wine,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    side: const BorderSide(color: _border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          SupportRequestScreen(benefitId: widget.benefitId),
                    ),
                  ),
                  child: const Text(
                    'Report discrepancy',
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
}

class _BenefitDetailInfoRow extends StatelessWidget {
  const _BenefitDetailInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: BenefitDetailScreen._border)),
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
                color: BenefitDetailScreen._muted,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
