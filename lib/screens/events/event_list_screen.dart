import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/event_provider.dart';
import '../../theme/app_theme.dart';
import '../../models/event_model.dart';
import 'event_detail_screen.dart';
import 'ticket_scanner_screen.dart';

class EventListScreen extends StatefulWidget {
  const EventListScreen({super.key});

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EventProvider>().fetchEvents(refresh: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EventProvider>();

    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardColor,
        elevation: 0,
        title: Text('My Events', style: TextStyle(color: AppTheme.getTextColor(context), fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: AppTheme.getTextColor(context), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: HugeIcon(icon: HugeIcons.strokeRoundedQrCode01, color: AppTheme.getTextColor(context), size: 24),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const TicketScannerScreen()),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: provider.isLoading && provider.events.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => provider.fetchEvents(refresh: true),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildSummarySection(provider.events),
                  const SizedBox(height: 20),
                  if (provider.events.isEmpty)
                    _buildEmptyState()
                  else
                    ...provider.events.map((e) => _buildEventCard(e)),
                ],
              ),
            ),
    );
  }

  Widget _buildSummarySection(List<EventModel> events) {
    final upcoming = events.where((e) {
      final startDate = DateTime.tryParse(e.startDate ?? '');
      return startDate != null && startDate.isAfter(DateTime.now());
    }).length;

    return Row(
      children: [
        Expanded(
          child: _summaryCard(
            icon: HugeIcons.strokeRoundedCalendar01,
            label: 'Total Events',
            value: '${events.length}',
            color: AppTheme.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _summaryCard(
            icon: HugeIcons.strokeRoundedClock01,
            label: 'Upcoming',
            value: '$upcoming',
            color: AppTheme.softOrange800,
          ),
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
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: HugeIcon(icon: icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: TextStyle(fontSize: 11, color: AppTheme.getTextColor(context).withValues(alpha: 0.5))),
        ],
      ),
    );
  }

  Widget _buildEventCard(EventModel event) {
    final startDateStr = event.startDate ?? '';
    final startDate = DateTime.tryParse(startDateStr);
    final formattedTime = event.startTime ?? 'TBA';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Theme.of(context).shadowColor.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        startDate != null ? DateFormat('dd').format(startDate) : '--',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.primary),
                      ),
                      Text(
                        startDate != null ? DateFormat('MMM').format(startDate).toUpperCase() : 'TBA',
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.primary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.getTextColor(context)),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          HugeIcon(icon: HugeIcons.strokeRoundedClock01, color: AppTheme.getTextColor(context).withValues(alpha: 0.3), size: 14),
                          const SizedBox(width: 4),
                          Text(formattedTime, style: TextStyle(fontSize: 12, color: AppTheme.getTextColor(context).withValues(alpha: 0.5))),
                          const SizedBox(width: 12),
                          HugeIcon(icon: HugeIcons.strokeRoundedLocation01, color: AppTheme.getTextColor(context).withValues(alpha: 0.3), size: 14),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              event.location ?? 'Online',
                              style: TextStyle(fontSize: 12, color: AppTheme.getTextColor(context).withValues(alpha: 0.5)),
                              maxLines: 1,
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppTheme.getBackgroundColor(context).withValues(alpha: 0.5),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const HugeIcon(icon: HugeIcons.strokeRoundedUserGroup, color: AppTheme.primary, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      '${event.bookingsCount} Bookings',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.primary),
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => EventDetailScreen(eventId: event.id)),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('View Details', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ],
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
          HugeIcon(icon: HugeIcons.strokeRoundedCalendar01, color: AppTheme.getTextColor(context).withValues(alpha: 0.2), size: 64),
          const SizedBox(height: 16),
          Text('No events found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context).withValues(alpha: 0.5))),
          const SizedBox(height: 8),
          Text('You haven\'t been assigned to any events yet.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.4))),
        ],
      ),
    );
  }
}
