import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'polling_unit_detail_screen.dart';

class AssignedPollingUnitsScreen extends StatefulWidget {
  const AssignedPollingUnitsScreen({super.key});

  @override
  State<AssignedPollingUnitsScreen> createState() =>
      _AssignedPollingUnitsScreenState();
}

class _AssignedPollingUnitsScreenState
    extends State<AssignedPollingUnitsScreen> {
  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);

  final List<Map<String, dynamic>> _assignments = const [
    {
      'id': 'demo-unit-1',
      'polling_unit_name': 'Demo ward A',
      'polling_unit_code': 'PU-001',
      'status': 'Assigned',
    },
    {
      'id': 'demo-unit-2',
      'polling_unit_name': 'Community hall',
      'polling_unit_code': 'PU-002',
      'status': 'Assigned',
    },
  ];
  String? _selectedAssignmentId = 'demo-unit-1';

  Map<String, dynamic>? get _selectedAssignment {
    for (final assignment in _assignments) {
      if ((assignment['id'] ?? assignment['assignment_id']).toString() ==
          _selectedAssignmentId) {
        return assignment;
      }
    }
    return null;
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
                'Assigned polling units',
                style: TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Read-only assignment list.',
                style: TextStyle(color: _muted, fontSize: 11),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView(
                  children: _assignments.map((assignment) {
                    final id = (assignment['id'] ?? assignment['assignment_id'])
                        .toString();
                    final unit = assignment['polling_unit'];
                    final unitMap = unit is Map<String, dynamic> ? unit : null;
                    final title =
                        (assignment['polling_unit_name'] ??
                                unitMap?['name'] ??
                                assignment['title'] ??
                                assignment['name'] ??
                                'Assigned polling unit')
                            .toString();
                    final code =
                        (assignment['polling_unit_code'] ??
                                unitMap?['code'] ??
                                assignment['unit_code'] ??
                                id)
                            .toString();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: _PollingUnitTile(
                        title: title,
                        subtitle:
                            '$code · ${(assignment['status'] ?? 'Assigned')}',
                        selected: id == _selectedAssignmentId,
                        onTap: () => setState(() => _selectedAssignmentId = id),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 8),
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
                  onPressed: _selectedAssignment == null
                      ? null
                      : () {
                          final assignment = _selectedAssignment!;
                          final unit = assignment['polling_unit'];
                          final unitMap = unit is Map<String, dynamic>
                              ? unit
                              : null;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PollingUnitDetailScreen(
                                assignmentId: (_selectedAssignmentId!)
                                    .toString(),
                                unitName:
                                    (assignment['polling_unit_name'] ??
                                            unitMap?['name'] ??
                                            assignment['title'] ??
                                            assignment['name'] ??
                                            'Polling unit')
                                        .toString(),
                                unitCode:
                                    (assignment['polling_unit_code'] ??
                                            unitMap?['code'] ??
                                            assignment['unit_code'] ??
                                            _selectedAssignmentId)
                                        .toString(),
                              ),
                            ),
                          );
                        },
                  child: const Text(
                    'Open polling unit',
                    style: TextStyle(fontSize: 11),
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

class _PollingUnitTile extends StatelessWidget {
  const _PollingUnitTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);
  static const _wine = Color(0xFF8F292C);

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(color: selected ? _wine : _border),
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
              Text(
                subtitle,
                style: const TextStyle(color: _muted, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
