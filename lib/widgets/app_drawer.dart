import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hugeicons/hugeicons.dart';
import '../theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../screens/assignments/assignment_list_screen.dart';
import '../screens/quizzes/quiz_list_screen.dart';
import '../screens/events/event_list_screen.dart';
import '../screens/students/student_list_screen.dart';
import '../screens/analytics/analytics_screen.dart';
import '../screens/reviews/review_list_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../providers/settings_provider.dart';
import '../providers/navigation_provider.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return Drawer(
      backgroundColor: AppTheme.getBackgroundColor(context),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 20,
              bottom: 20,
              left: 20,
              right: 20,
            ),
            width: double.infinity,
            decoration: BoxDecoration(color: AppTheme.getPrimaryColor(context)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 35,
                  backgroundColor: AppTheme.getMint100(
                    context,
                  ).withValues(alpha: 0.2),
                  backgroundImage:
                      user?.profilePhotoUrl != null &&
                          user!.profilePhotoUrl!.isNotEmpty
                      ? NetworkImage(user.profilePhotoUrl!)
                      : null,
                  child:
                      user?.profilePhotoUrl == null ||
                          user!.profilePhotoUrl!.isEmpty
                      ? const HugeIcon(
                          icon: HugeIcons.strokeRoundedUser,
                          color: Colors.white,
                          size: 30,
                        )
                      : null,
                ),
                const SizedBox(height: 15),
                Text(
                  user?.name ?? 'Instructor',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  user?.email ?? '',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildSectionHeader('MAIN'),
                _buildDrawerItem(
                  context,
                  icon: HugeIcons.strokeRoundedDashboardSquare01,
                  title: 'Dashboard',
                  onTap: () {
                    context.read<NavigationProvider>().setSelectedIndex(0);
                    Navigator.pop(context);
                  },
                ),
                _buildDrawerItem(
                  context,
                  icon: HugeIcons.strokeRoundedBookOpen01,
                  title: 'My Courses',
                  onTap: () {
                    context.read<NavigationProvider>().setSelectedIndex(1);
                    Navigator.pop(context);
                  },
                ),
                _buildDrawerItem(
                  context,
                  icon: HugeIcons.strokeRoundedChat01,
                  title: 'Messages',
                  onTap: () {
                    context.read<NavigationProvider>().setSelectedIndex(2);
                    Navigator.pop(context);
                  },
                ),
                _buildDrawerItem(
                  context,
                  icon: HugeIcons.strokeRoundedCoins01,
                  title: 'Earnings',
                  onTap: () {
                    context.read<NavigationProvider>().setSelectedIndex(3);
                    Navigator.pop(context);
                  },
                ),
                const Divider(height: 32),
                _buildSectionHeader('ACADEMIC'),
                _buildDrawerItem(
                  context,
                  icon: HugeIcons.strokeRoundedUserGroup,
                  title: 'My Students',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const StudentListScreen(),
                      ),
                    );
                  },
                ),
                _buildDrawerItem(
                  context,
                  icon: HugeIcons.strokeRoundedTask01,
                  title: 'Assignments',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AssignmentListScreen(),
                      ),
                    );
                  },
                ),
                _buildDrawerItem(
                  context,
                  icon: HugeIcons.strokeRoundedQuiz02,
                  title: 'Quiz Attempts',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const QuizListScreen()),
                    );
                  },
                ),
                const Divider(height: 32),
                _buildSectionHeader('INSIGHTS'),
                _buildDrawerItem(
                  context,
                  icon: HugeIcons.strokeRoundedAnalyticsUp,
                  title: 'Analytics',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AnalyticsScreen(),
                      ),
                    );
                  },
                ),
                _buildDrawerItem(
                  context,
                  icon: HugeIcons.strokeRoundedStar,
                  title: 'Reviews',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ReviewListScreen(),
                      ),
                    );
                  },
                ),
                _buildDrawerItem(
                  context,
                  icon: HugeIcons.strokeRoundedCalendar01,
                  title: 'Events',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const EventListScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 32),
                _buildSectionHeader('OTHER'),
                _buildDrawerItem(
                  context,
                  icon: HugeIcons.strokeRoundedNotification03,
                  title: 'Notifications',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const NotificationsScreen(),
                      ),
                    );
                  },
                ),
                _buildDrawerItem(
                  context,
                  icon: HugeIcons.strokeRoundedUser,
                  title: 'Profile Settings',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProfileScreen()),
                    );
                  },
                ),
                const SizedBox(height: 16),
                Consumer<SettingsProvider>(
                  builder: (context, settings, _) => ListTile(
                    leading: HugeIcon(
                      icon: settings.isDarkMode
                          ? HugeIcons.strokeRoundedMoon02
                          : HugeIcons.strokeRoundedSun01,
                      color: AppTheme.getTextColor(context),
                      size: 20,
                    ),
                    title: Text(
                      'Dark Mode',
                      style: TextStyle(
                        color: AppTheme.getTextColor(context),
                        fontSize: 14,
                      ),
                    ),
                    trailing: Switch.adaptive(
                      value: settings.isDarkMode,
                      onChanged: (val) => settings.setDarkMode(val),
                      activeTrackColor: AppTheme.primary.withValues(alpha: 0.5),
                      activeThumbColor: AppTheme.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ElevatedButton.icon(
                    onPressed: () {
                      authProvider.logout();
                      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
                    },
                    icon: const HugeIcon(
                      icon: HugeIcons.strokeRoundedLogout01,
                      color: Colors.white,
                      size: 18,
                    ),
                    label: const Text(
                      'Logout',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent.withValues(alpha: 0.9),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.grey.withValues(alpha: 0.5),
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required dynamic icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: HugeIcon(
        icon: icon,
        color: AppTheme.getTextColor(context),
        size: 20,
      ),
      title: Text(
        title,
        style: TextStyle(color: AppTheme.getTextColor(context), fontSize: 14),
      ),
      onTap: onTap,
    );
  }
}
