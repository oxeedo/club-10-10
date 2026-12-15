import 'package:flutter/material.dart';
import '../../models/student_model.dart';
import 'package:provider/provider.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../providers/student_provider.dart';
import '../../theme/app_theme.dart';
import 'student_detail_screen.dart';

class StudentListScreen extends StatefulWidget {
  const StudentListScreen({super.key});

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StudentProvider>().fetchStudents(page: 1);
    });

    _scrollController.addListener(() {
      if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
        final provider = context.read<StudentProvider>();
        if (!provider.isLoading && provider.pagination['current_page'] < provider.pagination['last_page']) {
          provider.fetchStudents(page: provider.pagination['current_page'] + 1);
        }
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final studentProvider = context.watch<StudentProvider>();

    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardColor,
        elevation: 0,
        title: Text(
          'My Students',
          style: TextStyle(color: AppTheme.getTextColor(context), fontWeight: FontWeight.bold),
        ),
        iconTheme: IconThemeData(color: AppTheme.getTextColor(context)),
      ),
      body: Column(
        children: [
          // Search and Filters
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Search Bar
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.getTextColor(context).withValues(alpha: 0.1)),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      studentProvider.setFilters(search: value);
                    },
                    decoration: InputDecoration(
                      hintText: 'Search students...',
                      hintStyle: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.5)),
                      prefixIcon: Icon(Icons.search, color: AppTheme.getTextColor(context).withValues(alpha: 0.5)),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    // Course Filter
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.getTextColor(context).withValues(alpha: 0.1)),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: studentProvider.selectedCourseId,
                            isExpanded: true,
                            icon: const Icon(Icons.keyboard_arrow_down, size: 20),
                            onChanged: (value) {
                              if (value != null) {
                                studentProvider.setFilters(courseId: value);
                              }
                            },
                            items: [
                              const DropdownMenuItem(
                                value: 'all',
                                child: Text('All Courses', style: TextStyle(fontSize: 13)),
                              ),
                              ...studentProvider.courses.map((course) {
                                return DropdownMenuItem(
                                  value: course.id.toString(),
                                  child: Text(
                                    course.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Sort Filter
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.getTextColor(context).withValues(alpha: 0.1)),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: studentProvider.selectedSort,
                            isExpanded: true,
                            icon: const Icon(Icons.keyboard_arrow_down, size: 20),
                            onChanged: (value) {
                              if (value != null) {
                                studentProvider.setFilters(sort: value);
                              }
                            },
                            items: const [
                              DropdownMenuItem(
                                value: 'newest',
                                child: Text('Newest First', style: TextStyle(fontSize: 13)),
                              ),
                              DropdownMenuItem(
                                value: 'oldest',
                                child: Text('Oldest First', style: TextStyle(fontSize: 13)),
                              ),
                              DropdownMenuItem(
                                value: 'name_asc',
                                child: Text('Name (A-Z)', style: TextStyle(fontSize: 13)),
                              ),
                              DropdownMenuItem(
                                value: 'progress_desc',
                                child: Text('Highest Progress', style: TextStyle(fontSize: 13)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Total Count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                Text(
                  'All Students (${studentProvider.pagination['total'] ?? 0})',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.getTextColor(context)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Student List
          Expanded(
            child: studentProvider.error != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red, size: 48),
                        const SizedBox(height: 16),
                        Text('Error: ${studentProvider.error}', style: const TextStyle(color: Colors.red)),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => studentProvider.fetchStudents(page: 1),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                : studentProvider.isLoading && studentProvider.students.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : studentProvider.students.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            HugeIcon(icon: HugeIcons.strokeRoundedUserGroup, color: AppTheme.getTextColor(context).withValues(alpha: 0.2), size: 64),
                            const SizedBox(height: 16),
                            Text('No students found', style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.5))),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => studentProvider.fetchStudents(page: 1),
                        child: ListView.separated(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(16),
                          itemCount: studentProvider.students.length + (studentProvider.isLoading ? 1 : 0),
                          separatorBuilder: (context, index) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            if (index == studentProvider.students.length) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                              );
                            }

                            final student = studentProvider.students[index];
                            return _buildStudentCard(context, student);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentCard(BuildContext context, StudentModel student) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => StudentDetailScreen(studentId: student.id),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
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
        child: Row(
          children: [
            // Avatar
            Hero(
              tag: 'student_avatar_${student.id}',
              child: CircleAvatar(
                radius: 24,
                backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                child: ClipOval(
                child: student.avatar != null
                    ? Image.network(
                        student.avatar!,
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Text(
                          student.name.substring(0, 1).toUpperCase(),
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.primary),
                        ),
                      )
                    : Text(
                        student.name.substring(0, 1).toUpperCase(),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.primary),
                      ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.name,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.getTextColor(context)),
                  ),
                  Text(
                    student.email,
                    style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.5), fontSize: 11),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _buildInfoBadge(HugeIcons.strokeRoundedBookOpen01, '${student.coursesCount} Courses'),
                      const SizedBox(width: 8),
                      _buildInfoBadge(HugeIcons.strokeRoundedCalendar01, student.enrolledAt ?? '—'),
                    ],
                  ),
                ],
              ),
            ),
            // Progress Circle
            Column(
              children: [
                SizedBox(
                  height: 36,
                  width: 36,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: student.progress / 100,
                        strokeWidth: 3,
                        backgroundColor: AppTheme.getTextColor(context).withValues(alpha: 0.1),
                        valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
                      ),
                      Text(
                        '${student.progress}%',
                        style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text('Progress', style: TextStyle(fontSize: 8, color: AppTheme.getTextColor(context).withValues(alpha: 0.5))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoBadge(dynamic icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppTheme.getBackgroundColor(context),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          HugeIcon(icon: icon, color: AppTheme.getTextColor(context).withValues(alpha: 0.4), size: 10),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.6), fontSize: 9, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
