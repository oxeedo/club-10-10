import 'package:flutter/material.dart';

import '../../services/goep_api_service.dart';
import '../../theme/app_theme.dart';
import 'applicant_details_screen.dart';

class ConsentAndPurposeScreen extends StatefulWidget {
  const ConsentAndPurposeScreen({super.key});

  @override
  State<ConsentAndPurposeScreen> createState() =>
      _ConsentAndPurposeScreenState();
}

class _ConsentAndPurposeScreenState extends State<ConsentAndPurposeScreen> {
  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

  static const _consentOptions = [
    'Not yet recorded',
    'I consent',
    'I do not consent',
  ];

  String _consentDecision = _consentOptions.first;
  final _api = GoepApiService();
  bool _isLoading = true;
  String? _error;
  String? _consentVersion;
  String? _scopeId;
  String _purpose = 'Information is used to review the application.';

  @override
  void initState() {
    super.initState();
    _loadConsent();
  }

  Future<void> _loadConsent() async {
    try {
      final response = await _api.getApplicationConsent();
      if (response.statusCode != 200) {
        throw StateError(apiErrorMessage(response));
      }
      final data = apiPayload(decodeApiObject(response));
      final scope = data['scope'];
      if (!mounted) return;
      setState(() {
        _consentVersion = (data['consent_version'] ?? data['version'])
            ?.toString();
        _scopeId =
            (data['scope_id'] ??
                    (scope is Map<String, dynamic> ? scope['id'] : null))
                ?.toString();
        _purpose =
            (data['purpose'] ?? data['text'] ?? data['description'])
                ?.toString() ??
            _purpose;
        if (_consentVersion == null || _scopeId == null) {
          _error =
              'The server did not provide the required consent version and scope.';
        }
      });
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

  void _recordConsent() {
    if (_consentDecision != 'I consent') {
      final message = _consentDecision == 'Not yet recorded'
          ? 'Select a consent decision to continue.'
          : 'Consent is required to continue the application.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
      return;
    }

    final consentVersion = _consentVersion;
    final scopeId = _scopeId;
    if (consentVersion == null || scopeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Consent information is unavailable.')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ApplicantDetailsScreen(
          consentVersion: consentVersion,
          scopeId: scopeId,
          consentedAt: DateTime.now().toUtc(),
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
                'Consent and purpose',
                style: TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Explain what the application is for.',
                style: TextStyle(color: _muted, fontSize: 11),
              ),
              const SizedBox(height: 12),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Data use',
                      style: TextStyle(
                        color: Color(0xFF3B211E),
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      _purpose,
                      style: const TextStyle(color: _muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Consent decision *',
                style: TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              DropdownButtonFormField<String>(
                value: _consentDecision,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 9,
                  ),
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
                ),
                icon: const Icon(Icons.keyboard_arrow_down, size: 16),
                style: const TextStyle(color: _muted, fontSize: 11),
                items: _consentOptions
                    .map(
                      (option) =>
                          DropdownMenuItem(value: option, child: Text(option)),
                    )
                    .toList(),
                onChanged: (decision) {
                  if (decision != null) {
                    setState(() => _consentDecision = decision);
                  }
                },
              ),
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: LinearProgressIndicator(),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.red, fontSize: 11),
                  ),
                ),
              if (_consentVersion != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Consent version: $_consentVersion',
                    style: const TextStyle(color: _muted, fontSize: 10),
                  ),
                ),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 7),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: _border)),
                ),
                child: const Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Notice',
                        style: TextStyle(
                          color: Color(0xFF3B211E),
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Version provided by Club 10:10',
                        style: TextStyle(color: _muted, fontSize: 11),
                      ),
                    ),
                  ],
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
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  onPressed: _isLoading || _error != null
                      ? null
                      : _recordConsent,
                  child: const Text(
                    'Record consent and continue',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(height: 6),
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
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    side: const BorderSide(color: _border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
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
