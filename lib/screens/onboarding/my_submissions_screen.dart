import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'outbox_screen.dart';
import 'submission_detail_screen.dart';

enum _SubmissionFilter { all, inReview, returned, closed }

class _Submission {
  const _Submission({
    required this.id,
    required this.title,
    required this.status,
    required this.reference,
    required this.filter,
  });

  final String id;
  final String title;
  final String status;
  final String reference;
  final _SubmissionFilter filter;
}

class MySubmissionsScreen extends StatefulWidget {
  const MySubmissionsScreen({super.key});

  @override
  State<MySubmissionsScreen> createState() => _MySubmissionsScreenState();
}

class _MySubmissionsScreenState extends State<MySubmissionsScreen> {
  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);

  List<_Submission> _submissions = [];
  _SubmissionFilter _filter = _SubmissionFilter.all;
  String? _selectedReference;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _submissions = const [
      _Submission(
        id: 'demo-1',
        title: 'Attendance item',
        status: 'In review',
        reference: 'DEMO-S012',
        filter: _SubmissionFilter.inReview,
      ),
      _Submission(
        id: 'demo-2',
        title: 'Field briefing',
        status: 'Returned',
        reference: 'DEMO-S011',
        filter: _SubmissionFilter.returned,
      ),
      _Submission(
        id: 'demo-3',
        title: 'System update',
        status: 'Closed',
        reference: 'DEMO-S010',
        filter: _SubmissionFilter.closed,
      ),
    ];
  }

  Future<void> _loadSubmissions() async {
    setState(() => _error = null);
  }

  List<_Submission> get _visibleSubmissions {
    if (_filter == _SubmissionFilter.all) return _submissions;
    return _submissions.where((item) => item.filter == _filter).toList();
  }

  void _openSubmission(_Submission submission) {
    final isReturned = submission.filter == _SubmissionFilter.returned;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SubmissionDetailScreen(
          reference: submission.reference,
          status: submission.status,
          timeline: isReturned ? 'Received → Returned' : 'Received',
        ),
      ),
    );
  }

  void _openOutbox() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OutboxScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final submissions = _visibleSubmissions;
    final selected = submissions.where(
      (item) => item.reference == _selectedReference,
    );
    final submissionToOpen = selected.isNotEmpty
        ? selected.first
        : submissions.isNotEmpty
        ? submissions.first
        : null;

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
                'My submissions',
                style: TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'See what Odoo has received.',
                style: TextStyle(color: _muted, fontSize: 11),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                    ? Center(
                        child: TextButton(
                          onPressed: _loadSubmissions,
                          child: Text(_error!),
                        ),
                      )
                    : submissions.isEmpty
                    ? const Center(child: Text('No submissions found.'))
                    : ListView(
                        children: [
                          Wrap(
                            spacing: 5,
                            children: [
                              _SubmissionFilterChip(
                                label: 'All',
                                selected: _filter == _SubmissionFilter.all,
                                onTap: () =>
                                    _selectFilter(_SubmissionFilter.all),
                              ),
                              _SubmissionFilterChip(
                                label: 'In review',
                                selected: _filter == _SubmissionFilter.inReview,
                                onTap: () =>
                                    _selectFilter(_SubmissionFilter.inReview),
                              ),
                              _SubmissionFilterChip(
                                label: 'Returned',
                                selected: _filter == _SubmissionFilter.returned,
                                onTap: () =>
                                    _selectFilter(_SubmissionFilter.returned),
                              ),
                              _SubmissionFilterChip(
                                label: 'Closed',
                                selected: _filter == _SubmissionFilter.closed,
                                onTap: () =>
                                    _selectFilter(_SubmissionFilter.closed),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ...submissions.map((submission) {
                            final isSelected =
                                submission.reference ==
                                submissionToOpen?.reference;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: _SubmissionCard(
                                submission: submission,
                                selected: isSelected,
                                onTap: () => setState(
                                  () =>
                                      _selectedReference = submission.reference,
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
              ),
              const SizedBox(height: 8),
              _SubmissionsButton(
                label: 'Open submission',
                filled: true,
                onPressed: submissionToOpen == null
                    ? null
                    : () => _openSubmission(submissionToOpen),
              ),
              const SizedBox(height: 6),
              _SubmissionsButton(
                label: 'Open device outbox',
                onPressed: _openOutbox,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _selectFilter(_SubmissionFilter filter) {
    setState(() {
      _filter = filter;
      _selectedReference = null;
    });
  }
}

class _SubmissionFilterChip extends StatelessWidget {
  const _SubmissionFilterChip({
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
      color: const Color(0xFFF4E4D3),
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
                  ? _MySubmissionsScreenState._wine
                  : _MySubmissionsScreenState._muted,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _SubmissionCard extends StatelessWidget {
  const _SubmissionCard({
    required this.submission,
    required this.selected,
    required this.onTap,
  });

  final _Submission submission;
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
                  ? const Color(0xFF8F292C)
                  : const Color(0xFFE7CDB8),
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.centerLeft,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                submission.title,
                style: const TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${submission.status} · ${submission.reference}',
                style: const TextStyle(
                  color: _MySubmissionsScreenState._muted,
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

class _SubmissionsButton extends StatelessWidget {
  const _SubmissionsButton({
    required this.label,
    required this.onPressed,
    this.filled = false,
  });

  final String label;
  final VoidCallback? onPressed;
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
                backgroundColor: _MySubmissionsScreenState._wine,
                foregroundColor: Colors.white,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              onPressed: onPressed,
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            )
          : OutlinedButton(
              style: OutlinedButton.styleFrom(
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
                foregroundColor: _MySubmissionsScreenState._wine,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                side: const BorderSide(color: Color(0xFFE7CDB8)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              onPressed: onPressed,
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
    );
  }
}
