import 'package:flutter/material.dart';

import '../../models/notification_model.dart';
import '../onboarding/my_submissions_screen.dart';
import 'message_detail_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

  static const _messages = <_InboxMessage>[
    _InboxMessage(
      title: 'Correction requested',
      subtitle: 'Attendance item · Today',
    ),
    _InboxMessage(
      title: 'Field briefing reminder',
      subtitle: 'Your unit · 1 hour ago',
    ),
    _InboxMessage(title: 'System update', subtitle: 'Offline sync completed'),
  ];

  void _openMessage(BuildContext context, _InboxMessage message) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MessageDetailScreen(
          message: NotificationModel(
            id: message.title,
            type: 'message',
            createdAt: message.subtitle,
            title: message.title,
            message: message.subtitle,
            data: const {},
          ),
        ),
      ),
    );
  }

  void _openSubmissions(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MySubmissionsScreen()),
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
                    'GOEP',
                    style: TextStyle(
                      color: Color(0xFF3B211E),
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Inbox',
                style: TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Announcements and updates on your submissions.',
                style: TextStyle(color: _muted, fontSize: 11),
              ),
              const SizedBox(height: 12),
              ..._messages.map(
                (message) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: _InboxCard(
                    title: message.title,
                    subtitle: message.subtitle,
                    onTap: () => _openMessage(context, message),
                  ),
                ),
              ),
              const Spacer(),
              _InboxButton(
                label: 'Open message',
                filled: true,
                onPressed: () => _openMessage(context, _messages.first),
              ),
              const SizedBox(height: 6),
              _InboxButton(
                label: 'View submissions',
                onPressed: () => _openSubmissions(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InboxMessage {
  const _InboxMessage({required this.title, required this.subtitle});

  final String title;
  final String subtitle;
}

class _InboxCard extends StatelessWidget {
  const _InboxCard({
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
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(color: _NotificationsScreenState._border),
            borderRadius: BorderRadius.circular(10),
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
                style: const TextStyle(
                  color: _NotificationsScreenState._muted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InboxButton extends StatelessWidget {
  const _InboxButton({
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
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          minimumSize: const Size.fromHeight(48),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          backgroundColor: filled
              ? _NotificationsScreenState._wine
              : Colors.white,
          foregroundColor: filled
              ? Colors.white
              : _NotificationsScreenState._wine,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: _NotificationsScreenState._wine),
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.visible,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
