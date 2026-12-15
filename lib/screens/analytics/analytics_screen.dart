import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../theme/app_theme.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/analytics_provider.dart';
import '../../widgets/app_drawer.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AnalyticsProvider>(context, listen: false).fetchAnalytics();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: AppBar(
        title: Text(
          'Analytics',
          style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context)),
        ),
        backgroundColor: Theme.of(context).cardColor,
        iconTheme: IconThemeData(color: AppTheme.getTextColor(context)),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => Provider.of<AnalyticsProvider>(
              context,
              listen: false,
            ).fetchAnalytics(),
            icon: HugeIcon(
              icon: HugeIcons.strokeRoundedRefresh,
              color: AppTheme.getTextColor(context),
              size: 20,
            ),
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: Consumer<AnalyticsProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.analyticsData == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null && provider.analyticsData == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const HugeIcon(
                    icon: HugeIcons.strokeRoundedAlertCircle,
                    color: Colors.red,
                    size: 50,
                  ),
                  const SizedBox(height: 16),
                  Text(provider.error!, style: TextStyle(color: AppTheme.getTextColor(context))),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.fetchAnalytics(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final data = provider.analyticsData;
          if (data == null) {
            return const Center(child: Text('No data available'));
          }

          final overview = data['overview'];
          final charts = data['charts'];
          final topCourses = data['top_courses'] as List;
          final engagement = data['student_engagement'];
          final activity = data['recent_activity'] as List;

          return RefreshIndicator(
            onRefresh: () => provider.fetchAnalytics(),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader('Overview'),
                  const SizedBox(height: 16),
                  _buildOverviewGrid(overview),
                  const SizedBox(height: 24),

                  _buildHeader('Revenue Trends'),
                  const SizedBox(height: 16),
                  _buildChartCard(charts, 'revenue', overview['currency']),
                  const SizedBox(height: 24),

                  _buildHeader('Enrollment Trends'),
                  const SizedBox(height: 16),
                  _buildChartCard(charts, 'enrollments', null),
                  const SizedBox(height: 24),

                  _buildHeader('Student Engagement'),
                  const SizedBox(height: 16),
                  _buildEngagementSection(engagement),
                  const SizedBox(height: 24),

                  _buildHeader('Top Courses'),
                  const SizedBox(height: 16),
                  _buildTopCoursesList(topCourses),
                  const SizedBox(height: 24),

                  _buildHeader('Recent Activity'),
                  const SizedBox(height: 16),
                  _buildActivityList(activity),
                  const SizedBox(height: 80), // Space for bottom nav
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppTheme.getTextColor(context),
      ),
    );
  }

  Widget _buildOverviewGrid(Map<String, dynamic> overview) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 2.2,
      children: [
        // New Web-style cards
        _buildWebStatCard(
          'Completion Rate',
          '${overview['completion_rate']}%',
          HugeIcons.strokeRoundedPercent,
          const Color(0xFF004D40),
        ),
        _buildWebStatCard(
          'Active Courses',
          '${overview['active_courses']}/${overview['total_courses']}',
          HugeIcons.strokeRoundedTeacher,
          const Color(0xFFF59E0B),
        ),
        _buildWebStatCard(
          'Refund Rate',
          '${overview['refund_rate']}%',
          HugeIcons.strokeRoundedCircleArrowLeft01,
          const Color(0xFF10B981),
        ),
        _buildWebStatCard(
          'Monthly Revenue',
          '${overview['currency']} ${overview['monthly_revenue']}',
          HugeIcons.strokeRoundedAnalyticsUp,
          const Color(0xFF8B5CF6),
        ),
        // Previous cards (Total stats)
        _buildWebStatCard(
          'Total Revenue',
          '${overview['currency']} ${overview['total_revenue']}',
          HugeIcons.strokeRoundedMoney03,
          Colors.blue,
        ),
        _buildWebStatCard(
          'Total Students',
          '${overview['total_students']}',
          HugeIcons.strokeRoundedUserGroup,
          Colors.orange,
        ),
        _buildWebStatCard(
          'Total Enrollments',
          '${overview['total_enrollments']}',
          HugeIcons.strokeRoundedBookOpen01,
          Colors.green,
        ),
        _buildWebStatCard(
          'Avg Rating',
          '${overview['average_rating']}',
          HugeIcons.strokeRoundedStar,
          Colors.purple,
        ),
      ],
    );
  }

  Widget _buildWebStatCard(
    String title,
    String value,
    dynamic icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: HugeIcon(icon: icon, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.getTextColor(context),
                  ),
                ),
                Text(
                  title,
                  style: TextStyle(fontSize: 10, color: AppTheme.getTextColor(context).withValues(alpha: 0.5)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartCard(
    Map<String, dynamic> charts,
    String type,
    String? currency,
  ) {
    final List<dynamic> data = charts[type];
    final List<String> labels = List<String>.from(charts['labels']);

    if (data.isEmpty) return const SizedBox();

    double maxVal = data.fold(
      0.0,
      (m, e) => (e as num).toDouble() > m ? e.toDouble() : m,
    );
    if (maxVal == 0) maxVal = 10;
    maxVal = (maxVal * 1.2);

    return Container(
      height: 220,
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) =>
                FlLine(color: AppTheme.getTextColor(context).withValues(alpha: 0.1), strokeWidth: 1),
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 22,
                interval: 2,
                getTitlesWidget: (value, meta) {
                  int index = value.toInt();
                  if (index < 0 || index >= labels.length) {
                    return const SizedBox();
                  }
                  return Text(
                    labels[index],
                    style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.4), fontSize: 10),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: maxVal / 4,
                reservedSize: 35,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value >= 1000
                        ? '${(value / 1000).toStringAsFixed(1)}k'
                        : value.toInt().toString(),
                    style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.4), fontSize: 10),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: (data.length - 1).toDouble(),
          minY: 0,
          maxY: maxVal,
          lineBarsData: [
            LineChartBarData(
              spots: data
                  .asMap()
                  .entries
                  .map(
                    (e) =>
                        FlSpot(e.key.toDouble(), (e.value as num).toDouble()),
                  )
                  .toList(),
              isCurved: true,
              gradient: LinearGradient(
                colors: type == 'revenue'
                    ? [const Color(0xFF3B82F6), const Color(0xFF60A5FA)]
                    : [const Color(0xFF10B981), const Color(0xFF34D399)],
              ),
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: type == 'revenue'
                      ? [
                          const Color(0xFF3B82F6).withValues(alpha: 0.1),
                          const Color(0xFF3B82F6).withValues(alpha: 0),
                        ]
                      : [
                          const Color(0xFF10B981).withValues(alpha: 0.1),
                          const Color(0xFF10B981).withValues(alpha: 0),
                        ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEngagementSection(Map<String, dynamic> engagement) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildEngagementItem(
            'Active Students',
            engagement['active_students'],
            engagement['active_percentage'],
            Colors.blue,
          ),
          const Divider(height: 24),
          _buildEngagementItem(
            'Completing',
            engagement['completing_students'],
            engagement['completing_percentage'],
            Colors.green,
          ),
          const Divider(height: 24),
          _buildEngagementItem(
            'At Risk',
            engagement['at_risk_students'],
            engagement['at_risk_percentage'],
            Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _buildEngagementItem(
    String label,
    int count,
    dynamic percentage,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              '$percentage%',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: AppTheme.getTextColor(context),
                    ),
                  ),
                  Text(
                    '$count',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppTheme.getTextColor(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (percentage as num).toDouble() / 100,
                  backgroundColor: color.withValues(alpha: 0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  minHeight: 6,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTopCoursesList(List<dynamic> courses) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: courses.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final course = courses[index];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).shadowColor.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppTheme.getBackgroundColor(context),
                  borderRadius: BorderRadius.circular(8),
                  image: course['thumbnail'] != null
                      ? DecorationImage(
                          image: NetworkImage(course['thumbnail']),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course['title'],
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: AppTheme.getTextColor(context),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 12),
                        const SizedBox(width: 2),
                        Text(
                          '${course['rating']}',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppTheme.getTextColor(context).withValues(alpha: 0.5),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.people, color: AppTheme.getTextColor(context).withValues(alpha: 0.4), size: 12),
                        const SizedBox(width: 2),
                        Text(
                          '${course['enrollments']}',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppTheme.getTextColor(context).withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${course['revenue']}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.blue,
                    ),
                  ),
                  Text(
                    '${course['completion_rate']}% comp.',
                    style: TextStyle(fontSize: 10, color: AppTheme.getTextColor(context).withValues(alpha: 0.5)),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActivityList(List<dynamic> activities) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: activities.length,
      itemBuilder: (context, index) {
        final item = activities[index];
        final bool isEnrollment = item['type'] == 'enrollment';

        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: (isEnrollment ? Colors.blue : Colors.orange)
                      .withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: HugeIcon(
                  icon: isEnrollment
                      ? HugeIcons.strokeRoundedUser
                      : HugeIcons.strokeRoundedStar,
                  color: isEnrollment ? Colors.blue : Colors.orange,
                  size: 14,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['message'],
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.getTextColor(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item['time'],
                      style: TextStyle(fontSize: 11, color: AppTheme.getTextColor(context).withValues(alpha: 0.4)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
