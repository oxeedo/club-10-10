import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'my_submissions_screen.dart';
import 'new_field_report_screen.dart';
import 'new_incident_screen.dart';

class ReportsAndIncidentsScreen extends StatelessWidget {
  const ReportsAndIncidentsScreen({
    this.pollingUnitCode = '',
    this.assignmentId,
    super.key,
  });

  final String pollingUnitCode;
  final String? assignmentId;

  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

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
                'Reports and incidents',
                style: TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Choose the type of field entry.',
                style: TextStyle(color: _muted, fontSize: 12),
              ),
              const SizedBox(height: 16),
              _ReportOption(
                title: 'Field report',
                description: 'Routine updates and observations',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => NewFieldReportScreen(
                        assignmentId: assignmentId,
                        pollingUnitCode: pollingUnitCode,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              _ReportOption(
                title: 'Incident report',
                description: 'Record a safety or operational incident',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => NewIncidentScreen(
                        assignmentId: assignmentId,
                        pollingUnitCode: pollingUnitCode,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              _ReportOption(
                title: 'My submissions',
                description: 'Track reports already sent',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MySubmissionsScreen(),
                    ),
                  );
                },
              ),
              const Spacer(),
              _ReportsButton(
                label: 'New field report',
                filled: true,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => NewFieldReportScreen(
                        assignmentId: assignmentId,
                        pollingUnitCode: pollingUnitCode,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              _ReportsButton(
                label: 'New incident',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => NewIncidentScreen(
                        assignmentId: assignmentId,
                        pollingUnitCode: pollingUnitCode,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              _ReportsButton(
                label: 'My submissions',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MySubmissionsScreen(),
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

class _ReportOption extends StatelessWidget {
  const _ReportOption({
    required this.title,
    required this.description,
    required this.onTap,
  });

  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: ReportsAndIncidentsScreen._border),
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.centerLeft,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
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
            const SizedBox(height: 3),
            Text(
              description,
              style: const TextStyle(
                color: ReportsAndIncidentsScreen._muted,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportsButton extends StatelessWidget {
  const _ReportsButton({
    required this.label,
    required this.onPressed,
    this.filled = false,
  });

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
                backgroundColor: ReportsAndIncidentsScreen._wine,
                foregroundColor: Colors.white,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 12),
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
                foregroundColor: ReportsAndIncidentsScreen._wine,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                side: const BorderSide(
                  color: ReportsAndIncidentsScreen._border,
                ),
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
