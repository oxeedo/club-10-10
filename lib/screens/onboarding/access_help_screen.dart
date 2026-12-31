import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../dashboard/today_dashboard_screen.dart';

enum _AccessIssue {
  expiredSession,
  revokedAccess,
  wrongEnvironment,
  missingScope,
}

class AccessHelpScreen extends StatefulWidget {
  const AccessHelpScreen({super.key});

  @override
  State<AccessHelpScreen> createState() => _AccessHelpScreenState();
}

class _AccessHelpScreenState extends State<AccessHelpScreen> {
  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);
  _AccessIssue _issue = _AccessIssue.expiredSession;

  void _pauseSync() {
    context.read<AuthProvider>().pauseSync();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Sync paused. Drafts stay on this device and will not merge into another profile.',
        ),
      ),
    );
  }

  Future<void> _purgeRevokedAccess() async {
    await context.read<AuthProvider>().purgeRevokedAccess();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Revoked access removed from this device.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight > 52
                      ? constraints.maxHeight - 52
                      : 0,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'GOEP',
                        style: TextStyle(
                          color: AppTheme.primary,
                          fontSize: 10,
                          height: 1,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Access help',
                        style: TextStyle(
                          color: AppTheme.primary,
                          fontSize: 31,
                          height: 1,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.8,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Recover from an expired session or missing role.',
                        style: TextStyle(
                          color: _muted,
                          fontSize: 12,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEAB6),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Action required',
                              style: TextStyle(
                                color: _wine,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Sign in again or ask your GOEP administrator for access.',
                              style: TextStyle(color: _muted, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      ..._AccessIssue.values.map(
                        (issue) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: _IssueOption(
                            label: _issueLabel(issue),
                            selected: _issue == issue,
                            onTap: () => setState(() => _issue = issue),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        decoration: const BoxDecoration(
                          border: Border(bottom: BorderSide(color: _border)),
                        ),
                        child: const Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Drafts',
                                style: TextStyle(
                                  color: AppTheme.primary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                'Preserved on this device\nwhere policy permits',
                                style: TextStyle(
                                  color: _muted,
                                  fontSize: 12,
                                  height: 1.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const TodayDashboardScreen(),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              border: Border.all(color: _border),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Contact your administrator',
                                  style: TextStyle(
                                    color: AppTheme.primary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  'Use your existing GOEP support channel.',
                                  style: TextStyle(color: _muted, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (_issue == _AccessIssue.revokedAccess)
                        SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _wine,
                              foregroundColor: Colors.white,
                              alignment: Alignment.centerLeft,
                              textStyle: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            onPressed: _purgeRevokedAccess,
                            child: const Text('Apply secure purge'),
                          ),
                        )
                      else
                        SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _wine,
                              foregroundColor: Colors.white,
                              alignment: Alignment.centerLeft,
                              textStyle: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            onPressed: _pauseSync,
                            child: const Text('Pause sync'),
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
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Back to sign in'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  static String _issueLabel(_AccessIssue issue) {
    switch (issue) {
      case _AccessIssue.expiredSession:
        return 'Expired session';
      case _AccessIssue.revokedAccess:
        return 'Revoked access';
      case _AccessIssue.wrongEnvironment:
        return 'Wrong environment';
      case _AccessIssue.missingScope:
        return 'Missing scope';
    }
  }
}

class _IssueOption extends StatelessWidget {
  const _IssueOption({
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
      color: selected ? const Color(0xFFF4E4D3) : Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected
                  ? _AccessHelpScreenState._wine
                  : _AccessHelpScreenState._border,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? _AccessHelpScreenState._wine
                  : _AccessHelpScreenState._muted,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}
