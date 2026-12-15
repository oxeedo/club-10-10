import 'package:flutter/material.dart';
import '../../models/notification_model.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../providers/notification_provider.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().fetchNotifications(refresh: true);
    });
    _scroll.addListener(() {
      final p = context.read<NotificationProvider>();
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200 &&
          p.hasMore && !p.isLoadingMore) {
        p.fetchNotifications();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: AppBar(
        title: Text('Notifications', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context))),
        backgroundColor: Theme.of(context).cardColor,
        iconTheme: IconThemeData(color: AppTheme.getTextColor(context)),
        elevation: 0,
        actions: [
          Consumer<NotificationProvider>(
            builder: (context, provider, child) {
              if (provider.notifications.isEmpty) return const SizedBox.shrink();
              return TextButton(
                onPressed: () async {
                  await provider.markAllRead();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('All notifications marked as read')),
                    );
                  }
                },
                child: Text('Mark all read',
                    style: TextStyle(color: AppTheme.primary, fontSize: 12)),
              );
            },
          ),
        ],
      ),
      body: Consumer<NotificationProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null && provider.notifications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const HugeIcon(
                      icon: HugeIcons.strokeRoundedAlertCircle,
                      color: Colors.red,
                      size: 48),
                  const SizedBox(height: 12),
                  Text(provider.error ?? 'Error'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.fetchNotifications(refresh: true),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (provider.notifications.isEmpty) {
            return _buildEmpty();
          }

          return RefreshIndicator(
            onRefresh: () => provider.fetchNotifications(refresh: true),
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: provider.notifications.length + (provider.isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == provider.notifications.length) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                return _buildNotificationTile(context, provider, provider.notifications[index]);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildNotificationTile(
      BuildContext context, NotificationProvider provider, NotificationModel n) {
    final isRead = n.isRead;
    final id = n.id;
    final title = n.title;
    final body = n.message;
    final type = n.type.split('\\').last;
    final createdAt = _formatDate(n.createdAt);

    return Dismissible(
      key: Key(id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red,
        child: const HugeIcon(
            icon: HugeIcons.strokeRoundedDelete01, color: Colors.white, size: 22),
      ),
      onDismissed: (_) => provider.deleteNotification(id),
      child: GestureDetector(
        onTap: () {
          if (!isRead) provider.markAsRead(id);
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: isRead ? Theme.of(context).cardColor : AppTheme.primary.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(14),
            border: isRead
                ? null
                : Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).shadowColor.withValues(alpha: 0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _iconColor(type).withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: HugeIcon(
                    icon: _iconForType(type),
                    color: _iconColor(type),
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: TextStyle(
                                fontWeight: isRead ? FontWeight.w500 : FontWeight.bold,
                                fontSize: 13,
                                color: AppTheme.getTextColor(context),
                              ),
                            ),
                          ),
                          if (!isRead)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: AppTheme.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      if (body.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          body,
                          style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.6), fontSize: 12),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 6),
                      Text(
                        createdAt,
                        style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.4), fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          HugeIcon(
              icon: HugeIcons.strokeRoundedNotification03,
              color: AppTheme.getTextColor(context).withValues(alpha: 0.2),
              size: 64),
          const SizedBox(height: 16),
          Text(
            'No notifications yet',
            style: TextStyle(
                color: AppTheme.getTextColor(context).withValues(alpha: 0.5), fontSize: 16, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            'You\'re all caught up!',
            style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.4), fontSize: 13),
          ),
        ],
      ),
    );
  }

  List<List<dynamic>> _iconForType(String type) {
    if (type.toLowerCase().contains('enrollment')) {
      return HugeIcons.strokeRoundedUserGroup;
    } else if (type.toLowerCase().contains('review')) {
      return HugeIcons.strokeRoundedStar;
    } else if (type.toLowerCase().contains('payment') ||
        type.toLowerCase().contains('earning') ||
        type.toLowerCase().contains('withdrawal')) {
      return HugeIcons.strokeRoundedCoins01;
    } else if (type.toLowerCase().contains('course')) {
      return HugeIcons.strokeRoundedBook01;
    } else if (type.toLowerCase().contains('event')) {
      return HugeIcons.strokeRoundedCalendar01;
    }
    return HugeIcons.strokeRoundedNotification03;
  }

  Color _iconColor(String type) {
    if (type.toLowerCase().contains('enrollment')) {
      return Colors.blue;
    }
    if (type.toLowerCase().contains('review')) {
      return Colors.orange;
    }
    if (type.toLowerCase().contains('payment') ||
        type.toLowerCase().contains('earning') ||
        type.toLowerCase().contains('withdrawal')) {
      return Colors.green;
    }
    if (type.toLowerCase().contains('course')) {
      return Colors.purple;
    }
    if (type.toLowerCase().contains('event')) {
      return Colors.teal;
    }
    return AppTheme.primary;
  }

  String _formatDate(dynamic dateStr) {
    if (dateStr == null) return '';
    try {
      final d = DateTime.parse(dateStr.toString()).toLocal();
      final now = DateTime.now();
      final diff = now.difference(d);
      if (diff.inMinutes < 1) return 'Just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      if (diff.inDays < 7) return '${diff.inDays}d ago';
      return '${d.day}/${d.month}/${d.year}';
    } catch (_) {
      return dateStr.toString();
    }
  }
}
