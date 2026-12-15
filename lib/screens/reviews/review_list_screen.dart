import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../theme/app_theme.dart';
import '../../providers/review_provider.dart';
import '../../providers/course_provider.dart';
import '../../models/review_model.dart';
import '../../config/config.dart';
import '../../widgets/app_drawer.dart';

class ReviewListScreen extends StatefulWidget {
  const ReviewListScreen({super.key});

  @override
  State<ReviewListScreen> createState() => _ReviewListScreenState();
}

class _ReviewListScreenState extends State<ReviewListScreen> {
  String _selectedRating = 'all';
  String? _selectedCourseId;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchReviews();
      context.read<CourseProvider>().fetchCourses();
    });

    _scrollController.addListener(() {
      if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
        final provider = context.read<ReviewProvider>();
        if (provider.currentPage < provider.lastPage && !provider.isLoading) {
          provider.fetchReviews(
            page: provider.currentPage + 1,
            rating: _selectedRating,
            courseId: _selectedCourseId,
            isLoadMore: true,
          );
        }
      }
    });
  }

  void _fetchReviews() {
    context.read<ReviewProvider>().fetchReviews(
          rating: _selectedRating,
          courseId: _selectedCourseId,
        );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: AppBar(
        title: Text('Reviews', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context))),
        backgroundColor: Theme.of(context).cardColor,
        iconTheme: IconThemeData(color: AppTheme.getTextColor(context)),
        elevation: 0,
      ),
      drawer: const AppDrawer(),
      body: Column(
        children: [
          _buildFilters(),
          Expanded(
            child: Consumer<ReviewProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading && provider.reviews.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.error != null && provider.reviews.isEmpty) {
                  return _buildErrorView(provider.error!);
                }

                if (provider.reviews.isEmpty) {
                  return _buildEmptyView();
                }

                return RefreshIndicator(
                  onRefresh: () async => _fetchReviews(),
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.reviews.length + (provider.isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == provider.reviews.length) {
                        return const Center(child: Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator()));
                      }
                      return _buildReviewCard(provider.reviews[index]);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppTheme.getBackgroundColor(context),
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedRating,
                  isExpanded: true,
                  items: [
                    const DropdownMenuItem(value: 'all', child: Text('All Ratings')),
                    const DropdownMenuItem(value: '5', child: Text('5 Stars')),
                    const DropdownMenuItem(value: '4', child: Text('4 Stars')),
                    const DropdownMenuItem(value: '3', child: Text('3 Stars')),
                    const DropdownMenuItem(value: '2', child: Text('2 Stars')),
                    const DropdownMenuItem(value: '1', child: Text('1 Star')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedRating = value!;
                      _fetchReviews();
                    });
                  },
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Consumer<CourseProvider>(
              builder: (context, courseProvider, child) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.getBackgroundColor(context),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedCourseId ?? 'all',
                      isExpanded: true,
                      items: [
                        const DropdownMenuItem(value: 'all', child: Text('All Courses')),
                        ...courseProvider.courses.map((course) => DropdownMenuItem(
                              value: course.id.toString(),
                              child: Text(course.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                            )),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedCourseId = value == 'all' ? null : value;
                          _fetchReviews();
                        });
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(ReviewModel review) {
    final hasReplied = review.replies.isNotEmpty;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppTheme.getBackgroundColor(context),
                backgroundImage: review.user.profilePhoto != null
                    ? NetworkImage(AppConfig.getImageUrl(review.user.profilePhoto!))
                    : null,
                child: review.user.profilePhoto == null
                    ? Icon(Icons.person, color: AppTheme.getTextColor(context).withValues(alpha: 0.3))
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.user.name,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.getTextColor(context)),
                    ),
                    Text(
                      review.course.title,
                      style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.5), fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              _buildRatingBadge(review.rating),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            review.comment,
            style: TextStyle(fontSize: 14, color: AppTheme.getTextColor(context).withValues(alpha: 0.8)),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDate(review.createdAt),
                style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.4), fontSize: 11),
              ),
              TextButton.icon(
                onPressed: () => _showReplyDialog(review),
                icon: HugeIcon(
                  icon: hasReplied ? HugeIcons.strokeRoundedEdit02 : HugeIcons.strokeRoundedChat01,
                  color: Theme.of(context).primaryColor,
                  size: 16,
                ),
                label: Text(hasReplied ? 'Edit Reply' : 'Reply'),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
          if (hasReplied) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.getBackgroundColor(context),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.getTextColor(context).withValues(alpha: 0.1)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      HugeIcon(icon: HugeIcons.strokeRoundedChat01, color: Colors.blue, size: 14),
                      SizedBox(width: 8),
                      Text('Your Reply', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blue)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    review.replies[0].reply,
                    style: TextStyle(fontSize: 13, color: AppTheme.getTextColor(context).withValues(alpha: 0.7)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRatingBadge(dynamic rating) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star, color: Colors.amber, size: 14),
          const SizedBox(width: 4),
          Text(
            rating.toString(),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.amber),
          ),
        ],
      ),
    );
  }

  void _showReplyDialog(ReviewModel review) {
    final hasReplied = review.replies.isNotEmpty;
    final replyId = hasReplied ? review.replies[0].id : null;
    final initialText = hasReplied ? review.replies[0].reply : '';
    final controller = TextEditingController(text: initialText);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(hasReplied ? 'Edit Reply' : 'Post Reply'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Enter your reply...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          if (hasReplied)
            TextButton(
              onPressed: () async {
                final success = await context.read<ReviewProvider>().deleteReply(review.id, replyId!);
                if (success && context.mounted) {
                  Navigator.pop(context);
                  _fetchReviews();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Reply deleted successfully')),
                  );
                }
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isEmpty) return;
              
              bool success;
              if (hasReplied) {
                success = await context.read<ReviewProvider>().updateReply(review.id, replyId!, controller.text);
              } else {
                success = await context.read<ReviewProvider>().postReply(review.id, controller.text);
              }

              if (success && context.mounted) {
                Navigator.pop(context);
                _fetchReviews();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(hasReplied ? 'Reply updated successfully' : 'Reply posted successfully')),
                );
              }
            },
            child: Text(hasReplied ? 'Update' : 'Post'),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const HugeIcon(icon: HugeIcons.strokeRoundedAlertCircle, color: Colors.red, size: 50),
          const SizedBox(height: 16),
          Text(message),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: _fetchReviews, child: const Text('Retry')),
        ],
      ),
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          HugeIcon(icon: HugeIcons.strokeRoundedStar, color: AppTheme.getTextColor(context).withValues(alpha: 0.3), size: 50),
          const SizedBox(height: 16),
          Text('No reviews found', style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.5))),
        ],
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateStr;
    }
  }
}
