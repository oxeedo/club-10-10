import 'package:flutter/material.dart';

import '../../services/goep_api_service.dart';
import '../../theme/app_theme.dart';
import '../benefits/benefits_support_screen.dart';

class ApplicantDetailsScreen extends StatefulWidget {
  const ApplicantDetailsScreen({
    required this.consentVersion,
    required this.scopeId,
    required this.consentedAt,
    super.key,
  });

  final String consentVersion;
  final String scopeId;
  final DateTime consentedAt;

  @override
  State<ApplicantDetailsScreen> createState() => _ApplicantDetailsScreenState();
}

class _ApplicantDetailsScreenState extends State<ApplicantDetailsScreen> {
  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _experienceController = TextEditingController();
  String _assignedArea = 'Demo ward A';
  final _api = GoepApiService();
  final _clientSubmissionId = GoepApiService.newOpaqueId();
  final _idempotencyKey = GoepApiService.newOpaqueId();
  final _recordedAt = DateTime.now().toUtc().toIso8601String();
  Map<String, dynamic>? _pendingBody;
  bool _isSubmitting = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  void _reviewApplication() {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/benefits-support'),
        builder: (_) => const BenefitsSupportScreen(),
      ),
    );
  }

  Future<void> _submitApplication() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isSubmitting) return;
    setState(() {
      _isSubmitting = true;
      _error = null;
    });
    try {
      _pendingBody ??= {
        'client_submission_id': _clientSubmissionId,
        'device_recorded_at': _recordedAt,
        'full_name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'scope_id': widget.scopeId,
        'consent_version': widget.consentVersion,
        'consent_granted': true,
        'consented_at': widget.consentedAt.toIso8601String(),
      };
      final response = await _api.submitVolunteerApplication(
        body: _pendingBody!,
        idempotencyKey: _idempotencyKey,
      );
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw StateError(apiErrorMessage(response));
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Application receipt stored; review is pending.'),
        ),
      );
      Navigator.of(context).popUntil((route) => route.isFirst);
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
                  'Applicant details',
                  style: TextStyle(
                    color: Color(0xFF3B211E),
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Enter only the approved intake fields.',
                  style: TextStyle(color: _muted, fontSize: 11),
                ),
                const SizedBox(height: 10),
                const _ApplicantFieldLabel('Full name *'),
                const SizedBox(height: 3),
                TextFormField(
                  controller: _nameController,
                  enabled: _pendingBody == null,
                  style: const TextStyle(color: _muted, fontSize: 11),
                  decoration: _fieldDecoration(),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter the applicant’s full name'
                      : null,
                ),
                const SizedBox(height: 6),
                const _ApplicantFieldLabel('Phone number *'),
                const SizedBox(height: 3),
                TextFormField(
                  controller: _phoneController,
                  enabled: _pendingBody == null,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(color: _muted, fontSize: 11),
                  decoration: _fieldDecoration(hintText: '+234 ••• ••• ••••'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter a phone number'
                      : null,
                ),
                const SizedBox(height: 6),
                const _ApplicantFieldLabel('Assigned area *'),
                const SizedBox(height: 3),
                DropdownButtonFormField<String>(
                  initialValue: _assignedArea,
                  decoration: _fieldDecoration(),
                  style: const TextStyle(color: _muted, fontSize: 11),
                  items: const [
                    DropdownMenuItem(
                      value: 'Demo ward A',
                      child: Text('Demo ward A'),
                    ),
                    DropdownMenuItem(
                      value: 'Demo ward B',
                      child: Text('Demo ward B'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _assignedArea = value);
                  },
                ),
                const SizedBox(height: 6),
                const _ApplicantFieldLabel('Relevant experience'),
                const SizedBox(height: 3),
                TextFormField(
                  controller: _experienceController,
                  enabled: _pendingBody == null,
                  style: const TextStyle(color: _muted, fontSize: 11),
                  decoration: _fieldDecoration(
                    hintText: 'Optional if approved',
                  ),
                ),
                const SizedBox(height: 6),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _error!,
                      style: const TextStyle(color: Colors.red, fontSize: 11),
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
                    onPressed: _reviewApplication,
                    child: const Text(
                      'Review application',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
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
                      'Back to consent',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static InputDecoration _fieldDecoration({String? hintText}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: _muted, fontSize: 11),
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
      errorBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.red),
        borderRadius: BorderRadius.circular(9),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.red),
        borderRadius: BorderRadius.circular(9),
      ),
    );
  }
}

class _ApplicantFieldLabel extends StatelessWidget {
  const _ApplicantFieldLabel(this.label);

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
