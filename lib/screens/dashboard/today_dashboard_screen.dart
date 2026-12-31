import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import 'field_tasks_screen.dart';
import '../onboarding/outbox_screen.dart';
import '../onboarding/reports_and_incidents_screen.dart';
import '../onboarding/assigned_polling_units_screen.dart';
import '../events/my_meetings_screen.dart';

class TodayDashboardScreen extends StatefulWidget {
  const TodayDashboardScreen({super.key});

  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

  @override
  State<TodayDashboardScreen> createState() => _TodayDashboardScreenState();
}

class _TodayDashboardScreenState extends State<TodayDashboardScreen> {
  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);
  Map<String, dynamic>? _today;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _today = const {
      'date': 'Today',
      'scope': 'Your assigned field scope',
      'summary': 'Live field-work data',
    };
  }

  Future<void> _loadToday() async {
    return;
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final today = _today ?? const <String, dynamic>{};
    final dateText =
        today['date']?.toString() ??
        DateFormat('EEEE, d MMMM').format(DateTime.now());
    final scopeText =
        (today['scope'] ?? today['location'] ?? today['unit_name'])
            ?.toString() ??
        'Your assigned field scope';
    final tileWidth = (MediaQuery.sizeOf(context).width - 56) / 2;
    final canMeetings = authProvider.hasAnyCapability(const [
      'meetings',
      'meeting',
      'attendance',
      'checkins',
    ]);
    final canTasks = authProvider.hasAnyCapability(const ['tasks', 'task']);
    final canReports = authProvider.hasAnyCapability(const [
      'reports',
      'report',
      'incidents',
      'incident',
      'field_reports',
    ]);
    final canElection = authProvider.hasAnyCapability(const [
      'election_operations',
      'election',
      'elections',
      'polling',
      'assigned_polling_units',
    ]);
    final canOutbox = authProvider.hasAnyCapability(const [
      'outbox',
      'submissions',
      'submission',
      'drafts',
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
                'Today',
                style: TextStyle(
                  color: AppTheme.primary,
                  fontSize: 27,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '$dateText  •  $scopeText',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: _muted, fontSize: 11),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4E4D3),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isLoading
                          ? 'Loading your day...'
                          : _error != null
                          ? 'Today is unavailable'
                          : 'Connected to GOEP',
                      style: TextStyle(
                        color: _wine,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      _error ??
                          today['summary']?.toString() ??
                          today['last_synced_at']?.toString() ??
                          'Live field-work data',
                      style: const TextStyle(color: _muted, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _DashboardTile(
                    width: tileWidth,
                    title: 'Meetings',
                    subtitle: 'Open your meetings',
                    onTap: () => _openIfAllowed(
                      context,
                      canMeetings,
                      const MyMeetingsScreen(),
                    ),
                  ),
                  _DashboardTile(
                    width: tileWidth,
                    title: 'Election operations',
                    subtitle: 'Assigned polling units',
                    highlighted: true,
                    onTap: () => _openIfAllowed(
                      context,
                      canElection,
                      const AssignedPollingUnitsScreen(),
                    ),
                  ),
                  _DashboardTile(
                    width: tileWidth,
                    title: 'Assigned tasks',
                    subtitle: 'Review your field work',
                    onTap: () => _openIfAllowed(
                      context,
                      canTasks,
                      const FieldTasksScreen(),
                    ),
                  ),
                  _DashboardTile(
                    width: tileWidth,
                    title: 'Reports & Incidents',
                    subtitle: 'Capture a field entry',
                    onTap: () =>
                        _open(context, const ReportsAndIncidentsScreen()),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 9,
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
                      'Sync and drafts',
                      style: TextStyle(
                        color: AppTheme.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      canOutbox
                          ? '1 item waiting to send'
                          : 'No data available for this account.',
                      style: const TextStyle(color: _muted, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _wine,
                    foregroundColor: Colors.white,
                    alignment: Alignment.centerLeft,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  onPressed: () =>
                      _openIfAllowed(context, canOutbox, const OutboxScreen()),
                  child: const Text(
                    'View outbox',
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

  static void _open(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  static void _openIfAllowed(BuildContext context, bool allowed, Widget page) {
    if (!allowed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No data available for this account.')),
      );
      return;
    }
    _open(context, page);
  }
}

class _DashboardTile extends StatelessWidget {
  const _DashboardTile({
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
      height: 60,
      child: Material(
        color: highlighted ? TodayDashboardScreen._wine : Colors.white,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          borderRadius: BorderRadius.circular(9),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              border: highlighted
                  ? null
                  : Border.all(color: TodayDashboardScreen._border),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: highlighted
                        ? Colors.white.withValues(alpha: 0.85)
                        : TodayDashboardScreen._muted,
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
