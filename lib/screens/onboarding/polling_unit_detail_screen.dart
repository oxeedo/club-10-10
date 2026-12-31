import 'package:flutter/material.dart';

import '../../services/goep_api_service.dart';
import '../../theme/app_theme.dart';
import 'new_incident_screen.dart';
import 'polling_observation_screen.dart';
import 'result_record_screen.dart';

class PollingUnitDetailScreen extends StatefulWidget {
  const PollingUnitDetailScreen({
    required this.assignmentId,
    required this.unitName,
    required this.unitCode,
    super.key,
  });

  final String assignmentId;
  final String unitName;
  final String unitCode;

  @override
  State<PollingUnitDetailScreen> createState() =>
      _PollingUnitDetailScreenState();
}

class _PollingUnitDetailScreenState extends State<PollingUnitDetailScreen> {
  static const _background = Color(0xFFFFF8EE);
  static const _muted = Color(0xFF76594D);
  final _api = GoepApiService();
  Map<String, dynamic>? _assignment;
  List<Map<String, dynamic>> _contests = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAssignment();
  }

  Future<void> _loadAssignment() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await _api.getPollingAssignment(widget.assignmentId);
      if (response.statusCode != 200) {
        throw StateError(apiErrorMessage(response));
      }
      final assignment = apiPayload(decodeApiObject(response));
      final contestsResponse = await _api.getAssignmentContests(
        widget.assignmentId,
      );
      if (contestsResponse.statusCode != 200) {
        throw StateError(apiErrorMessage(contestsResponse));
      }
      if (mounted) {
        setState(() {
          _assignment = assignment;
          _contests = apiItems(decodeApiObject(contestsResponse));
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
                'Polling unit detail',
                style: TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                '${widget.unitName} · ${widget.unitCode}',
                style: const TextStyle(color: _muted, fontSize: 11),
              ),
              const SizedBox(height: 10),
              _DetailInfoRow(
                label: 'Election',
                value:
                    (_assignment?['election_name'] ??
                            _assignment?['election'] ??
                            '—')
                        .toString(),
              ),
              _DetailInfoRow(
                label: 'Reporting status',
                value: (_assignment?['status'] ?? '—').toString(),
              ),
              if (_isLoading) const LinearProgressIndicator(),
              if (_error != null)
                TextButton(onPressed: _loadAssignment, child: Text(_error!)),
              if (_contests.isNotEmpty)
                ..._contests.map(
                  (contest) => _DetailInfoRow(
                    label: 'Contest',
                    value:
                        (contest['name'] ??
                                contest['title'] ??
                                contest['id'] ??
                                'Contest')
                            .toString(),
                  ),
                ),
              const SizedBox(height: 7),
              const _DetailActionCard(
                title: 'Observation',
                subtitle: 'Record a factual observation',
              ),
              const SizedBox(height: 7),
              const _DetailActionCard(
                title: 'Result record',
                subtitle: 'Transcribe an authorized source form',
              ),
              const Spacer(),
              _DetailButton(
                label: 'Record observation',
                filled: true,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PollingObservationScreen(
                        pollingUnitCode: widget.unitCode,
                        assignmentId: widget.assignmentId,
                        assignmentVersion:
                            (_assignment?['assignment_version'] ??
                                    _assignment?['version'])
                                ?.toString() ??
                            '',
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 6),
              _DetailButton(
                label: 'Enter result',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ResultRecordScreen(
                        pollingUnitCode: widget.unitCode,
                        assignmentId: widget.assignmentId,
                        assignmentVersion:
                            (_assignment?['assignment_version'] ??
                                    _assignment?['version'])
                                ?.toString() ??
                            '',
                        officeId:
                            _assignment?['office_id'] ??
                            (_assignment?['office'] is Map
                                ? (_assignment!['office'] as Map)['id']
                                : null),
                        candidateSetVersion:
                            (_assignment?['candidate_set_version'] ??
                                    (_assignment?['candidate_set'] is Map
                                        ? (_assignment!['candidate_set']
                                              as Map)['version']
                                        : null))
                                ?.toString() ??
                            '',
                        candidateIds: _contests
                            .map(
                              (contest) =>
                                  contest['candidate_id'] ?? contest['id'],
                            )
                            .whereType<Object>()
                            .map((id) => id.toString())
                            .toList(growable: false),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 6),
              _DetailButton(
                label: 'Report incident',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => NewIncidentScreen(
                        pollingUnitCode: widget.unitCode,
                        assignmentId: widget.assignmentId,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailInfoRow extends StatelessWidget {
  const _DetailInfoRow({required this.label, required this.value});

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

class _DetailActionCard extends StatelessWidget {
  const _DetailActionCard({required this.title, required this.subtitle});

  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF3B211E),
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(subtitle, style: const TextStyle(color: _muted, fontSize: 11)),
        ],
      ),
    );
  }
}

class _DetailButton extends StatelessWidget {
  const _DetailButton({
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
