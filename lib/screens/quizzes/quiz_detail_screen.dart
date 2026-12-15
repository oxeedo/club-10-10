import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import '../../providers/quiz_provider.dart';
import '../../theme/app_theme.dart';


import '../../models/quiz_model.dart';

class QuizDetailScreen extends StatefulWidget {
  final int quizId;
  const QuizDetailScreen({super.key, required this.quizId});

  @override
  State<QuizDetailScreen> createState() => _QuizDetailScreenState();
}

class _QuizDetailScreenState extends State<QuizDetailScreen> {
  String? _statusFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<QuizProvider>().fetchQuizDetail(widget.quizId);
    });
  }

  void _onStatusChanged(String? status) {
    setState(() => _statusFilter = status);
    context.read<QuizProvider>().fetchQuizDetail(widget.quizId, status: status);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QuizProvider>();
    final quiz = provider.currentQuiz;
    final stats = provider.stats;

    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardColor,
        elevation: 0,
        title: Text(
          quiz != null ? quiz.title : 'Quiz',
          style: TextStyle(color: AppTheme.getTextColor(context), fontWeight: FontWeight.bold, fontSize: 16),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: AppTheme.getTextColor(context), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: provider.isLoadingDetail && provider.attempts.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => provider.fetchQuizDetail(widget.quizId, status: _statusFilter),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (quiz != null) _buildQuizInfo(quiz),
                  const SizedBox(height: 16),
                  if (stats.isNotEmpty) _buildStatsGrid(stats),
                  const SizedBox(height: 16),
                  _buildStatusFilter(),
                  const SizedBox(height: 16),
                  if (provider.attempts.isEmpty)
                    _buildEmptyState()
                  else
                    ...provider.attempts.map((a) => _buildAttemptCard(a)),
                ],
              ),
            ),
    );
  }

  Widget _buildQuizInfo(QuizModel quiz) {
    final topic = quiz.topic;
    final course = topic != null ? topic['course'] : null;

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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.softBlue800.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const HugeIcon(icon: HugeIcons.strokeRoundedQuiz02, color: AppTheme.softBlue800, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(quiz.title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: AppTheme.getTextColor(context))),
                    if (course != null)
                      Text(
                        course['title'] ?? '',
                        style: TextStyle(fontSize: 13, color: AppTheme.getTextColor(context).withValues(alpha: 0.5)),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _infoChip(Icons.check_circle_outline, 'Pass: ${quiz.passingScore ?? 0}%', Colors.green),
              const SizedBox(width: 12),
              if (quiz.timeLimit != null)
                _infoChip(Icons.timer_outlined, '${quiz.timeLimit} min', AppTheme.softOrange800),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(Map<String, dynamic> stats) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.1,
      children: [
        _statCard('Total', '${stats['total_attempts'] ?? 0}', AppTheme.getTextColor(context)),
        _statCard('Passed', '${stats['passed_attempts'] ?? 0}', Colors.green),
        _statCard('Failed', '${stats['failed_attempts'] ?? 0}', Colors.red),
        _statCard('Avg Score', stats['average_score'] != null ? '${stats['average_score']}%' : '—', AppTheme.softBlue800),
        _statCard('Best Score', stats['best_score'] != null ? '${stats['best_score']}%' : '—', AppTheme.primary),
        _statCard('Avg Time', stats['average_time'] ?? '—', AppTheme.softOrange800),
      ],
    );
  }

  Widget _statCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Theme.of(context).shadowColor.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 10, color: AppTheme.getTextColor(context).withValues(alpha: 0.5)), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildStatusFilter() {
    final filters = [
      {'label': 'All', 'value': null},
      {'label': 'Passed', 'value': 'passed'},
      {'label': 'Failed', 'value': 'failed'},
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
              label: Text(f['label'] as String),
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

  Widget _buildAttemptCard(QuizAttemptModel attempt) {
    final user = attempt.user;
    final passed = attempt.passed;
    final score = attempt.score;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Theme.of(context).shadowColor.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppTheme.getBackgroundColor(context),
              shape: BoxShape.circle,
              image: user != null && user.profilePhoto != null
                  ? DecorationImage(image: NetworkImage(user.profilePhotoUrl), fit: BoxFit.cover)
                  : null,
            ),
            child: user == null || user.profilePhoto == null
                ? Center(child: HugeIcon(icon: HugeIcons.strokeRoundedUser, color: AppTheme.getTextColor(context).withValues(alpha: 0.3), size: 20))
                : null,
          ),
          const SizedBox(width: 14),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user != null ? user.name : 'Student',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.getTextColor(context)),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: passed ? Colors.green.withValues(alpha: 0.12) : Colors.red.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        passed ? 'Passed' : 'Failed',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: passed ? Colors.green : Colors.red),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (attempt.timeTakenFormatted != null)
                      Row(
                        children: [
                           Icon(Icons.timer_outlined, size: 12, color: AppTheme.getTextColor(context).withValues(alpha: 0.4)),
                           const SizedBox(width: 3),
                           Text(attempt.timeTakenFormatted!, style: TextStyle(fontSize: 11, color: AppTheme.getTextColor(context).withValues(alpha: 0.5))),
                        ],
                      ),
                  ],
                ),
                if (attempt.completedAtFormatted != null) ...[
                  const SizedBox(height: 4),
                  Text(attempt.completedAtFormatted!, style: TextStyle(fontSize: 11, color: AppTheme.getTextColor(context).withValues(alpha: 0.5))),
                ],
              ],
            ),
          ),
          // Score
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: passed
                  ? Colors.green.withValues(alpha: 0.1)
                  : Colors.red.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${score.toStringAsFixed(0)}%',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: passed ? Colors.green : Colors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(48),
      child: Column(
        children: [
          HugeIcon(icon: HugeIcons.strokeRoundedUserMultiple, color: AppTheme.getTextColor(context).withValues(alpha: 0.3), size: 64),
          const SizedBox(height: 16),
          Text('No attempts yet', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context).withValues(alpha: 0.5))),
        ],
      ),
    );
  }
}
