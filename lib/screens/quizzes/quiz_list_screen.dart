import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import '../../providers/quiz_provider.dart';
import '../../theme/app_theme.dart';
import '../../models/quiz_model.dart';
import '../../models/course_model.dart';
import 'quiz_detail_screen.dart';

class QuizListScreen extends StatefulWidget {
  const QuizListScreen({super.key});

  @override
  State<QuizListScreen> createState() => _QuizListScreenState();
}

class _QuizListScreenState extends State<QuizListScreen> {
  int? _selectedCourseId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<QuizProvider>().fetchQuizzes(refresh: true);
    });
  }

  void _onCourseFilterChanged(int? courseId) {
    setState(() => _selectedCourseId = courseId);
    context.read<QuizProvider>().fetchQuizzes(courseId: courseId, refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QuizProvider>();

    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardColor,
        elevation: 0,
        title: Text('Quiz Attempts', style: TextStyle(color: AppTheme.getTextColor(context), fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: AppTheme.getTextColor(context), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: provider.isLoading && provider.quizzes.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => provider.fetchQuizzes(courseId: _selectedCourseId, refresh: true),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildSummaryCards(provider.summary),
                  const SizedBox(height: 20),
                  _buildCourseFilter(provider.courses),
                  const SizedBox(height: 20),
                  if (provider.quizzes.isEmpty)
                    _buildEmptyState()
                  else
                    ...provider.quizzes.map((q) => _buildQuizCard(q)),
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
          icon: HugeIcons.strokeRoundedQuiz02,
          label: 'Quizzes',
          value: '${summary['total_quizzes'] ?? 0}',
          color: AppTheme.primary,
        ),
        _summaryCard(
          icon: HugeIcons.strokeRoundedUserMultiple,
          label: 'Attempts',
          value: '${summary['total_attempts'] ?? 0}',
          color: AppTheme.softBlue800,
        ),
        _summaryCard(
          icon: HugeIcons.strokeRoundedCheckmarkCircle02,
          label: 'Passed',
          value: '${summary['passed_attempts'] ?? 0}',
          color: Colors.green,
        ),
        _summaryCard(
          icon: HugeIcons.strokeRoundedChart,
          label: 'Avg Score',
          value: summary['average_score'] != null ? '${summary['average_score']}%' : '—',
          color: AppTheme.softOrange800,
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
          BoxShadow(color: Theme.of(context).shadowColor.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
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

  Widget _buildQuizCard(QuizModel quiz) {
    final courseName = quiz.courseTitle ?? 'Unknown Course';
    final desc = quiz.shortDescription ?? '';
    final passRate = quiz.passRate;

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
                    color: AppTheme.softBlue800.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const HugeIcon(icon: HugeIcons.strokeRoundedQuiz02, color: AppTheme.softBlue800, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        quiz.title,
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
                             child: Text(courseName, style: TextStyle(fontSize: 12, color: AppTheme.getTextColor(context).withValues(alpha: 0.5)), overflow: TextOverflow.ellipsis),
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
                _statChip('Attempts', '${quiz.attemptsCount ?? 0}', AppTheme.getTextColor(context)),
                _statChip('Passed', '${quiz.passedAttemptsCount ?? 0}', Colors.green),
                _statChip('Pass Rate', passRate != null ? '${passRate.toStringAsFixed(1)}%' : '—', AppTheme.softBlue800),
              ],
            ),
          ),
          if (passRate != null) ...[
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: passRate / 100,
                  backgroundColor: AppTheme.getTextColor(context).withValues(alpha: 0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    passRate >= 70 ? Colors.green : passRate >= 40 ? AppTheme.softOrange800 : Colors.red,
                  ),
                  minHeight: 6,
                ),
              ),
            ),
          ],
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
                  MaterialPageRoute(builder: (context) => QuizDetailScreen(quizId: quiz.id)),
                );
              },
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  HugeIcon(icon: HugeIcons.strokeRoundedView, color: AppTheme.primary, size: 16),
                  SizedBox(width: 8),
                  Text('View Attempts', style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold)),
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
          HugeIcon(icon: HugeIcons.strokeRoundedQuiz02, color: AppTheme.getTextColor(context).withValues(alpha: 0.3), size: 64),
          const SizedBox(height: 16),
          Text('No quizzes found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context).withValues(alpha: 0.5))),
          const SizedBox(height: 8),
          Text('Create quizzes in your courses using the course builder.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.4))),
        ],
      ),
    );
  }
}
