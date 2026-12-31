import 'package:flutter/material.dart';

import '../../services/goep_api_service.dart';
import '../../theme/app_theme.dart';
import '../benefits/benefits_support_screen.dart';

enum _ApplicationFilter { drafts, submitted, returned }

class _Application {
  const _Application({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.filter,
  });

  final String id;
  final String title;
  final String subtitle;
  final _ApplicationFilter filter;
}

class VolunteerApplicationsScreen extends StatefulWidget {
  const VolunteerApplicationsScreen({super.key});

  @override
  State<VolunteerApplicationsScreen> createState() =>
      _VolunteerApplicationsScreenState();
}

class _VolunteerApplicationsScreenState
    extends State<VolunteerApplicationsScreen> {
  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

  final _api = GoepApiService();
  List<Map<String, dynamic>> _applicationData = [];
  bool _isLoading = true;
  String? _error;
  _ApplicationFilter? _filter;
  String? _selectedApplicationId;

  @override
  void initState() {
    super.initState();
    _loadApplications();
  }

  Future<void> _loadApplications() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await _api.getApplications();
      if (response.statusCode != 200) {
        throw StateError(apiErrorMessage(response));
      }
      if (mounted) {
        setState(() => _applicationData = apiItems(decodeApiObject(response)));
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

  List<_Application> get _applications => _applicationData.map((item) {
    final status = (item['status'] ?? item['state'] ?? 'submitted')
        .toString()
        .toLowerCase();
    final filter = status.contains('return')
        ? _ApplicationFilter.returned
        : status.contains('draft')
        ? _ApplicationFilter.drafts
        : _ApplicationFilter.submitted;
    return _Application(
      id: (item['id'] ?? item['application_id'] ?? '').toString(),
      title: (item['title'] ?? item['full_name'] ?? 'Volunteer application')
          .toString(),
      subtitle: [
        if (item['reference'] != null) 'Ref ${item['reference']}',
        (item['status'] ?? item['state'] ?? 'Submitted').toString(),
      ].join(' · '),
      filter: filter,
    );
  }).toList();

  List<_Application> get _visibleApplications {
    final filter = _filter;
    if (filter == null) return _applications;
    return _applications.where((item) => item.filter == filter).toList();
  }

  void _selectFilter(_ApplicationFilter? filter) {
    setState(() {
      _filter = filter;
      final visible = _visibleApplications;
      if (visible.isNotEmpty &&
          !visible.any((item) => item.id == _selectedApplicationId)) {
        _selectedApplicationId = visible.first.id;
      }
    });
  }

  void _openSelectedApplication() {
    final selected = _applications.where(
      (item) => item.id == _selectedApplicationId,
    );
    if (selected.isEmpty) return;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(selected.first.title),
        content: Text(selected.first.subtitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _startApplication() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/benefits-support'),
        builder: (_) => const BenefitsSupportScreen(),
      ),
    );
    if (mounted) await _loadApplications();
  }

  @override
  Widget build(BuildContext context) {
    final applications = _visibleApplications;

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
                'Volunteer applications',
                style: TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Start or continue an intake application.',
                style: TextStyle(color: _muted, fontSize: 11),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 5,
                children: [
                  _ApplicationFilterChip(
                    label: 'Drafts',
                    selected: _filter == _ApplicationFilter.drafts,
                    onTap: () => _selectFilter(
                      _filter == _ApplicationFilter.drafts
                          ? null
                          : _ApplicationFilter.drafts,
                    ),
                  ),
                  _ApplicationFilterChip(
                    label: 'Submitted',
                    selected: _filter == _ApplicationFilter.submitted,
                    onTap: () => _selectFilter(
                      _filter == _ApplicationFilter.submitted
                          ? null
                          : _ApplicationFilter.submitted,
                    ),
                  ),
                  _ApplicationFilterChip(
                    label: 'Returned',
                    selected: _filter == _ApplicationFilter.returned,
                    onTap: () => _selectFilter(
                      _filter == _ApplicationFilter.returned
                          ? null
                          : _ApplicationFilter.returned,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else if (_error != null && _applicationData.isEmpty)
                Text(_error!, style: const TextStyle(color: Colors.red))
              else if (applications.isEmpty)
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: _border),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'No returned applications.',
                    style: TextStyle(color: _muted, fontSize: 11),
                  ),
                )
              else
                ...applications.map(
                  (application) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: _ApplicationCard(
                      application: application,
                      selected: application.id == _selectedApplicationId,
                      onTap: () => setState(
                        () => _selectedApplicationId = application.id,
                      ),
                    ),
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
                  onPressed: _startApplication,
                  child: const Text(
                    'New application',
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
                  onPressed: _openSelectedApplication,
                  child: const Text(
                    'Open submission',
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

class _ApplicationFilterChip extends StatelessWidget {
  const _ApplicationFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFF4E4D3) : const Color(0xFFFFF1E4),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? _VolunteerApplicationsScreenState._wine
                  : _VolunteerApplicationsScreenState._muted,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({
    required this.application,
    required this.selected,
    required this.onTap,
  });

  final _Application application;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected
                  ? _VolunteerApplicationsScreenState._wine
                  : _VolunteerApplicationsScreenState._border,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.centerLeft,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                application.title,
                style: const TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                application.subtitle,
                style: const TextStyle(
                  color: _VolunteerApplicationsScreenState._muted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
