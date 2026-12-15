import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:toastification/toastification.dart';
import '../../theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/profile_service.dart';
import 'edit_profile_screen.dart';
import 'change_password_screen.dart';
import 'notification_settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final settingsProvider = context.watch<SettingsProvider>();
    final user = authProvider.user;

    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: AppBar(
        title: Text(
          'Profile & Settings',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.getTextColor(context)),
        ),
        centerTitle: true,
        backgroundColor: Theme.of(context).cardColor,
        elevation: 0,
        iconTheme: IconThemeData(color: AppTheme.getTextColor(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Profile Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: AppTheme.mint200,
                    backgroundImage: user?.profilePhotoUrl != null && user!.profilePhotoUrl!.isNotEmpty
                        ? NetworkImage(user.profilePhotoUrl!)
                        : null,
                    child: user?.profilePhotoUrl == null || user!.profilePhotoUrl!.isEmpty
                        ? HugeIcon(
                            icon: HugeIcons.strokeRoundedUser,
                            color: AppTheme.primary,
                            size: 40,
                          )
                        : null,
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? 'Guest User',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.getTextColor(context),
                          ),
                        ),
                        Text(
                          user?.email ?? 'Not logged in',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.getTextColor(context).withValues(alpha: 0.6),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Instructor',
                            style: TextStyle(
                              color: AppTheme.getPrimaryColor(context),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Account Group
            _buildGroupTitle(context, 'Account Settings'),
            _buildMenuItem(
              context,
              icon: HugeIcons.strokeRoundedUserEdit01,
              title: 'Edit Profile',
              subtitle: 'Update your personal information',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EditProfileScreen()),
              ),
            ),
            _buildMenuItem(
              context,
              icon: HugeIcons.strokeRoundedCirclePassword,
              title: 'Change Password',
              subtitle: 'Update your account security',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChangePasswordScreen()),
              ),
            ),

            const SizedBox(height: 20),

            // Preferences Group
            _buildGroupTitle(context, 'Preferences'),
            _buildMenuItem(
              context,
              icon: HugeIcons.strokeRoundedNotification03,
              title: 'Notification Settings',
              subtitle: 'Manage what alerts you receive',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationSettingsScreen()),
              ),
            ),
            _buildToggleItem(
              context,
              icon: HugeIcons.strokeRoundedMoon02,
              title: 'Dark Mode',
              value: settingsProvider.isDarkMode,
              onChanged: (val) => settingsProvider.setDarkMode(val),
            ),

            const SizedBox(height: 20),

            // Danger Zone Group
            _buildGroupTitle(context, 'Danger Zone', color: Colors.red),
            _buildMenuItem(
              context,
              icon: HugeIcons.strokeRoundedUserRemove01,
              title: 'Delete Account',
              titleColor: Colors.red,
              subtitle: 'Request account deletion',
              onTap: () => _showDeleteConfirmation(context),
            ),

            const SizedBox(height: 30),

            // Logout Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _showLogoutConfirmation(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    HugeIcon(icon: HugeIcons.strokeRoundedLogout01, color: Colors.red, size: 20),
                    const SizedBox(width: 10),
                    const Text('Logout'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupTitle(BuildContext context, String title, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color ?? AppTheme.getTextColor(context).withValues(alpha: 0.8),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required dynamic icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? titleColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.getBackgroundColor(context),
            borderRadius: BorderRadius.circular(10),
          ),
          child: HugeIcon(icon: icon, color: AppTheme.primary, size: 24),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: titleColor ?? AppTheme.getTextColor(context),
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(fontSize: 12, color: AppTheme.getTextColor(context).withValues(alpha: 0.6)),
        ),
        trailing: Icon(Icons.chevron_right, color: AppTheme.getTextColor(context).withValues(alpha: 0.3)),
        onTap: onTap,
      ),
    );
  }

  Widget _buildToggleItem(
    BuildContext context, {
    required dynamic icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.getBackgroundColor(context),
            borderRadius: BorderRadius.circular(10),
          ),
          child: HugeIcon(icon: icon, color: AppTheme.primary, size: 24),
        ),
        title: Text(
          title,
          style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context)),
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

  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Logout', style: TextStyle(color: AppTheme.getTextColor(context))),
        content: Text('Are you sure you want to logout?', style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.8))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.6))),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthProvider>().logout();
            },
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'Are you sure you want to submit a deletion request? This action cannot be undone once approved by admin.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await ProfileService().deleteAccount();
                if (context.mounted) {
                  toastification.show(
                    context: context,
                    title: const Text('Request submitted!'),
                    type: ToastificationType.success,
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  toastification.show(
                    context: context,
                    title: const Text('Failed to submit request'),
                    type: ToastificationType.error,
                  );
                }
              }
            },
            child: const Text('Submit Request', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
