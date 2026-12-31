import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'meeting_report_screen.dart';

class RecordAttendanceScreen extends StatefulWidget {
  const RecordAttendanceScreen({
    required this.meetingId,
    required this.meetingVersion,
    required this.meetingTitle,
    super.key,
  });

  final int meetingId;
  final String meetingVersion;
  final String meetingTitle;

  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

  @override
  State<RecordAttendanceScreen> createState() => _RecordAttendanceScreenState();
}

class _RecordAttendanceScreenState extends State<RecordAttendanceScreen> {
  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);
  bool _submitted = false;
  String? _receiptReference;
  String? _submitError;

  Future<void> _submitAttendance() async {
    setState(() {
      _submitted = true;
      _receiptReference = 'DEMO-A001';
    });
  }

  void _openMeetingReport() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MeetingReportScreen(
          meetingId: widget.meetingId,
          meetingVersion: widget.meetingVersion,
          meetingTitle: widget.meetingTitle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const person = 'Club 10:10 User · from signed-in account';
    final now = DateTime.now();
    final recordedAt =
        '${now.day} ${_monthName(now.month)}, ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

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
                'Record attendance',
                style: TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Check your details before submitting.',
                style: TextStyle(color: _muted, fontSize: 11),
              ),
              const SizedBox(height: 8),
              _AttendanceInfoRow(label: 'Meeting', value: widget.meetingTitle),
              _AttendanceInfoRow(label: 'Person', value: person),
              _AttendanceInfoRow(label: 'Recorded on device', value: recordedAt),
              if (_submitted)
                _AttendanceInfoRow(
                  label: 'Server receipt',
                  value: _receiptReference ?? 'Stored',
                ),
              if (_submitError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    _submitError!,
                    style: const TextStyle(color: Colors.red, fontSize: 11),
                  ),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your check-in',
                      style: TextStyle(
                        color: _wine,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      _submitted
                          ? 'The server stored a receipt. Attendance verification is handled by Odoo.'
                          : 'The server records this check-in. Attendance verification is handled by Odoo.',
                      style: const TextStyle(color: _muted, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              _AttendanceButton(
                label: 'Review submission',
                filled: true,
                onPressed: () async {
                  await _submitAttendance();
                  if (!context.mounted) return;
                  _openMeetingReport();
                },
              ),
              const SizedBox(height: 6),
              _AttendanceButton(
                label: 'Back to meeting',
                onPressed: () => Navigator.pop(context),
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

class _AttendanceInfoRow extends StatelessWidget {
  const _AttendanceInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: _RecordAttendanceScreenState._border),
        ),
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
                color: _RecordAttendanceScreenState._muted,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceButton extends StatelessWidget {
  const _AttendanceButton({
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
                backgroundColor: RecordAttendanceScreen._wine,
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
                foregroundColor: RecordAttendanceScreen._wine,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                side: const BorderSide(color: RecordAttendanceScreen._border),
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
