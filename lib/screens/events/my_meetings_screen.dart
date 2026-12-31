import 'package:flutter/material.dart';
import '../../models/event_model.dart';
import '../../theme/app_theme.dart';
import 'meeting_details_screen.dart';

enum _MeetingFilter { upcoming, today, past }

class MyMeetingsScreen extends StatefulWidget {
  const MyMeetingsScreen({super.key});

  @override
  State<MyMeetingsScreen> createState() => _MyMeetingsScreenState();
}

class _MyMeetingsScreenState extends State<MyMeetingsScreen> {
  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

  _MeetingFilter _filter = _MeetingFilter.upcoming;
  int? _selectedEventId;
  final List<EventModel> _meetings = [
    EventModel(
      id: 1,
      title: 'Field briefing',
      startDate: DateTime.now().toIso8601String(),
      startTime: '11:00',
      endTime: '12:00',
      location: 'Community hall · Demo ward A',
    ),
    EventModel(
      id: 2,
      title: 'Unit review',
      startDate: DateTime.now().add(const Duration(days: 1)).toIso8601String(),
      startTime: '09:30',
      location: 'Demo ward A',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _selectedEventId = null;
  }

  DateTime? _eventDate(EventModel event) {
    final date = DateTime.tryParse(event.startDate ?? '')?.toLocal();
    if (date == null) return null;

    final timeParts = (event.startTime ?? '').split(':');
    final hour = timeParts.isNotEmpty ? int.tryParse(timeParts[0]) ?? 0 : 0;
    final minute = timeParts.length > 1
        ? int.tryParse(timeParts[1].split(' ').first) ?? 0
        : 0;
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  List<EventModel> _filteredEvents(List<EventModel> events) {
    final now = DateTime.now();
    return events.where((event) {
      final date = _eventDate(event);
      if (date == null) return false;
      final day = DateTime(date.year, date.month, date.day);
      final today = DateTime(now.year, now.month, now.day);
      switch (_filter) {
        case _MeetingFilter.upcoming:
          return !day.isBefore(today);
        case _MeetingFilter.today:
          return day == today;
        case _MeetingFilter.past:
          return day.isBefore(today);
      }
    }).toList()..sort((a, b) => _eventDate(a)!.compareTo(_eventDate(b)!));
  }

  void _openMeeting(EventModel event) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MeetingDetailsScreen(meeting: event)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final meetings = _filteredEvents(_meetings);
    final selectedMeeting = meetings.where((e) => e.id == _selectedEventId);
    final eventToOpen = selectedMeeting.isNotEmpty
        ? selectedMeeting.first
        : meetings.isNotEmpty
        ? meetings.first
        : null;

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
                    'Club 10:10',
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
                'My meetings',
                style: TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Meetings within your approved scope.',
                style: TextStyle(color: _muted, fontSize: 11),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 5,
                children: [
                  _FilterChip(
                    label: 'Upcoming',
                    selected: _filter == _MeetingFilter.upcoming,
                    onTap: () => setState(() {
                      _filter = _MeetingFilter.upcoming;
                      _selectedEventId = null;
                    }),
                  ),
                  _FilterChip(
                    label: 'Today',
                    selected: _filter == _MeetingFilter.today,
                    onTap: () => setState(() {
                      _filter = _MeetingFilter.today;
                      _selectedEventId = null;
                    }),
                  ),
                  _FilterChip(
                    label: 'Past',
                    selected: _filter == _MeetingFilter.past,
                    onTap: () => setState(() {
                      _filter = _MeetingFilter.past;
                      _selectedEventId = null;
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    if (meetings.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: _border),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'No ${_filter.name} meetings.',
                          style: const TextStyle(color: _muted, fontSize: 10),
                        ),
                      )
                    else
                      ...meetings.map((event) {
                        final isSelected = event.id == (eventToOpen?.id);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: _MeetingCard(
                            title: event.title,
                            subtitle:
                                '${_meetingDateLabel(event)} · ${event.location ?? 'Location not set'}',
                            selected: isSelected,
                            onTap: () =>
                                setState(() => _selectedEventId = event.id),
                          ),
                        );
                      }),
                    const SizedBox(height: 2),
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
                            'Cached on this device',
                            style: TextStyle(
                              color: _wine,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Data shown as of 09:42 when offline.',
                            style: TextStyle(color: _muted, fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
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
                  onPressed: eventToOpen == null
                      ? null
                      : () => _openMeeting(eventToOpen),
                  child: const Text(
                    'Open meeting',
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

  String _meetingDateLabel(EventModel event) {
    final date = _eventDate(event);
    if (date == null) return 'Date to be confirmed';

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final eventDay = DateTime(date.year, date.month, date.day);
    final time = event.startTime ?? 'Time to be confirmed';

    if (eventDay == today) return 'Today, $time';
    if (eventDay == today.add(const Duration(days: 1))) {
      return 'Tomorrow, $time';
    }
    if (eventDay.isBefore(today)) return '${_formatDate(date)}, $time';
    return '${_formatDate(date)}, $time';
  }

  String _formatDate(DateTime date) {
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
    return '${date.day} ${months[date.month - 1]}';
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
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

class _MeetingCard extends StatelessWidget {
  const _MeetingCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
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
                title,
                style: const TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(color: Color(0xFF76594D), fontSize: 10),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
