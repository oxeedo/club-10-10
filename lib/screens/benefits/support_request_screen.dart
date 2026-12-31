import 'package:flutter/material.dart';

import '../../services/goep_api_service.dart';
import '../../theme/app_theme.dart';

class SupportRequestScreen extends StatefulWidget {
  const SupportRequestScreen({super.key, this.benefitId});

  final String? benefitId;

  @override
  State<SupportRequestScreen> createState() => _SupportRequestScreenState();
}

class _SupportRequestScreenState extends State<SupportRequestScreen> {
  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);
  final _api = GoepApiService();
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _clientSubmissionId = GoepApiService.newOpaqueId();
  final _idempotencyKey = GoepApiService.newOpaqueId();
  final _recordedAt = DateTime.now().toUtc().toIso8601String();
  List<Map<String, dynamic>> _categories = [];
  String? _categoryId;
  Map<String, dynamic>? _pendingBody;
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final response = await _api.getSupportCategories();
      if (response.statusCode != 200) {
        throw StateError(apiErrorMessage(response));
      }
      if (mounted) {
        setState(() {
          _categories = apiItems(decodeApiObject(response));
          if (_categories.isNotEmpty) {
            _categoryId =
                (_categories.first['id'] ?? _categories.first['category_id'])
                    .toString();
          }
        });
      }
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
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate() || _categoryId == null) return;
    setState(() {
      _isSubmitting = true;
      _error = null;
    });
    try {
      _pendingBody ??= {
        'client_submission_id': _clientSubmissionId,
        'device_recorded_at': _recordedAt,
        'category_id': apiIdValue(_categoryId!),
        if (widget.benefitId != null)
          'benefit_id': apiIdValue(widget.benefitId!),
        'description': _descriptionController.text.trim(),
      };
      final response = await _api.submitSupportRequest(
        body: _pendingBody!,
        idempotencyKey: _idempotencyKey,
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw StateError(apiErrorMessage(response));
      }
      if (mounted) {
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Request submitted'),
            content: const Text(
              'Your support request has been submitted for review.',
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
                  'Support request',
                  style: TextStyle(
                    color: Color(0xFF3B211E),
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Describe what needs attention.',
                  style: TextStyle(color: _muted, fontSize: 11),
                ),
                const SizedBox(height: 10),
                const _SupportRequestLabel('Category *'),
                const SizedBox(height: 3),
                if (_isLoading)
                  const LinearProgressIndicator()
                else if (_categories.isEmpty)
                  Text(_error ?? 'No support categories are available.')
                else
                  DropdownButtonFormField<String>(
                    value: _categoryId,
                    key: ValueKey(_categoryId),
                    decoration: _fieldDecoration(),
                    icon: const Icon(Icons.keyboard_arrow_down, size: 16),
                    style: const TextStyle(color: _muted, fontSize: 10),
                    items: _categories.map((category) {
                      final id = (category['id'] ?? category['category_id'])
                          .toString();
                      return DropdownMenuItem(
                        value: id,
                        child: Text(
                          (category['name'] ?? category['label'] ?? id)
                              .toString(),
                        ),
                      );
                    }).toList(),
                    onChanged: _pendingBody == null
                        ? (categoryId) {
                            if (categoryId != null) {
                              setState(() => _categoryId = categoryId);
                            }
                          }
                        : null,
                  ),
                const SizedBox(height: 4),
                _SupportRequestInfoRow(
                  label: 'Linked benefit',
                  value: widget.benefitId ?? 'DEMO-B014',
                ),
                const SizedBox(height: 4),
                const _SupportRequestLabel('Description *'),
                const SizedBox(height: 3),
                TextFormField(
                  controller: _descriptionController,
                  enabled: _pendingBody == null,
                  style: const TextStyle(color: _muted, fontSize: 10),
                  decoration: _fieldDecoration(
                    hintText: 'Explain the difference or request',
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter a description'
                      : null,
                ),
                const SizedBox(height: 6),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      _error!,
                      style: const TextStyle(color: Colors.red),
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
                    onPressed: _isSubmitting || _categories.isEmpty
                        ? null
                        : _submitRequest,
                    child: Text(
                      _isSubmitting ? 'Submitting…' : 'Submit request',
                      style: TextStyle(
                        fontSize: 11,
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

class _SupportRequestLabel extends StatelessWidget {
  const _SupportRequestLabel(this.label);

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

class _SupportRequestInfoRow extends StatelessWidget {
  const _SupportRequestInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _SupportRequestStyles.border)),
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
                color: _SupportRequestStyles.muted,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

abstract final class _SupportRequestStyles {
  static const border = Color(0xFFE7CDB8);
  static const muted = Color(0xFF76594D);
}
