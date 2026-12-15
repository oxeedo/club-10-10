import 'package:flutter/material.dart';
import '../../models/assignment_model.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/assignment_provider.dart';
import '../../theme/app_theme.dart';
import '../../config/config.dart';

class SubmissionDetailScreen extends StatefulWidget {
  final int submissionId;
  const SubmissionDetailScreen({super.key, required this.submissionId});

  @override
  State<SubmissionDetailScreen> createState() => _SubmissionDetailScreenState();
}

class _SubmissionDetailScreenState extends State<SubmissionDetailScreen> {
  final _gradeController = TextEditingController();
  final _notesController = TextEditingController();
  String _selectedStatus = 'pending';
  bool _isSaving = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AssignmentProvider>().fetchSubmissionDetail(widget.submissionId);
    });
  }

  @override
  void dispose() {
    _gradeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _populateForm(SubmissionModel submission) {
    if (_isInitialized) return;

    if (submission.grade != null) {
      _gradeController.text = submission.grade.toString();
    }
    if (submission.instructorNotes != null) {
      _notesController.text = submission.instructorNotes!;
    }
    _selectedStatus = submission.status;
    _isInitialized = true;
  }

  Future<void> _saveGrade() async {
    setState(() => _isSaving = true);

    final grade = int.tryParse(_gradeController.text.trim());
    final success = await context.read<AssignmentProvider>().gradeSubmission(
          widget.submissionId,
          status: _selectedStatus,
          grade: grade,
          instructorNotes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        );

    setState(() => _isSaving = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Submission updated successfully!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AssignmentProvider>();
    final SubmissionModel? submission = provider.currentSubmission;

    if (submission != null) {
      _populateForm(submission);
    }

    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardColor,
        elevation: 0,
        title: Text('Review Submission', style: TextStyle(color: AppTheme.getTextColor(context), fontWeight: FontWeight.bold, fontSize: 16)),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: AppTheme.getTextColor(context), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: provider.isLoadingDetail && submission == null
          ? const Center(child: CircularProgressIndicator())
          : submission == null
              ? const Center(child: Text('Failed to load submission'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildStudentHeader(submission),
                      const SizedBox(height: 20),
                      _buildSubmissionContent(submission),
                      const SizedBox(height: 20),
                      _buildUploadedFiles(submission),
                      const SizedBox(height: 20),
                      _buildGradingForm(),
                    ],
                  ),
                ),
    );
  }

  Widget _buildStudentHeader(SubmissionModel submission) {
    final status = submission.status;
    final grade = submission.grade;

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
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Theme.of(context).shadowColor.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppTheme.getBackgroundColor(context),
                  shape: BoxShape.circle,
                  image: submission.studentPhoto != null
                      ? DecorationImage(image: NetworkImage(AppConfig.getImageUrl(submission.studentPhoto!)), fit: BoxFit.cover)
                      : null,
                ),
                child: submission.studentPhoto == null
                    ? Center(child: HugeIcon(icon: HugeIcons.strokeRoundedUser, color: AppTheme.getTextColor(context).withValues(alpha: 0.3), size: 24))
                    : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(submission.studentName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                    if (submission.studentEmail != null)
                      Text(submission.studentEmail!, style: TextStyle(fontSize: 12, color: AppTheme.getTextColor(context).withValues(alpha: 0.5))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _metaItem('Submitted', _formatDate(submission.submittedAt)),
              const SizedBox(width: 16),
              _metaItem('Status', status[0].toUpperCase() + status.substring(1), color: statusColor),
              const SizedBox(width: 16),
              _metaItem('Grade', grade != null ? '$grade%' : 'Ungraded'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metaItem(String label, String value, {Color? color}) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: AppTheme.getTextColor(context).withValues(alpha: 0.5))),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color ?? AppTheme.getTextColor(context)),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmissionContent(SubmissionModel submission) {
    final text = submission.submissionText;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Theme.of(context).shadowColor.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              HugeIcon(icon: HugeIcons.strokeRoundedTextCreation, color: AppTheme.primary, size: 18),
              SizedBox(width: 8),
              Text('Submission Content', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            text != null && text.isNotEmpty ? text : 'No written response provided.',
            style: TextStyle(
              fontSize: 14,
              height: 1.6,
              color: text != null && text.isNotEmpty ? AppTheme.getTextColor(context) : AppTheme.getTextColor(context).withValues(alpha: 0.4),
              fontStyle: text != null && text.isNotEmpty ? FontStyle.normal : FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadedFiles(SubmissionModel submission) {
    final files = submission.files;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Theme.of(context).shadowColor.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const HugeIcon(icon: HugeIcons.strokeRoundedAttachment01, color: AppTheme.primary, size: 18),
              const SizedBox(width: 8),
              const Text('Uploaded Files', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const Spacer(),
              Text('${files.length} file(s)', style: TextStyle(fontSize: 12, color: AppTheme.getTextColor(context).withValues(alpha: 0.4))),
            ],
          ),
          const SizedBox(height: 12),
          if (files.isEmpty)
            Text('No files uploaded.', style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.4), fontStyle: FontStyle.italic))
          else
            ...files.map<Widget>((file) => _buildFileItem(file)),
        ],
      ),
    );
  }

  Widget _buildFileItem(SubmissionFileModel file) {
    final name = file.originalFilename;
    final size = file.fileSize;
    final url = file.fileUrl;
    final ext = name.contains('.') ? name.split('.').last.toUpperCase() : 'FILE';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.getBackgroundColor(context).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.getTextColor(context).withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const HugeIcon(icon: HugeIcons.strokeRoundedFile02, color: AppTheme.primary, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), overflow: TextOverflow.ellipsis),
                Text(
                  '$ext • ${size != null ? '${((num.tryParse(size.toString()) ?? 0) / 1024).toStringAsFixed(1)} KB' : 'Unknown size'}',
                  style: TextStyle(fontSize: 11, color: AppTheme.getTextColor(context).withValues(alpha: 0.5)),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () async {
              final uri = Uri.parse(url);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
            icon: const HugeIcon(icon: HugeIcons.strokeRoundedDownload04, color: AppTheme.primary, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildGradingForm() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Theme.of(context).shadowColor.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              HugeIcon(icon: HugeIcons.strokeRoundedCheckmarkCircle02, color: AppTheme.primary, size: 18),
              SizedBox(width: 8),
              Text('Grade & Feedback', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            ],
          ),
          const SizedBox(height: 20),
          // Status dropdown
          const Text('Status', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              border: Border.all(color: AppTheme.getTextColor(context).withValues(alpha: 0.1)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: _selectedStatus,
                items: const [
                  DropdownMenuItem(value: 'pending', child: Text('Pending')),
                  DropdownMenuItem(value: 'graded', child: Text('Graded')),
                  DropdownMenuItem(value: 'returned', child: Text('Returned')),
                ],
                onChanged: (v) => setState(() => _selectedStatus = v!),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Grade input
          const Text('Grade (%)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 8),
          TextFormField(
            controller: _gradeController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: 'Enter a value between 0 and 100',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppTheme.getTextColor(context).withValues(alpha: 0.1))),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
          const SizedBox(height: 16),
          // Feedback
          const Text('Feedback', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 8),
          TextFormField(
            controller: _notesController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Provide feedback or instructions for the student',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppTheme.getTextColor(context).withValues(alpha: 0.1))),
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isSaving ? null : _saveGrade,
              icon: _isSaving
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const HugeIcon(icon: HugeIcons.strokeRoundedFloppyDisk, color: Colors.white, size: 18),
              label: Text(_isSaving ? 'Saving...' : 'Save Updates'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '—';
    try {
      final d = DateTime.parse(dateStr);
      const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${months[d.month]} ${d.day}, ${d.year}';
    } catch (_) {
      return dateStr;
    }
  }
}
