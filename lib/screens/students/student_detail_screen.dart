import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../providers/student_provider.dart';
import '../../providers/chat_provider.dart';
import '../../models/student_model.dart';
import '../../theme/app_theme.dart';
import '../messages/chat_detail_screen.dart';

class StudentDetailScreen extends StatefulWidget {
  final int studentId;
  const StudentDetailScreen({super.key, required this.studentId});

  @override
  State<StudentDetailScreen> createState() => _StudentDetailScreenState();
}

class _StudentDetailScreenState extends State<StudentDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StudentProvider>().fetchStudentDetails(widget.studentId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudentProvider>();
    final student = provider.selectedStudent;
    final stats = provider.studentStats;
    final courses = provider.enrolledCourses;

    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardColor,
        elevation: 0,
        title: Text('Student Profile', style: TextStyle(color: AppTheme.getTextColor(context), fontWeight: FontWeight.bold)),
        iconTheme: IconThemeData(color: AppTheme.getTextColor(context)),
      ),
      body: provider.isLoadingDetails
          ? const Center(child: CircularProgressIndicator())
          : student == null
              ? const Center(child: Text('Student not found'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Card
                      _buildProfileHeader(student),
                      const SizedBox(height: 24),

                      // Stats Section
                      _buildStatsGrid(stats),
                      const SizedBox(height: 24),

                      // Enrolled Courses Section
                      Text(
                        'Enrolled Courses',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context)),
                      ),
                      const SizedBox(height: 12),
                      if (courses.isEmpty)
                        const Center(child: Text('No enrolled courses'))
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: courses.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final course = courses[index];
                            return _buildCourseCard(course);
                          },
                        ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildProfileHeader(StudentModel student) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.getTextColor(context).withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Hero(
            tag: 'student_avatar_${student.id}',
            child: CircleAvatar(
              radius: 40,
              backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
              child: ClipOval(
                child: student.avatar != null
                    ? Image.network(
                        student.avatar!,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Text(
                          student.name.substring(0, 1).toUpperCase(),
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.primary),
                        ),
                      )
                    : Text(
                        student.name.substring(0, 1).toUpperCase(),
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.primary),
                      ),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.name,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context)),
                ),
                Text(
                  student.email,
                  style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.5), fontSize: 13),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.circle, color: Colors.green, size: 8),
                          SizedBox(width: 6),
                          Text(
                            'ACTIVE',
                            style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () async {
                        final chatProvider = context.read<ChatProvider>();
                        final result = await chatProvider.startConversation(student.id);
                        if (result != null && result['success']) {
                          if (mounted) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ChatDetailScreen(
                                  conversation: result['conversation'],
                                ),
                              ),
                            );
                          }
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            HugeIcon(icon: HugeIcons.strokeRoundedChat01, color: AppTheme.primary, size: 12),
                            SizedBox(width: 6),
                            Text(
                              'MESSAGE',
                              style: TextStyle(color: AppTheme.primary, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(StudentStatsModel? stats) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.6,
      children: [
        _buildStatItem('Total Courses', stats?.totalCourses.toString() ?? '0', HugeIcons.strokeRoundedBook01, Colors.blue),
        _buildStatItem('Completed', stats?.completedCourses.toString() ?? '0', HugeIcons.strokeRoundedCheckmarkCircle02, Colors.green),
        _buildStatItem('Completion Rate', '${stats?.avgProgress ?? 0}%', HugeIcons.strokeRoundedAnalytics01, Colors.orange),
        _buildStatItem('Average Score', '${stats?.avgScore ?? 0}%', HugeIcons.strokeRoundedStar, Colors.purple),
      ],
    );
  }

  Widget _buildStatItem(String label, String value, dynamic icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.getTextColor(context).withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              HugeIcon(icon: icon, color: color, size: 16),
              const SizedBox(width: 8),
              Text(label, style: TextStyle(fontSize: 10, color: AppTheme.getTextColor(context).withValues(alpha: 0.5), fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context))),
        ],
      ),
    );
  }

  Widget _buildCourseCard(EnrollmentModel course) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.getTextColor(context).withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: course.thumbnail != null && course.thumbnail!.isNotEmpty
                    ? Image.network(
                        course.thumbnail!,
                        height: 50,
                        width: 50,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          height: 50,
                          width: 50,
                          color: AppTheme.getBackgroundColor(context),
                          child: Icon(Icons.image, color: AppTheme.getTextColor(context).withValues(alpha: 0.3), size: 20),
                        ),
                      )
                    : Container(
                        height: 50,
                        width: 50,
                        color: AppTheme.getBackgroundColor(context),
                        child: Icon(Icons.image, color: AppTheme.getTextColor(context).withValues(alpha: 0.3), size: 20),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.getTextColor(context)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Enrolled: ${course.enrollmentDate ?? '—'}',
                      style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.5), fontSize: 11),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${course.progress}%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.primary)),
                  Text('Progress', style: TextStyle(fontSize: 10, color: AppTheme.getTextColor(context).withValues(alpha: 0.5))),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: course.progress / 100,
              minHeight: 6,
              backgroundColor: AppTheme.getTextColor(context).withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${course.completedLessons} of ${course.lessonsCount} Lessons Completed',
                style: TextStyle(fontSize: 10, color: AppTheme.getTextColor(context).withValues(alpha: 0.5)),
              ),
              if (course.progress == 100)
                const Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 12),
                    SizedBox(width: 4),
                    Text('COMPLETED', style: TextStyle(color: Colors.green, fontSize: 9, fontWeight: FontWeight.bold)),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
