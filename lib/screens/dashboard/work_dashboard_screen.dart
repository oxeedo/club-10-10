import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import 'field_tasks_screen.dart';
import 'all_work_modules_screen.dart';
import '../events/my_meetings_screen.dart';
import '../onboarding/reports_and_incidents_screen.dart';
import '../onboarding/volunteer_applications_screen.dart';

class WorkDashboardScreen extends StatelessWidget {
  const WorkDashboardScreen({super.key});

  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

  void _openVolunteerApplications(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/volunteer-applications'),
        builder: (_) => const VolunteerApplicationsScreen(),
      ),
    );
  }

  void _showUnavailableMessage(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('This workflow is not available yet.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final tileWidth = (MediaQuery.sizeOf(context).width - 56) / 2;
    final canTasks = authProvider.hasAnyCapability(const ['tasks', 'task']);
    final canMeetings = authProvider.hasAnyCapability(const [
      'meetings',
      'meeting',
      'attendance',
      'checkins',
    ]);
    final canReports = authProvider.hasAnyCapability(const [
      'reports',
      'report',
      'incidents',
      'incident',
      'field_reports',
    ]);
    final canVolunteerApplications = authProvider.hasAnyCapability(const [
      'volunteer',
      'volunteers',
      'volunteer_applications',
      'applications',
    ]);
    final canBenefits = authProvider.hasAnyCapability(const [
      'benefits',
      'benefit',
      'support',
      'receipts',
    ]);

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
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
                'Work',
                style: TextStyle(
                  color: AppTheme.primary,
                  fontSize: 27,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Only your approved workflows appear here.',
                style: TextStyle(color: _muted, fontSize: 11),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (canTasks)
                    _WorkTile(
                      width: tileWidth,
                      title: 'Assigned tasks',
                      subtitle: 'Review and update your tasks',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FieldTasksScreen(),
                        ),
                      ),
                    ),
                  if (canMeetings)
                    _WorkTile(
                      width: tileWidth,
                      title: 'Meetings & Attendance',
                      subtitle: 'Open assigned meetings',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          settings: const RouteSettings(name: '/my-meetings'),
                          builder: (_) => const MyMeetingsScreen(),
                        ),
                      ),
                    ),
                  if (canReports)
                    _WorkTile(
                      width: tileWidth,
                      title: 'Reports & Incidents',
                      subtitle: 'Submit an observation',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ReportsAndIncidentsScreen(),
                        ),
                      ),
                    ),
                  if (canVolunteerApplications)
                    _WorkTile(
                      width: tileWidth,
                      title: 'Volunteer Intake',
                      subtitle: 'Capture an application',
                      onTap: () => _openVolunteerApplications(context),
                    ),
                  if (canBenefits)
                    _WorkTile(
                      width: tileWidth,
                      title: 'Benefits & Support',
                      subtitle: 'Receipts and requests',
                      onTap: () => _showUnavailableMessage(context),
                    ),
                ],
              ),
              const Spacer(),
              _WorkButton(
                label: 'View submissions',
                filled: true,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AllWorkModulesScreen(),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              _WorkButton(
                label: 'More work tools',
                onPressed: () => _showUnavailableMessage(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorkTile extends StatelessWidget {
  const _WorkTile({
    required this.width,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.highlighted = false,
  });

  final double width;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final foreground = highlighted ? Colors.white : AppTheme.primary;

    return SizedBox(
      width: width,
      height: 72,
      child: Material(
        color: highlighted ? WorkDashboardScreen._wine : Colors.white,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              border: highlighted
                  ? null
                  : Border.all(color: WorkDashboardScreen._border),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 10,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: highlighted
                        ? Colors.white.withValues(alpha: 0.85)
                        : WorkDashboardScreen._muted,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WorkButton extends StatelessWidget {
  const _WorkButton({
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
      height: 34,
      child: filled
          ? ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: WorkDashboardScreen._wine,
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
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            )
          : OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: WorkDashboardScreen._wine,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                side: const BorderSide(color: WorkDashboardScreen._border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              onPressed: onPressed,
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
    );
  }
}
