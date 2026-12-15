import 'package:flutter/material.dart';
import '../../models/assignment_model.dart';
import '../../models/course_model.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import '../../providers/assignment_provider.dart';
import '../../theme/app_theme.dart';
import 'assignment_detail_screen.dart';

class AssignmentListScreen extends StatefulWidget {
  const AssignmentListScreen({super.key});

  @override
  State<AssignmentListScreen> createState() => _AssignmentListScreenState();
}

class _AssignmentListScreenState extends State<AssignmentListScreen> {
  int? _selectedCourseId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AssignmentProvider>().fetchAssignments(refresh: true);
    });
  }

  void _onCourseFilterChanged(int? courseId) {
    setState(() => _selectedCourseId = courseId);
    context.read<AssignmentProvider>().fetchAssignments(courseId: courseId, refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AssignmentProvider>();

    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardColor,
        elevation: 0,
        title: Text('Assignments', style: TextStyle(color: AppTheme.getTextColor(context), fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: AppTheme.getTextColor(context), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: provider.isLoading && provider.assignments.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => provider.fetchAssignments(courseId: _selectedCourseId, refresh: true),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildSummaryCards(provider.summary),
                  const SizedBox(height: 20),
                  _buildCourseFilter(provider.courses),
                  const SizedBox(height: 20),
                  if (provider.assignments.isEmpty)
                    _buildEmptyState()
                  else
                    ...provider.assignments.map((a) => _buildAssignmentCard(a)),
                ],
              ),
            ),
    );
  }

  Widget _buildSummaryCards(Map<String, dynamic> summary) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.1,
      children: [
        _summaryCard(
          icon: HugeIcons.strokeRoundedTask01,
          label: 'Assignments',
          value: '${summary['total_assignments'] ?? 0}',
          color: AppTheme.primary,
        ),
        _summaryCard(
          icon: HugeIcons.strokeRoundedInbox,
          label: 'Submissions',
          value: '${summary['total_submissions'] ?? 0}',
          color: AppTheme.softBlue800,
        ),
        _summaryCard(
          icon: HugeIcons.strokeRoundedClock01,
          label: 'Pending',
          value: '${summary['pending_submissions'] ?? 0}',
          color: AppTheme.softOrange800,
        ),
        _summaryCard(
          icon: HugeIcons.strokeRoundedCheckmarkCircle02,
          label: 'Graded',
          value: '${summary['graded_submissions'] ?? 0}',
          color: Colors.green,
        ),
      ],
    );
  }

  Widget _summaryCard({
    required dynamic icon,
    required String label,
    required String value,
    required Color color,
  }) {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: HugeIcon(icon: icon, color: color, size: 20),
          ),
          const SizedBox(height: 10),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: TextStyle(fontSize: 12, color: AppTheme.getTextColor(context).withValues(alpha: 0.5))),
        ],
      ),
    );
  }

  Widget _buildCourseFilter(List<CourseModel> courses) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Theme.of(context).shadowColor.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int?>(
          isExpanded: true,
          value: _selectedCourseId,
          hint: const Text('Filter by course'),
          icon: const Icon(Icons.filter_list),
          items: [
            const DropdownMenuItem<int?>(value: null, child: Text('All Courses')),
            ...courses.map((c) => DropdownMenuItem<int?>(
                  value: c.id,
                  child: Text(c.title, overflow: TextOverflow.ellipsis),
                )),
          ],
          onChanged: _onCourseFilterChanged,
        ),
      ),
    );
  }

  Widget _buildAssignmentCard(AssignmentModel assignment) {
    final courseName = assignment.courseTitle ?? 'No Course';
    final desc = assignment.shortDescription ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Theme.of(context).shadowColor.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const HugeIcon(icon: HugeIcons.strokeRoundedFileAttachment, color: AppTheme.primary, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        assignment.title,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.getTextColor(context)),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          HugeIcon(icon: HugeIcons.strokeRoundedMortarboard01, color: AppTheme.getTextColor(context).withValues(alpha: 0.4), size: 14),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              courseName,
                              style: TextStyle(fontSize: 12, color: AppTheme.getTextColor(context).withValues(alpha: 0.5)),
                              overflow: TextOverflow.ellipsis,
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
          if (desc.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(desc, style: TextStyle(fontSize: 13, color: AppTheme.getTextColor(context).withValues(alpha: 0.7), height: 1.4), maxLines: 2, overflow: TextOverflow.ellipsis),
            ),
          const SizedBox(height: 12),
          // Stats row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _statChip('Total', '${assignment.submissionsCount}', AppTheme.getTextColor(context)),
                _statChip('Pending', '${assignment.pendingSubmissionsCount}', AppTheme.softOrange800),
                _statChip('Graded', '${assignment.gradedSubmissionsCount}', Colors.green),
                _statChip('Returned', '${assignment.returnedSubmissionsCount}', Colors.blue),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Footer
          Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: AppTheme.getTextColor(context).withValues(alpha: 0.05))),
            ),
            child: TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AssignmentDetailScreen(assignmentId: assignment.id)),
                );
              },
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  HugeIcon(icon: HugeIcons.strokeRoundedView, color: AppTheme.primary, size: 16),
                  SizedBox(width: 8),
                  Text('View Submissions', style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statChip(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: color)),
          Text(label, style: TextStyle(fontSize: 10, color: AppTheme.getTextColor(context).withValues(alpha: 0.5))),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(48),
      child: Column(
        children: [
          HugeIcon(icon: HugeIcons.strokeRoundedTask01, color: AppTheme.getTextColor(context).withValues(alpha: 0.3), size: 64),
          const SizedBox(height: 16),
          Text('No assignments found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context).withValues(alpha: 0.5))),
          const SizedBox(height: 8),
          Text('Create assignments in your courses using the course builder.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.4))),
        ],
      ),
    );
  }
}
