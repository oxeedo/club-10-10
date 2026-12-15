import 'package:flutter/material.dart';
import '../../models/course_model.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import '../../providers/bundle_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_theme.dart';

import 'course_detail_screen.dart';

class BundleDetailScreen extends StatefulWidget {
  final int bundleId;
  const BundleDetailScreen({super.key, required this.bundleId});

  @override
  State<BundleDetailScreen> createState() => _BundleDetailScreenState();
}

class _BundleDetailScreenState extends State<BundleDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BundleProvider>().fetchBundleDetails(widget.bundleId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bundleProvider = context.watch<BundleProvider>();
    final BundleModel? bundle = bundleProvider.bundleDetails;

    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      body: bundleProvider.isLoadingDetails
          ? const Center(child: CircularProgressIndicator())
          : bundle == null
              ? Center(child: Text(bundleProvider.error ?? 'Failed to load details'))
              : CustomScrollView(
                  slivers: [
                    _buildSliverAppBar(bundle),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTitleSection(bundle),
                            const SizedBox(height: 24),
                            _buildDescription(bundle),
                            const SizedBox(height: 32),
                            Text(
                              'Included Courses',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.getTextColor(context),
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildCoursesList(bundle.courses),
                            const SizedBox(height: 100),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildSliverAppBar(BundleModel bundle) {
    return SliverAppBar(
      expandedHeight: 250,
      pinned: true,
      elevation: 0,
      backgroundColor: AppTheme.primary,
      flexibleSpace: FlexibleSpaceBar(
        background: bundle.thumbnail != null
            ? Image.network(
                bundle.thumbnail!,
                fit: BoxFit.cover,
              )
            : Container(
                color: AppTheme.primary.withValues(alpha: 0.1),
                child: const Center(
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedPackage,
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

  Widget _buildTitleSection(BundleModel bundle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Course Bundle',
                style: TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            Text(
              context.read<SettingsProvider>().formatPrice(bundle.price),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppTheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          bundle.title,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
            color: AppTheme.getTextColor(context),
          ),
        ),
      ],
    );
  }

  Widget _buildDescription(BundleModel bundle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Description',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.getTextColor(context),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          bundle.description ?? 'No description available.',
          style: TextStyle(
            fontSize: 15,
            color: AppTheme.getTextColor(context).withValues(alpha: 0.6),
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildCoursesList(List<CourseModel> courses) {
    if (courses.isEmpty) {
      return Center(child: Text('No courses in this bundle.', style: TextStyle(color: AppTheme.getTextColor(context))));
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: courses.length,
      itemBuilder: (context, index) {
        final course = courses[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: AppTheme.getCardColor(context),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.getTextColor(context).withValues(alpha: 0.1)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ListTile(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CourseDetailScreen(courseId: course.id),
                ),
              );
            },
            contentPadding: const EdgeInsets.all(12),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: course.thumbnail != null
                  ? Image.network(
                      course.thumbnail!,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: 60,
                      height: 60,
                      color: AppTheme.getTextColor(context).withValues(alpha: 0.1),
                      child: Center(
                        child: HugeIcon(icon: HugeIcons.strokeRoundedBook01, color: AppTheme.getTextColor(context).withValues(alpha: 0.3), size: 24),
                      ),
                    ),
            ),
            title: Text(
              course.title,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context)),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              course.salePrice != null && course.salePrice! > 0
                  ? 'Price: ${context.read<SettingsProvider>().formatPrice(course.salePrice!)}'
                  : 'Price: ${context.read<SettingsProvider>().formatPrice(course.regularPrice)}',
              style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w500, fontSize: 12),
            ),
            trailing: Icon(Icons.arrow_forward_ios, size: 14, color: AppTheme.getTextColor(context).withValues(alpha: 0.3)),
          ),
        );
      },
    );
  }
}
