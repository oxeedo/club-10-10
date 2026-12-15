import 'package:flutter/material.dart';
import '../../models/course_model.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import '../../providers/course_provider.dart';
import '../../providers/bundle_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_theme.dart';
import 'course_detail_screen.dart';
import 'bundle_detail_screen.dart';

class CourseListScreen extends StatefulWidget {
  const CourseListScreen({super.key});

  @override
  State<CourseListScreen> createState() => _CourseListScreenState();
}

class _CourseListScreenState extends State<CourseListScreen> {
  final ScrollController _courseScrollController = ScrollController();
  final ScrollController _bundleScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _courseScrollController.addListener(_onCourseScroll);
    _bundleScrollController.addListener(_onBundleScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CourseProvider>().fetchCourses(refresh: true);
      context.read<BundleProvider>().fetchBundles(refresh: true);
    });
  }

  void _onCourseScroll() {
    if (_courseScrollController.position.pixels >=
        _courseScrollController.position.maxScrollExtent - 200) {
      context.read<CourseProvider>().fetchCourses();
    }
  }

  void _onBundleScroll() {
    if (_bundleScrollController.position.pixels >=
        _bundleScrollController.position.maxScrollExtent - 200) {
      context.read<BundleProvider>().fetchBundles();
    }
  }

  @override
  void dispose() {
    _courseScrollController.dispose();
    _bundleScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppTheme.getBackgroundColor(context),
        appBar: AppBar(
        backgroundColor: Theme.of(context).cardColor,
        elevation: 0,
          title: Text(
            'My Courses',
            style: TextStyle(
              color: AppTheme.getTextColor(context),
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          centerTitle: true,
          bottom: TabBar(
            labelColor: AppTheme.primary,
            unselectedLabelColor: AppTheme.getTextColor(context).withValues(alpha: 0.5),
            indicatorColor: AppTheme.primary,
            indicatorWeight: 3,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.getTextColor(context)),
            tabs: const [
              Tab(text: 'Courses'),
              Tab(text: 'Bundles'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildCourseTab(),
            _buildBundleTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildCourseTab() {
    final courseProvider = context.watch<CourseProvider>();
    return courseProvider.isLoading && courseProvider.courses.isEmpty
        ? const Center(child: CircularProgressIndicator())
        : courseProvider.error != null && courseProvider.courses.isEmpty
            ? Center(child: Text(courseProvider.error!))
            : RefreshIndicator(
                onRefresh: () => courseProvider.fetchCourses(refresh: true),
                child: GridView.builder(
                  controller: _courseScrollController,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.65,
                  ),
                  itemCount: courseProvider.courses.length +
                      (courseProvider.hasMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == courseProvider.courses.length) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final course = courseProvider.courses[index];
                    return _buildCourseCard(course);
                  },
                ),
              );
  }

  Widget _buildBundleTab() {
    final bundleProvider = context.watch<BundleProvider>();
    if (bundleProvider.isLoading && bundleProvider.bundles.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (bundleProvider.error != null && bundleProvider.bundles.isEmpty) {
      return Center(child: Text(bundleProvider.error!));
    }
    if (bundleProvider.bundles.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => bundleProvider.fetchBundles(refresh: true),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            SizedBox(height: MediaQuery.of(context).size.height * 0.2),
            HugeIcon(icon: HugeIcons.strokeRoundedPackage, color: AppTheme.getTextColor(context).withValues(alpha: 0.3), size: 64),
            const SizedBox(height: 16),
            Text(
              'No bundles found',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: AppTheme.getTextColor(context).withValues(alpha: 0.5), fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Create a bundle to sell multiple courses together.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppTheme.getTextColor(context).withValues(alpha: 0.4)),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => bundleProvider.fetchBundles(refresh: true),
      child: ListView.builder(
        controller: _bundleScrollController,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        itemCount: bundleProvider.bundles.length +
            (bundleProvider.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == bundleProvider.bundles.length) {
            return const Center(child: CircularProgressIndicator());
          }
          final bundle = bundleProvider.bundles[index];
          return _buildBundleCard(bundle);
        },
      ),
    );
  }

  Widget _buildCourseCard(CourseModel course) {
    final double regularPrice = course.regularPrice;
    final double? salePrice = course.salePrice;
    final int bundlesCount = course.bundlesCount;
    final double rating = course.averageRating;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CourseDetailScreen(courseId: course.id),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).shadowColor.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 12,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                child: Stack(
                   children: [
                     course.thumbnail != null
                         ? Image.network(
                             course.thumbnail!,
                             width: double.infinity,
                             height: double.infinity,
                             fit: BoxFit.cover,
                           )
                        : Container(
                            color: AppTheme.getBackgroundColor(context),
                            child: Center(
                              child: HugeIcon(
                                icon: HugeIcons.strokeRoundedImage01,
                                color: AppTheme.getTextColor(context),
                                size: 30,
                              ),
                            ),
                          ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const HugeIcon(icon: HugeIcons.strokeRoundedStar, color: Colors.orange, size: 10),
                            const SizedBox(width: 4),
                            Text(
                              rating.toStringAsFixed(1),
                              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (bundlesCount > 0)
                      Positioned(
                        top: 10,
                        left: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              HugeIcon(icon: HugeIcons.strokeRoundedPackage, color: Colors.white, size: 10),
                              SizedBox(width: 4),
                              Text(
                                'Bundle',
                                style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 11,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        height: 1.3,
                        color: AppTheme.getTextColor(context),
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        HugeIcon(
                          icon: HugeIcons.strokeRoundedUserGroup,
                          color: AppTheme.getTextColor(context).withValues(alpha: 0.5),
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${course.studentsCount}',
                          style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.5), fontSize: 11, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (salePrice != null && salePrice > 0)
                                Text(
                                  context.read<SettingsProvider>().formatPrice(regularPrice),
                                  style: TextStyle(
                                    color: AppTheme.getTextColor(context).withValues(alpha: 0.4),
                                    fontSize: 10,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              Text(
                                salePrice != null && salePrice > 0 
                                  ? context.read<SettingsProvider>().formatPrice(salePrice)
                                  : (regularPrice == 0 ? 'Free' : context.read<SettingsProvider>().formatPrice(regularPrice)),
                                style: TextStyle(
                                  color: AppTheme.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                         Container(
                           padding: const EdgeInsets.all(6),
                           decoration: BoxDecoration(
                             color: AppTheme.primary.withValues(alpha: 0.1),
                             borderRadius: BorderRadius.circular(10),
                           ),
                           child: Icon(
                             Icons.arrow_forward_rounded,
                             size: 14,
                             color: AppTheme.primary,
                           ),
                         ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBundleCard(BundleModel bundle) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BundleDetailScreen(bundleId: bundle.id),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).shadowColor.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              child: Stack(
                children: [
                  bundle.thumbnail != null
                      ? Image.network(
                          bundle.thumbnail!,
                          width: double.infinity,
                          height: 160,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          height: 160,
                          width: double.infinity,
                          color: AppTheme.getBackgroundColor(context),
                          child: Center(
                            child: HugeIcon(
                              icon: HugeIcons.strokeRoundedPackage,
                              color: AppTheme.getTextColor(context).withValues(alpha: 0.3),
                              size: 40,
                            ),
                          ),
                        ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        context.read<SettingsProvider>().formatPrice(bundle.price),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    bundle.title,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.getTextColor(context)),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      HugeIcon(icon: HugeIcons.strokeRoundedBook01, color: AppTheme.getTextColor(context).withValues(alpha: 0.3), size: 16),
                      const SizedBox(width: 6),
                      Text(
                        '${bundle.coursesCount} Courses included',
                        style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.5), fontSize: 13),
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
  }
}
