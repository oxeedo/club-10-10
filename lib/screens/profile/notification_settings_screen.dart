import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:toastification/toastification.dart';
import '../../services/profile_service.dart';
import '../../theme/app_theme.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  final _profileService = ProfileService();
  bool _isLoading = true;
  bool _isSaving = false;

  final Map<String, bool> _settings = {
    'email_notifications': true,
    'course_updates': true,
    'review_notifications': true,
    'marketing_emails': false,
  };

  @override
  void initState() {
    super.initState();
    _fetchSettings();
  }

  Future<void> _fetchSettings() async {
    try {
      final data = await _profileService.getSettingsData();
      if (data != null && data['notification_settings'] != null) {
        setState(() {
          final fetched = data['notification_settings'] as Map<String, dynamic>;
          fetched.forEach((key, value) {
            if (_settings.containsKey(key)) {
              _settings[key] = value == true || value == 1;
            }
          });
        });
      }
      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveSettings() async {
    setState(() => _isSaving = true);
    try {
      await _profileService.updateNotificationSettings(_settings);
      if (mounted) {
        toastification.show(
          context: context,
          title: const Text('Notification settings updated!'),
          type: ToastificationType.success,
          autoCloseDuration: const Duration(seconds: 3),
        );
      }
    } catch (e) {
      if (mounted) {
        toastification.show(
          context: context,
          title: const Text('Failed to update settings'),
          type: ToastificationType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: AppBar(
        title: Text('Notification Settings', style: TextStyle(color: AppTheme.getTextColor(context), fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.getCardColor(context),
        elevation: 0,
        iconTheme: IconThemeData(color: AppTheme.getTextColor(context)),
        actions: [
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
            )
          else
            IconButton(
              onPressed: _saveSettings,
              icon: const HugeIcon(icon: HugeIcons.strokeRoundedTick02, color: AppTheme.primary),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Email Notifications',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Choose which notifications you would like to receive via email.',
                    style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.6)),
                  ),
                  const SizedBox(height: 20),
                  _buildToggleItem(
                    title: 'Email Notifications',
                    subtitle: 'Master switch for all email alerts',
                    value: _settings['email_notifications']!,
                    onChanged: (val) => setState(() => _settings['email_notifications'] = val),
                  ),
                  _buildToggleItem(
                    title: 'Course Updates',
                    subtitle: 'Alerts about course content changes',
                    value: _settings['course_updates']!,
                    onChanged: (val) => setState(() => _settings['course_updates'] = val),
                  ),
                  _buildToggleItem(
                    title: 'Review Notifications',
                    subtitle: 'Alerts when students review your courses',
                    value: _settings['review_notifications']!,
                    onChanged: (val) => setState(() => _settings['review_notifications'] = val),
                  ),
                  _buildToggleItem(
                    title: 'Marketing Emails',
                    subtitle: 'Receive promotional offers and news',
                    value: _settings['marketing_emails']!,
                    onChanged: (val) => setState(() => _settings['marketing_emails'] = val),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildToggleItem({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.getCardColor(context),
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        title: Text(
          title,
          style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context)),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(fontSize: 12, color: AppTheme.getTextColor(context).withValues(alpha: 0.6)),
        ),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeTrackColor: AppTheme.primary.withValues(alpha: 0.5),
          activeThumbColor: AppTheme.primary,
        ),
      ),
    );
  }
}
