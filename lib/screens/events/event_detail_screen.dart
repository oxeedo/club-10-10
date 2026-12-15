import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../providers/event_provider.dart';
import '../../theme/app_theme.dart';


import '../../models/event_model.dart';

class EventDetailScreen extends StatefulWidget {
  final int eventId;
  const EventDetailScreen({super.key, required this.eventId});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatusFilter = 'all';
  final List<String> _statusOptions = ['all', 'pending', 'confirmed', 'cancelled'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    context.read<EventProvider>().fetchEventDetails(
      widget.eventId,
      status: _selectedStatusFilter,
      search: _searchController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EventProvider>();
    final event = provider.currentEvent;

    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardColor,
        elevation: 0,
        title: Text(
          event?.title ?? 'Event Bookings',
          style: TextStyle(color: AppTheme.getTextColor(context), fontWeight: FontWeight.bold, fontSize: 16),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: AppTheme.getTextColor(context), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const HugeIcon(icon: HugeIcons.strokeRoundedRefresh, color: AppTheme.primary, size: 20),
            onPressed: _loadData,
          ),
        ],
      ),
      body: provider.isLoadingDetail
          ? const Center(child: CircularProgressIndicator())
          : event == null
              ? Center(child: Text(provider.error ?? 'Event not found'))
              : Column(
                  children: [
                    _buildStatsRow(event),
                    _buildFilterSection(),
                    Expanded(
                      child: _buildBookingsList(event.bookings),
                    ),
                  ],
                ),
      floatingActionButton: _buildFab(),
    );
  }

  Widget _buildStatsRow(EventModel event) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Theme.of(context).cardColor,
      child: Row(
        children: [
          _statItem('Seats', '${event.totalSeats}', AppTheme.primary),
          _statItem('Confirmed', '${event.confirmedBookings}', Colors.green),
          _statItem('Pending', '${event.pendingBookings}', Colors.orange),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: TextStyle(fontSize: 10, color: AppTheme.getTextColor(context).withValues(alpha: 0.5))),
        ],
      ),
    );
  }

  Widget _buildFilterSection() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      color: Theme.of(context).cardColor,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                flex: 2,
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.getBackgroundColor(context),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedStatusFilter,
                      isExpanded: true,
                      style: TextStyle(fontSize: 13, color: AppTheme.getTextColor(context)),
                      items: _statusOptions.map((s) => DropdownMenuItem(
                        value: s,
                        child: Text(s.toUpperCase()),
                      )).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedStatusFilter = val);
                          _loadData();
                        }
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 3,
                child: Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.getBackgroundColor(context),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search attendee...',
                      hintStyle: TextStyle(fontSize: 13, color: AppTheme.getTextColor(context).withValues(alpha: 0.5)),
                      prefixIcon: Icon(Icons.search, size: 18, color: AppTheme.getTextColor(context).withValues(alpha: 0.5)),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    onSubmitted: (_) => _loadData(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _actionButton(
                  'Export CSV',
                  HugeIcons.strokeRoundedFileDownload,
                  Colors.blue,
                  _handleExport,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _actionButton(
                  'Send Email',
                  HugeIcons.strokeRoundedMail01,
                  Colors.teal,
                  _showSendEmailDialog,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionButton(String label, dynamic icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: color.withValues(alpha: 0.3)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            HugeIcon(icon: icon, color: color, size: 16),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingsList(List<EventBookingModel> bookings) {
    if (bookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            HugeIcon(icon: HugeIcons.strokeRoundedUserGroup, color: AppTheme.getTextColor(context).withValues(alpha: 0.2), size: 64),
            const SizedBox(height: 16),
            Text('No bookings found matching criteria', style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.5))),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final booking = bookings[index];
        return _buildBookingCard(booking);
      },
    );
  }

  Widget _buildBookingCard(EventBookingModel booking) {
    final status = booking.status;
    final statusColor = status == 'confirmed' ? Colors.green : (status == 'cancelled' ? Colors.red : Colors.orange);
    final bookedAt = booking.createdAt != null 
        ? DateFormat('MMM dd, yyyy HH:mm').format(DateTime.parse(booking.createdAt!))
        : 'Unknown';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Theme.of(context).shadowColor.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppTheme.primary.withValues(alpha: 0.05),
                child: Text(booking.attendee?[0] ?? 'A', style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.attendee ?? 'N/A',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.getTextColor(context)),
                    ),
                    Text(
                      booking.attendeeEmail ?? '',
                       style: TextStyle(fontSize: 12, color: AppTheme.getTextColor(context).withValues(alpha: 0.5)),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                   Text('Ref: ${booking.reference ?? '--'}', style: TextStyle(fontSize: 10, color: AppTheme.getTextColor(context).withValues(alpha: 0.5), fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status.toUpperCase(),
                      style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _infoBit(HugeIcons.strokeRoundedTicket01, 'Seats: ${booking.seats}'),
                  const SizedBox(height: 4),
                  _infoBit(HugeIcons.strokeRoundedClock01, 'Booked: $bookedAt'),
                ],
              ),
              _buildStatusPicker(booking),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoBit(dynamic icon, String text) {
    return Row(
      children: [
        HugeIcon(icon: icon, color: AppTheme.getTextColor(context).withValues(alpha: 0.5), size: 14),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(fontSize: 11, color: AppTheme.getTextColor(context).withValues(alpha: 0.8))),
      ],
    );
  }

  Widget _buildStatusPicker(EventBookingModel booking) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppTheme.getBackgroundColor(context),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.getTextColor(context).withValues(alpha: 0.1)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: booking.status,
          style: TextStyle(fontSize: 11, color: AppTheme.getTextColor(context), fontWeight: FontWeight.bold),
          items: ['pending', 'confirmed', 'cancelled'].map((s) => DropdownMenuItem(
            value: s,
            child: Text(s.toUpperCase()),
          )).toList(),
          onChanged: (val) {
            if (val != null && val != booking.status) {
              _updateBookingStatus(booking.id, val);
            }
          },
        ),
      ),
    );
  }

  Future<void> _updateBookingStatus(int id, String status) async {
    final success = await context.read<EventProvider>().updateBookingStatus(id, status);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Status updated successfully'), backgroundColor: Colors.green),
      );
    }
  }

  void _handleExport() async {
    final provider = context.read<EventProvider>();
    final csvData = await provider.exportBookings(widget.eventId);
    
    if (csvData != null) {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/bookings_event_${widget.eventId}.csv');
      await file.writeAsString(csvData);
      
      if (!mounted) return;
      final box = context.findRenderObject() as RenderBox?;
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'Event Bookings Export',
          sharePositionOrigin: box != null ? box.localToGlobal(Offset.zero) & box.size : null,
        ),
      );
    }
  }

  void _showSendEmailDialog() {
    final subjectController = TextEditingController();
    final messageController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Send Email to Attendees', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: subjectController,
              decoration: const InputDecoration(labelText: 'Subject', hintText: 'Enter subject'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: messageController,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Message', hintText: 'Enter your message'),
            ),
            const SizedBox(height: 12),
            Text(
              'Sending to attendees with current filter: ${_selectedStatusFilter.toUpperCase()}',
              style: TextStyle(fontSize: 10, color: AppTheme.getTextColor(context).withValues(alpha: 0.4)),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (subjectController.text.isEmpty || messageController.text.isEmpty) return;
              
              final provider = context.read<EventProvider>();
              Navigator.pop(dialogContext);
              final success = await provider.sendEmail(
                eventId: widget.eventId,
                subject: subjectController.text,
                message: messageController.text,
                status: _selectedStatusFilter,
              );
              
              if (!mounted) return;
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Email sent successfully'), backgroundColor: Colors.green),
                );
              } else {
                 ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(provider.error ?? 'Failed to send email'), backgroundColor: Colors.red),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
            child: const Text('Send Email', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget? _buildFab() {
    return null; // or add a floating action button if needed
  }
}
