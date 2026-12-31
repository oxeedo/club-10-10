import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../onboarding/assigned_polling_units_screen.dart';
import '../onboarding/outbox_receipt_screen.dart';
import 'field_tasks_screen.dart';

class AllWorkModulesScreen extends StatelessWidget {
  const AllWorkModulesScreen({super.key});

  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

  void _showUnavailableMessage(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('This workflow is not available yet.')),
    );
  }

  void _openPollingUnits(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AssignedPollingUnitsScreen()),
    );
  }

  void _openTasks(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FieldTasksScreen()),
    );
  }

  void _openSubmissions(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OutboxReceiptScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final canTasks = authProvider.hasAnyCapability(const ['tasks', 'task']);
    final canBenefits = authProvider.hasAnyCapability(const [
      'benefits',
      'benefit',
      'support',
      'receipts',
    ]);
    final canElection = authProvider.hasAnyCapability(const [
      'election_operations',
      'election',
      'elections',
      'polling',
      'assigned_polling_units',
    ]);
    final canSubmissions = authProvider.hasAnyCapability(const [
      'submissions',
      'submission',
      'outbox',
      'drafts',
    ]);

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
                'All work modules',
                style: TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Choose the field activity you need.',
                style: TextStyle(color: _muted, fontSize: 11),
              ),
              const SizedBox(height: 12),
              if (canTasks)
                _ModuleOption(
                  title: 'Tasks',
                  subtitle: 'Work assigned to you',
                  onTap: () => _openTasks(context),
                ),
              if (canTasks) const SizedBox(height: 6),
              if (canBenefits)
                _ModuleOption(
                  title: 'Benefits and support',
                  subtitle: 'Receipts and requests',
                  onTap: () => _showUnavailableMessage(context),
                ),
              if (canBenefits) const SizedBox(height: 6),
              if (canElection)
                _ModuleOption(
                  title: 'Election operations',
                  subtitle: 'Assigned polling units and factual records',
                  onTap: () => _openPollingUnits(context),
                ),
              if (canElection) const SizedBox(height: 6),
              if (canSubmissions)
                _ModuleOption(
                  title: 'Submissions',
                  subtitle: 'Track what Odoo has received',
                  onTap: () => _openSubmissions(context),
                ),
              const Spacer(),
              if (canTasks)
                _ModuleButton(
                  label: 'My tasks',
                  filled: true,
                  onPressed: () => _openTasks(context),
                ),
              if (canTasks) const SizedBox(height: 6),
              if (canBenefits)
                _ModuleButton(
                  label: 'Benefits',
                  onPressed: () => _showUnavailableMessage(context),
                ),
              if (canBenefits) const SizedBox(height: 6),
              if (canElection)
                _ModuleButton(
                  label: 'Election operations',
                  onPressed: () => _openPollingUnits(context),
                ),
              if (canElection) const SizedBox(height: 6),
              if (canSubmissions)
                _ModuleButton(
                  label: 'Submissions',
                  onPressed: () => _openSubmissions(context),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModuleOption extends StatelessWidget {
  const _ModuleOption({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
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
            border: Border.all(color: AllWorkModulesScreen._border),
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
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AllWorkModulesScreen._muted,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModuleButton extends StatelessWidget {
  const _ModuleButton({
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
                backgroundColor: AllWorkModulesScreen._wine,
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
                foregroundColor: AllWorkModulesScreen._wine,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                side: const BorderSide(color: AllWorkModulesScreen._border),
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
