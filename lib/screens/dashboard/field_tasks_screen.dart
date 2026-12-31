import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'task_detail_screen.dart';

enum _TaskFilter { open, dueSoon, done }

class FieldTasksScreen extends StatefulWidget {
  const FieldTasksScreen({super.key});

  @override
  State<FieldTasksScreen> createState() => _FieldTasksScreenState();
}

class _FieldTasksScreenState extends State<FieldTasksScreen> {
  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

  static const _tasks = [
    _TaskItem(
      title: 'Confirm venue',
      detail: 'Due today · Open',
      filter: _TaskFilter.open,
    ),
    _TaskItem(
      title: 'Update briefing notes',
      detail: 'Due tomorrow · In progress',
      filter: _TaskFilter.dueSoon,
    ),
    _TaskItem(
      title: 'Send meeting summary',
      detail: 'Completed · 10 December',
      filter: _TaskFilter.done,
    ),
  ];

  _TaskFilter _filter = _TaskFilter.open;
  int _selectedIndex = 0;

  List<_TaskItem> get _visibleTasks =>
      _tasks.where((task) => task.filter == _filter).toList();

  void _openSelectedTask() {
    final tasks = _visibleTasks;
    if (tasks.isEmpty) return;
    final task = tasks[_selectedIndex.clamp(0, tasks.length - 1)];
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            TaskDetailScreen(title: task.title, detail: task.detail),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tasks = _visibleTasks;

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      'assets/img/logo-icon.png',
                      width: 30,
                      height: 30,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'GOEP',
                    style: TextStyle(
                      color: AppTheme.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'My tasks',
                style: TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Follow up on work assigned to you.',
                style: TextStyle(color: _muted, fontSize: 11),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 5,
                children: [
                  _TaskFilterChip(
                    label: 'Open',
                    selected: _filter == _TaskFilter.open,
                    onTap: () => _selectFilter(_TaskFilter.open),
                  ),
                  _TaskFilterChip(
                    label: 'Due soon',
                    selected: _filter == _TaskFilter.dueSoon,
                    onTap: () => _selectFilter(_TaskFilter.dueSoon),
                  ),
                  _TaskFilterChip(
                    label: 'Done',
                    selected: _filter == _TaskFilter.done,
                    onTap: () => _selectFilter(_TaskFilter.done),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...tasks.asMap().entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: _TaskCard(
                    task: entry.value,
                    selected: entry.key == _selectedIndex,
                    onTap: () => setState(() => _selectedIndex = entry.key),
                  ),
                ),
              ),
              const Spacer(),
              SizedBox(
                height: 34,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _wine,
                    foregroundColor: Colors.white,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  onPressed: tasks.isEmpty ? null : _openSelectedTask,
                  child: const Text(
                    'Open task',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _selectFilter(_TaskFilter filter) {
    setState(() {
      _filter = filter;
      _selectedIndex = 0;
    });
  }
}

class _TaskItem {
  const _TaskItem({
    required this.title,
    required this.detail,
    required this.filter,
  });

  final String title;
  final String detail;
  final _TaskFilter filter;
}

class _TaskFilterChip extends StatelessWidget {
  const _TaskFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF4E4D3),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? const Color(0xFF8F292C)
                  : const Color(0xFF76594D),
              fontSize: 9,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.selected,
    required this.onTap,
  });

  final _TaskItem task;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected
                  ? const Color(0xFF8F292C)
                  : const Color(0xFFE7CDB8),
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.centerLeft,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                task.title,
                style: const TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                task.detail,
                style: const TextStyle(
                  color: Color(0xFF76594D),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
