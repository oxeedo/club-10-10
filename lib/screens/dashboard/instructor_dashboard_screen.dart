import 'package:flutter/material.dart';
import '../../models/dashboard_model.dart';
import '../../models/course_model.dart';
import 'package:provider/provider.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_theme.dart';
import '../courses/course_detail_screen.dart';
import '../courses/course_list_screen.dart';
import '../events/event_list_screen.dart';
import '../analytics/analytics_screen.dart';
import '../reviews/review_list_screen.dart';
import '../earnings/earnings_screen.dart';
import '../notifications/notifications_screen.dart';
import '../profile/profile_screen.dart';

class InstructorDashboardScreen extends StatefulWidget {
  const InstructorDashboardScreen({super.key});

  @override
  State<InstructorDashboardScreen> createState() =>
      _InstructorDashboardScreenState();
}

class _InstructorDashboardScreenState extends State<InstructorDashboardScreen> {
  int? _selectedBarIndex;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().fetchDashboardData();
      context.read<NotificationProvider>().fetchNotifications(refresh: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashboardProvider = context.watch<DashboardProvider>();
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;

    return Column(
      children: [
        AppBar(
          backgroundColor: Theme.of(context).cardColor,
          elevation: 0,
          leading: Builder(
            builder: (context) => IconButton(
              icon: HugeIcon(
                icon: HugeIcons.strokeRoundedMenu01,
                color: AppTheme.getTextColor(context),
              ),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
          title: Text(
            'Dashboard',
            style: TextStyle(
              color: AppTheme.getTextColor(context),
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          centerTitle: true,
          actions: [
            Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: HugeIcon(
                    icon: HugeIcons.strokeRoundedNotification03,
                    color: AppTheme.getTextColor(context),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const NotificationsScreen(),
                      ),
                    );
                  },
                ),
                Consumer<NotificationProvider>(
                  builder: (_, np, child) {
                    if (np.unreadCount == 0) return const SizedBox.shrink();
                    return Positioned(
                      right: 10,
                      top: 10,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          np.unreadCount > 9 ? '9+' : '${np.unreadCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'profile') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProfileScreen()),
                    );
                  } else if (value == 'settings') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProfileScreen()),
                    );
                  } else if (value == 'logout') {
                    context.read<AuthProvider>().logout();
                  }
                },
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: AppTheme.getBackgroundColor(context),
                  backgroundImage: user?.profilePhotoUrl != null
                      ? NetworkImage(user!.profilePhotoUrl!)
                      : null,
                  child: user?.profilePhotoUrl == null
                      ? Icon(
                          Icons.person,
                          size: 20,
                          color: AppTheme.getTextColor(
                            context,
                          ).withValues(alpha: 0.3),
                        )
                      : null,
                ),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'profile',
                    child: Row(
                      children: [
                        HugeIcon(
                          icon: HugeIcons.strokeRoundedUser,
                          color: AppTheme.getTextColor(context),
                          size: 18,
                        ),
                        const SizedBox(width: 12),
                        const Text('My Profile'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'settings',
                    child: Row(
                      children: [
                        HugeIcon(
                          icon: HugeIcons.strokeRoundedSettings02,
                          color: AppTheme.getTextColor(context),
                          size: 18,
                        ),
                        const SizedBox(width: 12),
                        const Text('Settings'),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  PopupMenuItem(
                    value: 'logout',
                    child: Row(
                      children: [
                        HugeIcon(
                          icon: HugeIcons.strokeRoundedLogout01,
                          color: Colors.red,
                          size: 18,
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Logout',
                          style: TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => dashboardProvider.fetchDashboardData(),
            child:
                dashboardProvider.isLoading &&
                    dashboardProvider.dashboardData == null
                ? const Center(child: CircularProgressIndicator())
                : dashboardProvider.error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const HugeIcon(
                            icon: HugeIcons.strokeRoundedAlert01,
                            color: Colors.red,
                            size: 48,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            dashboardProvider.error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.red),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () =>
                                dashboardProvider.fetchDashboardData(),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back, ${user?.name.split(' ')[0]}!',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Here is what is happening with your courses today.',
                          style: TextStyle(
                            color: AppTheme.getTextColor(context),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Stats Grid
                        _buildStatsGrid(
                          dashboardProvider.dashboardData?.stats,
                        ),

                        const SizedBox(height: 16),

                        // Trends Chart
                        _buildTrafficChart(
                          dashboardProvider.dashboardData?.enrollmentTrends,
                        ),

                        const SizedBox(height: 16),

                        _buildActivityList(
                          dashboardProvider.dashboardData?.recentActivities,
                        ),

                        const SizedBox(height: 16),

                        // Popular Courses
                        _buildSectionHeader('My Popular Courses', () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CourseListScreen(),
                            ),
                          );
                        }),
                        const SizedBox(height: 8),
                        _buildPopularCourses(
                          dashboardProvider.dashboardData?.popularCourses,
                        ),

                        const SizedBox(height: 12),

                        // Quick Actions
                        _buildSectionHeader('Quick Actions', null),
                        const SizedBox(height: 8),
                        _buildQuickActions(),
                      ],
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback? onSeeAll) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppTheme.getTextColor(context),
          ),
        ),
        if (onSeeAll != null)
          TextButton(
            onPressed: onSeeAll,
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
            ),
            child: const Text('See All', style: TextStyle(fontSize: 12)),
          ),
      ],
    );
  }

  Widget _buildStatsGrid(DashboardStats? stats) {
    final settings = context.watch<SettingsProvider>();
    final balanceStr = settings.formatPrice(stats?.availableBalance ?? 0);

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard(
          'Total Courses',
          stats?.totalCourses.toString() ?? '0',
          '+12.5%',
          HugeIcons.strokeRoundedAnalytics01,
          AppTheme.primary,
          true,
        ),
        _buildStatCard(
          'Students',
          stats?.totalStudents.toString() ?? '0',
          '+5.40%',
          HugeIcons.strokeRoundedUserGroup,
          AppTheme.primary,
          false,
        ),
        _buildStatCard(
          'Avg Rating',
          stats?.averageRating.toStringAsFixed(1) ?? '0.0',
          '+0.21%',
          HugeIcons.strokeRoundedStar,
          AppTheme.primary,
          false,
        ),
        _buildStatCard(
          'Earnings',
          settings.formatPrice(stats?.totalEarnings ?? 0),
          '+18.2%',
          HugeIcons.strokeRoundedMoney01,
          AppTheme.primary,
          true,
        ),
        GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const EarningsScreen()),
          ),
          child: _buildStatCard(
            'Current Balance',
            balanceStr.trim().isEmpty ? '0.00' : balanceStr.trim(),
            '',
            HugeIcons.strokeRoundedWallet01,
            AppTheme.softBlue800,
            true,
          ),
        ),
        _buildStatCard(
          'Total Enrollments',
          stats?.totalEnrollments.toString() ?? '0',
          '',
          HugeIcons.strokeRoundedUserCheck01,
          AppTheme.softOrange800,
          true,
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    String percentage,
    dynamic icon,
    Color bgColor,
    bool isPrimary,
  ) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isPrimary ? bgColor : theme.cardColor,
        borderRadius: BorderRadius.circular(28),
        border: isPrimary
            ? null
            : Border.all(
                color: AppTheme.getTextColor(context).withValues(alpha: 0.1),
              ),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: isPrimary
                        ? Colors.white
                        : AppTheme.getTextColor(context),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.trending_up,
                color: isPrimary
                    ? Colors.white.withValues(alpha: 0.7)
                    : AppTheme.primary,
                size: 14,
              ),
            ],
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    color: isPrimary
                        ? Colors.white
                        : AppTheme.getTextColor(context),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                percentage.isNotEmpty ? percentage : '+0.00%',
                style: TextStyle(
                  color: isPrimary
                      ? Colors.white.withValues(alpha: 0.8)
                      : AppTheme.getTextColor(context).withValues(alpha: 0.5),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActivityList(List<DashboardActivity>? activities) {
    if (activities == null || activities.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(12.0),
          child: Text('No recent activity'),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.zero,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: activities.length,
        separatorBuilder: (context, index) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Divider(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
            height: 1,
          ),
        ),
        itemBuilder: (context, index) {
          final activity = activities[index];
          final isEnrollment = activity.type == 'enrollment';
          final isBooking = activity.type == 'booking';
          final statusColor = isEnrollment
              ? Colors.blue
              : (isBooking ? Colors.teal : Colors.orange);

          return ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 0,
            ),
            dense: true,
            visualDensity: VisualDensity.compact,
            leading: CircleAvatar(
              radius: 14,
              backgroundColor: AppTheme.getBackgroundColor(context),
              child: HugeIcon(
                icon: isEnrollment
                    ? HugeIcons.strokeRoundedUser
                    : (isBooking
                          ? HugeIcons.strokeRoundedCalendar01
                          : HugeIcons.strokeRoundedStar),
                color: AppTheme.getTextColor(context),
                size: 14,
              ),
            ),
            title: Text(
              activity.title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: AppTheme.getTextColor(context),
              ),
            ),
            subtitle: Text(
              activity.description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                color: AppTheme.getTextColor(context).withValues(alpha: 0.5),
              ),
            ),
            trailing: Text(
              isEnrollment ? 'Enroll' : (isBooking ? 'Book' : 'Star'),
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.bold,
                fontSize: 9,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPopularCourses(List<CourseModel>? courses) {
    if (courses == null || courses.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(12.0),
          child: Text('No courses found'),
        ),
      );
    }

    return SizedBox(
      height: 160,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: courses.length,
        itemBuilder: (context, index) {
          final course = courses[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      CourseDetailScreen(courseId: course.id),
                ),
              );
            },
            child: Container(
              width: 180,
              margin: const EdgeInsets.only(right: 12, bottom: 4, top: 4),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).shadowColor.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                      child: course.thumbnail != null
                          ? Image.network(
                              course.thumbnail!,
                              height: 80,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              height: 80,
                              color: AppTheme.getBackgroundColor(context),
                              child: HugeIcon(
                                icon: HugeIcons.strokeRoundedImage01,
                                color: AppTheme.getTextColor(
                                  context,
                                ).withValues(alpha: 0.3),
                                size: 20,
                              ),
                            ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          course.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                            color: AppTheme.getTextColor(context),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            HugeIcon(
                              icon: HugeIcons.strokeRoundedUserGroup,
                              size: 10,
                              color: AppTheme.getTextColor(
                                context,
                              ).withValues(alpha: 0.4),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${course.studentsCount}',
                              style: TextStyle(
                                fontSize: 9,
                                color: AppTheme.getTextColor(
                                  context,
                                ).withValues(alpha: 0.5),
                              ),
                            ),
                            const Spacer(),
                            const HugeIcon(
                              icon: HugeIcons.strokeRoundedStar,
                              size: 10,
                              color: Colors.orange,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              course.averageRating.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTrafficChart(List<EnrollmentTrend>? trends) {
    if (trends == null || trends.isEmpty) {
      return const SizedBox.shrink();
    }

    // Find max count for scaling
    int maxCount = 0;
    for (var trend in trends) {
      if (trend.count > maxCount) maxCount = trend.count;
    }
    if (maxCount == 0) maxCount = 1;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Enrollment Trends',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.getTextColor(context),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AnalyticsScreen(),
                    ),
                  );
                },
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                ),
                child: const Text('View All', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(trends.length, (index) {
              final trend = trends[index];
              final double heightFactor = trend.count / maxCount;
              return _buildBar(
                index,
                heightFactor.clamp(0.1, 1.0),
                trend.label,
                isHighlighted: trend.isToday,
                tooltipValue: trend.count.toString(),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildBar(
    int index,
    double heightFactor,
    String label, {
    bool isHighlighted = false,
    String? tooltipValue,
  }) {
    final bool isSelected = _selectedBarIndex == index;

    return Column(
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              _selectedBarIndex = isSelected ? null : index;
            });
          },
          child: Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 80 * heightFactor,
                width: 20,
                decoration: BoxDecoration(
                  color: isHighlighted
                      ? AppTheme.primary
                      : AppTheme.getTextColor(context).withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              if (isSelected && tooltipValue != null)
                Positioned(
                  top: -25,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      tooltipValue,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 9,
            color: AppTheme.getTextColor(context).withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        SizedBox(
          width: (MediaQuery.of(context).size.width - 42) / 2,
          child: _buildActionCard(
            'Create Course',
            HugeIcons.strokeRoundedBook01,
            AppTheme.primary,
            () {},
          ),
        ),
        SizedBox(
          width: (MediaQuery.of(context).size.width - 42) / 2,
          child: _buildActionCard(
            'View Events',
            HugeIcons.strokeRoundedCalendar01,
            Colors.orange,
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const EventListScreen(),
                ),
              );
            },
          ),
        ),
        SizedBox(
          width: (MediaQuery.of(context).size.width - 42) / 2,
          child: _buildActionCard(
            'Analytics',
            HugeIcons.strokeRoundedAnalyticsUp,
            Colors.blue,
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AnalyticsScreen(),
                ),
              );
            },
          ),
        ),
        SizedBox(
          width: (MediaQuery.of(context).size.width - 42) / 2,
          child: _buildActionCard(
            'Reviews',
            HugeIcons.strokeRoundedStar,
            Colors.purple,
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ReviewListScreen(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard(
    String label,
    dynamic icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.1)),
        ),
        child: Column(
          children: [
            HugeIcon(icon: icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
