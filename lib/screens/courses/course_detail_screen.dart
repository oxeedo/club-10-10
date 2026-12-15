import 'package:flutter/material.dart';
import '../../models/course_model.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import '../../providers/course_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_theme.dart';


class CourseDetailScreen extends StatefulWidget {
  final int courseId;
  const CourseDetailScreen({super.key, required this.courseId});

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CourseProvider>().fetchCourseDetails(widget.courseId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final courseProvider = context.watch<CourseProvider>();
    final CourseModel? course = courseProvider.courseDetails;

    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      body: courseProvider.isLoadingDetails
          ? const Center(child: CircularProgressIndicator())
          : course == null
              ? Center(child: Text(courseProvider.error ?? 'Failed to load details'))
              : CustomScrollView(
                  slivers: [
                    _buildSliverAppBar(course),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTitleSection(course),
                            const SizedBox(height: 24),
                            _buildStatsGrid(course),
                            const SizedBox(height: 32),
                            Text(
                              'Course Content',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.getTextColor(context),
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildTopicsList(course.topics),
                            const SizedBox(height: 32),
                            _buildBundlesSection(course.bundles),
                            const SizedBox(height: 100),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildBundlesSection(List<BundleModel> bundles) {
    if (bundles.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bundles including this course',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.getTextColor(context),
          ),
        ),
        const SizedBox(height: 16),
        ...bundles.map((bundle) {
          final bundleCourses = bundle.courses;
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.primary.withValues(alpha: 0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedPackage,
                        color: AppTheme.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bundle.title,
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.getTextColor(context)),
                          ),
                          Text(
                            'Bundle Price: ${context.read<SettingsProvider>().formatPrice(bundle.price)}',
                            style: TextStyle(color: AppTheme.primary, fontSize: 12, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (bundleCourses.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(height: 1),
                  ),
                  Text(
                    'COURSES IN THIS BUNDLE',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context).withValues(alpha: 0.5)),
                  ),
                  const SizedBox(height: 8),
                  ...bundleCourses.map((c) => InkWell(
                        onTap: () {
                          if (c.id == widget.courseId) return;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CourseDetailScreen(courseId: c.id),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: c.thumbnail != null
                                    ? Image.network(
                                        c.thumbnail!,
                                        width: 30,
                                        height: 30,
                                        fit: BoxFit.cover,
                                      )
                                    : Container(
                                        width: 30,
                                        height: 30,
                                        decoration: BoxDecoration(
                                          color: AppTheme.getBackgroundColor(context),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: HugeIcon(icon: HugeIcons.strokeRoundedBook01, size: 15, color: AppTheme.getTextColor(context).withValues(alpha: 0.3)),
                                      ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  c.title,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: c.id == widget.courseId ? AppTheme.primary : AppTheme.getTextColor(context),
                                    fontWeight: c.id == widget.courseId ? FontWeight.bold : FontWeight.normal,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (c.id != widget.courseId)
                                Icon(Icons.arrow_forward_ios, size: 10, color: AppTheme.getTextColor(context).withValues(alpha: 0.3)),
                            ],
                          ),
                        ),
                      ))
                ],
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSliverAppBar(CourseModel course) {
    return SliverAppBar(
      expandedHeight: 250,
      pinned: true,
      elevation: 0,
      backgroundColor: AppTheme.primary,
      flexibleSpace: FlexibleSpaceBar(
        background: course.thumbnail != null
            ? Image.network(
                course.thumbnail!,
                fit: BoxFit.cover,
              )
            : Container(
                color: AppTheme.primary.withValues(alpha: 0.1),
                child: const Center(
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedImage01,
                    color: Colors.white,
                    size: 50,
                  ),
                ),
              ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }

  Widget _buildTitleSection(CourseModel course) {
    final double regularPrice = course.regularPrice;
    final double? salePrice = course.salePrice;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            course.category?['name'] ?? 'General',
            style: TextStyle(
              color: AppTheme.primary,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          course.title,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
            color: AppTheme.getTextColor(context),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Text(
              salePrice != null && salePrice > 0 
                ? context.read<SettingsProvider>().formatPrice(salePrice)
                : (regularPrice == 0 ? 'Free' : context.read<SettingsProvider>().formatPrice(regularPrice)),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppTheme.primary,
              ),
            ),
            if (salePrice != null && salePrice > 0) ...[
              const SizedBox(width: 12),
              Text(
                context.read<SettingsProvider>().formatPrice(regularPrice),
                style: TextStyle(
                  fontSize: 16,
                  color: AppTheme.getTextColor(context).withValues(alpha: 0.4),
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildStatsGrid(CourseModel course) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.getCardColor(context),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            'Students',
            course.studentsCount.toString(),
            HugeIcons.strokeRoundedUserGroup,
          ),
          _buildDivider(),
          _buildStatItem(
            'Rating',
            course.averageRating.toStringAsFixed(1),
            HugeIcons.strokeRoundedStar,
          ),
          _buildDivider(),
          _buildStatItem(
            'Reviews',
            course.reviewsCount.toString(),
            HugeIcons.strokeRoundedChat01,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, dynamic icon) {
    return Column(
      children: [
        HugeIcon(icon: icon, color: AppTheme.primary, size: 20),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.getTextColor(context),
          ),
        ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.getTextColor(context).withValues(alpha: 0.5),
            ),
          ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 40,
      width: 1,
      color: AppTheme.getTextColor(context).withValues(alpha: 0.1),
    );
  }

  Widget _buildTopicsList(List<TopicModel> topics) {
    if (topics.isEmpty) {
      return const Center(child: Text('No content available yet.'));
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: topics.length,
      itemBuilder: (context, index) {
        final topic = topics[index];
        final lessons = topic.lessons;

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.getTextColor(context).withValues(alpha: 0.1)),
          ),
          child: ExpansionTile(
            title: Text(
              topic.title,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.getTextColor(context)),
            ),
            subtitle: Text(
              '${lessons.length} lessons',
              style: TextStyle(fontSize: 12, color: AppTheme.getTextColor(context).withValues(alpha: 0.5)),
            ),
            leading: CircleAvatar(
              radius: 18,
              backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  children: List.generate(lessons.length, (lIndex) {
                    final lesson = lessons[lIndex];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: HugeIcon(
                        icon: HugeIcons.strokeRoundedPlayCircle,
                        color: AppTheme.getTextColor(context).withValues(alpha: 0.3),
                        size: 20,
                      ),
                      title: Text(
                        lesson.title,
                        style: TextStyle(fontSize: 14, color: AppTheme.getTextColor(context)),
                      ),
                      trailing: Text(
                        lesson.duration ?? '',
                        style: TextStyle(fontSize: 12, color: AppTheme.getTextColor(context).withValues(alpha: 0.5)),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
