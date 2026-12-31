import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../dashboard/today_dashboard_screen.dart';
import '../onboarding/access_help_screen.dart';

class FieldAccessSetupScreen extends StatefulWidget {
  const FieldAccessSetupScreen({super.key});

  @override
  State<FieldAccessSetupScreen> createState() => _FieldAccessSetupScreenState();
}

class _FieldAccessSetupScreenState extends State<FieldAccessSetupScreen> {
  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AuthProvider>().loadFieldAccessCapabilities();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;
    final fieldAccess = authProvider.fieldAccess;
    final capabilities =
        fieldAccess?['capabilities'] as List<String>? ?? const [];
    final scopes = fieldAccess?['scopes'] as List<String>? ?? const [];
    final workspace =
        fieldAccess?['workspace']?.toString() ?? 'Approved workspace';
    final offlineAccess =
        fieldAccess?['offline_access']?.toString() ??
        fieldAccess?['offline']?.toString() ??
        'Assigned work only';
    final offlineRetention =
        fieldAccess?['offline_retention']?.toString() ??
        'Cached work is removed per approved device policy.';
    final screenLock =
        fieldAccess?['screen_lock']?.toString() ??
        'Use the approved screen-lock requirement on this device.';

    if (authProvider.isFieldAccessLoading) {
      return const Scaffold(
        backgroundColor: _background,
        body: Center(child: CircularProgressIndicator(color: _wine)),
      );
    }

    if (authProvider.fieldAccessError != null) {
      return _buildError(authProvider.fieldAccessError!);
    }

    final accountName = user?.name.isNotEmpty == true
        ? user!.name
        : user?.email ?? 'Your account';
    final accountRole = user?.role.isNotEmpty == true
        ? user!.role
        : 'Approved work account';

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
                      const SizedBox(height: 20),
                      const Text(
                        'Set up field access',
                        style: TextStyle(
                          color: AppTheme.primary,
                          fontSize: 25,
                          height: 1.1,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Confirm the scope assigned to your account.',
                        style: TextStyle(color: _muted, fontSize: 12),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: _border),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              accountName,
                              style: const TextStyle(
                                color: AppTheme.primary,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              accountRole,
                              style: const TextStyle(
                                color: _muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      _AccessDetailRow(label: 'Workspace', value: workspace),
                      _AccessDetailRow(
                        label: 'Available offline',
                        value: offlineAccess,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4E4D3),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Keep this device secure',
                              style: TextStyle(
                                color: _wine,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              '$offlineRetention\n$screenLock',
                              style: const TextStyle(
                                color: _muted,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      if (capabilities.isNotEmpty || scopes.isNotEmpty)
                        _AccessDetailRow(
                          label: 'Approved access',
                          value: [...capabilities, ...scopes].join(', '),
                        ),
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
                          onPressed: () {
                            context
                                .read<AuthProvider>()
                                .completeFieldAccessSetup();
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const TodayDashboardScreen(),
                              ),
                            );
                          },
                          child: const Text('Continue'),
                        ),
                      ),
                      const SizedBox(height: 8),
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
                            side: const BorderSide(color: _border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AccessHelpScreen(),
                              ),
                            );
                          },
                          child: const Text('Account or access issue'),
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

  Widget _buildError(String message) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Set up field access',
                style: TextStyle(
                  color: AppTheme.primary,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Text(message, style: const TextStyle(color: _muted)),
              const Spacer(),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _wine,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  context.read<AuthProvider>().loadFieldAccessCapabilities();
                },
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccessDetailRow extends StatelessWidget {
  const _AccessDetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: _FieldAccessSetupScreenState._border),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.primary,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: _FieldAccessSetupScreenState._muted,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
