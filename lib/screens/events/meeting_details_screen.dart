import 'package:flutter/material.dart';
import '../../models/event_model.dart';
import '../dashboard/field_tasks_screen.dart';
import 'record_attendance_screen.dart';

class MeetingDetailsScreen extends StatefulWidget {
  const MeetingDetailsScreen({required this.meeting, super.key});

  final EventModel meeting;

  @override
  State<MeetingDetailsScreen> createState() => _MeetingDetailsScreenState();
}

class _MeetingDetailsScreenState extends State<MeetingDetailsScreen> {
  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

  EventModel get _meeting => widget.meeting;

  DateTime? get _startDate => DateTime.tryParse(meeting.startDate ?? '');

  String get _status {
    final date = _startDate;
    if (date == null) return 'Scheduled';

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    return day.isBefore(today) ? 'Past' : 'Scheduled';
  }

  String get _when {
    final date = _startDate;
    final time = meeting.startTime ?? 'Time to be confirmed';
    final endTime = meeting.endTime;
    final timeRange = endTime == null || endTime.isEmpty
        ? time
        : '$time–$endTime';

    if (date == null) return timeRange;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    if (day == today) return 'Today, $timeRange';
    if (day == today.add(const Duration(days: 1))) {
      return 'Tomorrow, $timeRange';
    }
    return '${date.day} ${_monthName(date.month)}, $timeRange';
  }

  EventModel get meeting => _meeting;

  void _recordAttendance(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RecordAttendanceScreen(
          meetingId: meeting.id,
          meetingVersion: meeting.version ?? '1',
          meetingTitle: meeting.title,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final meeting = _meeting;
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
                  Container(
                    width: 30,
                    height: 30,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3E7),
                      shape: BoxShape.circle,
                      border: Border.all(color: _wine),
                    ),
                    child: const Icon(
                      Icons.shield_outlined,
                      color: _wine,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'GOEP',
                    style: TextStyle(
                      color: _wine,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Meeting details',
                style: TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                meeting.title,
                style: const TextStyle(color: _muted, fontSize: 11),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4E4D3),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _status,
                      style: const TextStyle(
                        color: _wine,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Meeting status',
                      style: TextStyle(color: _muted, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              _MeetingInfoRow(label: 'When', value: _when),
              _MeetingInfoRow(
                label: 'Where',
                value: meeting.location ?? 'Location not set',
              ),
              const _MeetingInfoRow(
                label: 'My attendance',
                value: 'Not yet recorded',
              ),
              if (meeting.description != null &&
                  meeting.description!.isNotEmpty)
                _MeetingInfoRow(
                  label: 'Details',
                  value: meeting.description!,
                ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4E4D3),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Eligibility',
                      style: TextStyle(
                        color: _wine,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Checked by Odoo when you submit.',
                      style: TextStyle(color: _muted, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              _MeetingDetailsButton(
                label: 'Record attendance',
                filled: true,
                onPressed: () => _recordAttendance(context),
              ),
              const SizedBox(height: 6),
              _MeetingDetailsButton(
                label: 'Open my tasks',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const FieldTasksScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }
}

class _MeetingInfoRow extends StatelessWidget {
  const _MeetingInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _MeetingDetailsScreenState._border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF3B211E),
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: _MeetingDetailsScreenState._muted,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MeetingDetailsButton extends StatelessWidget {
  const _MeetingDetailsButton({
    required this.label,
    required this.onPressed,
    this.filled = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: filled
          ? ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _MeetingDetailsScreenState._wine,
                foregroundColor: Colors.white,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              onPressed: onPressed,
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            )
          : OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: _MeetingDetailsScreenState._wine,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                side: const BorderSide(color: _MeetingDetailsScreenState._border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              onPressed: onPressed,
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
    );
  }
}
