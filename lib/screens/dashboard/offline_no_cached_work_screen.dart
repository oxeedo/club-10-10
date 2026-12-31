import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../onboarding/outbox_screen.dart';

class OfflineNoCachedWorkScreen extends StatelessWidget {
  const OfflineNoCachedWorkScreen({
    required this.onTryAgain,
    required this.isChecking,
    this.statusError,
    super.key,
  });

  final VoidCallback onTryAgain;
  final bool isChecking;
  final String? statusError;

  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

  void _openOutbox(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OutboxScreen()),
    );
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
                'Offline, no cached work',
                style: TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                statusError == null
                    ? 'You’re offline and no permitted work is saved here.'
                    : 'Could not determine your connection status.',
                style: const TextStyle(color: _muted, fontSize: 11),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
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
                      statusError == null
                          ? 'No connection'
                          : 'Connection check failed',
                      style: TextStyle(
                        color: _wine,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      statusError ?? 'Reconnect to load your work.',
                      style: TextStyle(color: _muted, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: _border),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your device outbox',
                      style: TextStyle(
                        color: Color(0xFF3B211E),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Check separately for drafts or queued items.',
                      style: TextStyle(color: _muted, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              _OfflineButton(
                label: isChecking ? 'Checking…' : 'Try again',
                filled: true,
                onPressed: isChecking ? null : onTryAgain,
              ),
              const SizedBox(height: 6),
              _OfflineButton(
                label: 'Open outbox',
                onPressed: () => _openOutbox(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OfflineButton extends StatelessWidget {
  const _OfflineButton({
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
      height: 34,
      child: filled
          ? ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: OfflineNoCachedWorkScreen._wine,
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
                foregroundColor: OfflineNoCachedWorkScreen._wine,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                side: const BorderSide(
                  color: OfflineNoCachedWorkScreen._border,
                ),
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
