import 'package:flutter/material.dart';
import '../../models/assignment_model.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import '../../providers/assignment_provider.dart';
import '../../theme/app_theme.dart';
import '../../config/config.dart';
import 'submission_detail_screen.dart';

class AssignmentDetailScreen extends StatefulWidget {
  final int assignmentId;
  const AssignmentDetailScreen({super.key, required this.assignmentId});

  @override
  State<AssignmentDetailScreen> createState() => _AssignmentDetailScreenState();
}

class _AssignmentDetailScreenState extends State<AssignmentDetailScreen> {
  String? _statusFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AssignmentProvider>().fetchAssignmentDetail(widget.assignmentId);
    });
  }

  void _onStatusChanged(String? status) {
    setState(() => _statusFilter = status);
    context.read<AssignmentProvider>().fetchAssignmentDetail(widget.assignmentId, status: status);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AssignmentProvider>();
    final AssignmentModel? assignment = provider.currentAssignment;

    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardColor,
        elevation: 0,
        title: Text(
          assignment != null ? assignment.title : 'Assignment',
          style: TextStyle(color: AppTheme.getTextColor(context), fontWeight: FontWeight.bold, fontSize: 16),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: AppTheme.getTextColor(context), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: provider.isLoadingDetail && provider.submissions.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => provider.fetchAssignmentDetail(widget.assignmentId, status: _statusFilter),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (assignment != null) ...[
                    _buildSummaryCounts(assignment),
                    const SizedBox(height: 16),
                  ],
                  _buildStatusFilter(),
                  const SizedBox(height: 16),
                  if (provider.submissions.isEmpty)
                    _buildEmptyState()
                  else
                    ...provider.submissions.map((s) => _buildSubmissionCard(s)),
                ],
              ),
            ),
    );
  }

  Widget _buildSummaryCounts(AssignmentModel assignment) {
    return Row(
      children: [
        _countChip('Total', assignment.submissionsCount, AppTheme.getTextColor(context)),
        const SizedBox(width: 8),
        _countChip('Pending', assignment.pendingSubmissionsCount, AppTheme.softOrange800),
        const SizedBox(width: 8),
        _countChip('Graded', assignment.gradedSubmissionsCount, Colors.green),
        const SizedBox(width: 8),
        _countChip('Returned', assignment.returnedSubmissionsCount, Colors.blue),
      ],
    );
  }

  Widget _countChip(String label, int count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: Theme.of(context).shadowColor.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          children: [
            Text('$count', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
            Text(label, style: TextStyle(fontSize: 10, color: AppTheme.getTextColor(context).withValues(alpha: 0.5))),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusFilter() {
    final filters = [
      {'label': 'All', 'value': null},
      {'label': 'Pending', 'value': 'pending'},
      {'label': 'Graded', 'value': 'graded'},
      {'label': 'Returned', 'value': 'returned'},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((f) {
          final isActive = _statusFilter == f['value'];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              selected: isActive,
              label: Text(f['label']!),
              onSelected: (_) => _onStatusChanged(f['value']),
              backgroundColor: Theme.of(context).cardColor,
              selectedColor: AppTheme.primary.withValues(alpha: 0.15),
              labelStyle: TextStyle(
                color: isActive ? AppTheme.primary : AppTheme.getTextColor(context).withValues(alpha: 0.5),
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
              side: BorderSide(color: isActive ? AppTheme.primary : AppTheme.getTextColor(context).withValues(alpha: 0.1)),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSubmissionCard(SubmissionModel submission) {
    final status = submission.status;
    final grade = submission.grade;
    final submittedAt = submission.submittedAt;

    Color statusColor;
    switch (status) {
      case 'graded':
        statusColor = Colors.green;
        break;
      case 'returned':
        statusColor = Colors.blue;
        break;
      default:
        statusColor = AppTheme.softOrange800;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Theme.of(context).shadowColor.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => SubmissionDetailScreen(submissionId: submission.id)),
          ).then((_) {
            // Refresh when returning from grading
            if (mounted) {
              context.read<AssignmentProvider>().fetchAssignmentDetail(widget.assignmentId, status: _statusFilter);
            }
          });
        },
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppTheme.getBackgroundColor(context),
            shape: BoxShape.circle,
            image: submission.studentPhoto != null
                ? DecorationImage(image: NetworkImage(AppConfig.getImageUrl(submission.studentPhoto!)), fit: BoxFit.cover)
                : null,
          ),
          child: submission.studentPhoto == null
              ? Center(child: HugeIcon(icon: HugeIcons.strokeRoundedUser, color: AppTheme.getTextColor(context).withValues(alpha: 0.3), size: 20))
              : null,
        ),
        title: Text(
          submission.studentName,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.getTextColor(context)),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (submittedAt != null)
              Text(
                'Submitted: ${_formatDate(submittedAt)}',
                style: TextStyle(fontSize: 12, color: AppTheme.getTextColor(context).withValues(alpha: 0.5)),
              ),
            const SizedBox(height: 6),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    status[0].toUpperCase() + status.substring(1),
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: statusColor),
                  ),
                ),
                if (grade != null) ...[
                  const SizedBox(width: 8),
                  Text('Grade: $grade%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context))),
                ],
              ],
            ),
          ],
        ),
        trailing: Icon(Icons.arrow_forward_ios, size: 14, color: AppTheme.getTextColor(context).withValues(alpha: 0.3)),
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final d = DateTime.parse(dateStr);
      return '${_monthName(d.month)} ${d.day}, ${d.year}';
    } catch (_) {
      return dateStr;
    }
  }

  String _monthName(int m) {
    const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[m];
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(48),
      child: Column(
        children: [
          HugeIcon(icon: HugeIcons.strokeRoundedInbox, color: AppTheme.getTextColor(context).withValues(alpha: 0.3), size: 64),
          const SizedBox(height: 16),
          Text('No submissions found', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context).withValues(alpha: 0.5))),
        ],
      ),
    );
  }
}
