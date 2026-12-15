import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import '../../providers/chat_provider.dart';
import '../../theme/app_theme.dart';
import '../../config/config.dart';
import 'chat_detail_screen.dart';

class MessageListScreen extends StatefulWidget {
  const MessageListScreen({super.key});

  @override
  State<MessageListScreen> createState() => _MessageListScreenState();
}

class _MessageListScreenState extends State<MessageListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatProvider>().fetchConversations(refresh: true);
      context.read<ChatProvider>().fetchRequests();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppTheme.getBackgroundColor(context),
        appBar: AppBar(
          backgroundColor: Theme.of(context).cardColor,
          elevation: 0,
          title: Text(
            'Messages',
            style: TextStyle(color: AppTheme.getTextColor(context), fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          bottom: TabBar(
            labelColor: AppTheme.primary,
            unselectedLabelColor: AppTheme.getTextColor(context).withValues(alpha: 0.5),
            indicatorColor: AppTheme.primary,
            indicatorWeight: 3,
            tabs: [
              const Tab(text: 'Inbox'),
              Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Requests'),
                    Consumer<ChatProvider>(
                      builder: (context, provider, _) => provider.requestCount > 0
                          ? Container(
                              margin: const EdgeInsets.only(left: 6),
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                              child: Text(
                                '${provider.requestCount}',
                                style: const TextStyle(color: Colors.white, fontSize: 10),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _InboxTab(),
            _RequestsTab(),
          ],
        ),
      ),
    );
  }
}

class _InboxTab extends StatelessWidget {
  const _InboxTab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChatProvider>();

    if (provider.isLoading && provider.conversations.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.conversations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            HugeIcon(icon: HugeIcons.strokeRoundedChat01, color: AppTheme.getTextColor(context).withValues(alpha: 0.3), size: 64),
            const SizedBox(height: 16),
            Text('No conversations yet', style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.5))),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.fetchConversations(refresh: true),
      child: ListView.builder(
        itemCount: provider.conversations.length,
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          final conv = provider.conversations[index];
          final student = conv['student_info'];
          final lastMsg = conv['latest_message'];

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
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
            child: ListTile(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ChatDetailScreen(conversation: conv),
                  ),
                );
              },
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppTheme.getBackgroundColor(context),
                  shape: BoxShape.circle,
                  image: student != null && student['profile_photo'] != null
                      ? DecorationImage(
                          image: NetworkImage(AppConfig.getImageUrl(student['profile_photo'])),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: student == null || student['profile_photo'] == null
                    ? Center(child: HugeIcon(icon: HugeIcons.strokeRoundedUser, color: AppTheme.getTextColor(context).withValues(alpha: 0.3), size: 24))
                    : null,
              ),
              title: Text(
                student != null ? (student['name'] ?? 'Student') : 'Student',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.getTextColor(context)),
              ),
              subtitle: Text(
                lastMsg != null ? (lastMsg['body'] ?? 'Media message') : 'No messages yet',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: (conv['unread_count'] ?? 0) > 0 ? AppTheme.getTextColor(context) : AppTheme.getTextColor(context).withValues(alpha: 0.5),
                  fontWeight: (conv['unread_count'] ?? 0) > 0 ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if ((conv['unread_count'] ?? 0) > 0)
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle),
                      child: Text(
                        '${conv['unread_count']}',
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RequestsTab extends StatelessWidget {
  const _RequestsTab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChatProvider>();

    if (provider.requests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            HugeIcon(icon: HugeIcons.strokeRoundedUserGroup, color: AppTheme.getTextColor(context).withValues(alpha: 0.3), size: 64),
            const SizedBox(height: 16),
            Text('No pending requests', style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.5))),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.fetchRequests(),
      child: ListView.builder(
        itemCount: provider.requests.length,
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          final conv = provider.requests[index];
          final student = conv['student'];

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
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
            child: Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundImage: student != null && student['profile_photo'] != null
                      ? NetworkImage(AppConfig.getImageUrl(student['profile_photo']))
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        student != null ? (student['name'] ?? 'Student') : 'Student',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.getTextColor(context)),
                      ),
                      Text(
                        'wants to start a conversation',
                        style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.5), fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.check_circle, color: Colors.green),
                      onPressed: () => provider.acceptRequest(conv['id']),
                    ),
                    IconButton(
                      icon: const Icon(Icons.cancel, color: Colors.red),
                      onPressed: () => provider.declineRequest(conv['id']),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
