import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../../providers/chat_provider.dart';
import '../../theme/app_theme.dart';
import '../../config/config.dart';
import '../courses/course_detail_screen.dart';

class ChatDetailScreen extends StatefulWidget {
  final dynamic conversation;
  const ChatDetailScreen({super.key, required this.conversation});

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _pollingTimer;
  final List<String> _selectedFiles = [];
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatProvider>().fetchMessages(widget.conversation['id']).then((_) {
        _scrollToBottom(animated: false);
      });
      _startPolling();
    });
  }

  void _startPolling() {
    _pollingTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        context.read<ChatProvider>().pollNewMessages(widget.conversation['id']);
      }
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom({bool animated = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        if (animated) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        } else {
          _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
        }
      }
    });
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedFiles.add(image.path);
      });
    }
  }

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedFiles.add(result.files.single.path!);
      });
    }
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isNotEmpty || _selectedFiles.isNotEmpty) {
      context.read<ChatProvider>().sendMessage(
            widget.conversation['id'],
            text,
            filePaths: _selectedFiles.isEmpty ? null : List.from(_selectedFiles),
          );
      _messageController.clear();
      setState(() {
        _selectedFiles.clear();
      });
      _scrollToBottom();
    }
  }

  void _showEnrolledCoursesSheet(dynamic student) {
    final enrollments = student != null ? student['enrollments'] ?? [] : [];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                   color: AppTheme.getTextColor(context).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Enrolled Courses',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context)),
            ),
            const SizedBox(height: 16),
            if (enrollments.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                   child: Text('No courses enrolled yet.', style: TextStyle(color: AppTheme.getTextColor(context))),
                ),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: enrollments.length,
                  itemBuilder: (context, index) {
                    final enrollment = enrollments[index];
                    final course = enrollment['course'];
                    if (course == null) return const SizedBox.shrink();

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: AppTheme.getBackgroundColor(context),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ListTile(
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CourseDetailScreen(courseId: course['id']),
                            ),
                          );
                        },
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: course['featured_image'] != null
                              ? Image.network(
                                  AppConfig.getImageUrl(course['featured_image']),
                                  width: 45,
                                  height: 45,
                                  fit: BoxFit.cover,
                                )
                               : Container(width: 45, height: 45, color: AppTheme.getTextColor(context).withValues(alpha: 0.1)),
                        ),
                        title: Text(
                          course['title'] ?? 'Course',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.getTextColor(context)),
                        ),
                        subtitle: Text(
                          'Status: ${enrollment['status']}',
                           style: TextStyle(fontSize: 12, color: AppTheme.getTextColor(context).withValues(alpha: 0.5)),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 12),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChatProvider>();
    final conversation = provider.activeConversation ?? widget.conversation;
    final student = conversation['student_info'] ?? conversation['student'];

    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardColor,
        elevation: 1,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: AppTheme.getTextColor(context), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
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
                   ? Center(child: HugeIcon(icon: HugeIcons.strokeRoundedUser, color: AppTheme.getTextColor(context).withValues(alpha: 0.3), size: 18))
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student != null ? student['name'] : 'Student',
                    style: TextStyle(color: AppTheme.getTextColor(context), fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    'Online',
                    style: TextStyle(color: Colors.green, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: HugeIcon(icon: HugeIcons.strokeRoundedInformationCircle, color: AppTheme.getTextColor(context), size: 24),
            onPressed: () => _showEnrolledCoursesSheet(student),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: provider.isLoadingMessages
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.messages.length,
                    itemBuilder: (context, index) {
                      final msg = provider.messages[index];
                      final isMe = msg['sender_id'] != widget.conversation['student_id'];
                      return _buildMessageBubble(msg, isMe);
                    },
                  ),
          ),
          if (_selectedFiles.isNotEmpty) _buildAttachmentPreview(),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildAttachmentPreview() {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      color: Theme.of(context).cardColor,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _selectedFiles.length,
        itemBuilder: (context, index) {
          final path = _selectedFiles[index];
          return Stack(
            children: [
              Container(
                margin: const EdgeInsets.only(right: 8, top: 8),
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                   color: AppTheme.getTextColor(context).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: path.toLowerCase().endsWith('.jpg') || path.toLowerCase().endsWith('.png') || path.toLowerCase().endsWith('.jpeg')
                    ? ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.file(File(path), fit: BoxFit.cover))
                    : const Center(child: Icon(Icons.insert_drive_file)),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: GestureDetector(
                  onTap: () => setState(() => _selectedFiles.removeAt(index)),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                    child: const Icon(Icons.close, color: Colors.white, size: 14),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMessageBubble(dynamic msg, bool isMe) {
    final time = DateTime.parse(msg['created_at']);
    final attachments = msg['attachments'] ?? [];

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isMe ? AppTheme.primary : Theme.of(context).cardColor,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(20),
                topRight: const Radius.circular(20),
                bottomLeft: Radius.circular(isMe ? 20 : 0),
                bottomRight: Radius.circular(isMe ? 0 : 20),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (msg['body'] != null && msg['body'].isNotEmpty)
                  Text(
                    msg['body'],
                    style: TextStyle(
                      color: isMe ? Colors.white : AppTheme.getTextColor(context),
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                if (attachments.isNotEmpty) ...[
                  if (msg['body'] != null && msg['body'].isNotEmpty) const SizedBox(height: 8),
                  ...attachments.map<Widget>((at) {
                    if (at['is_image'] == true) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(AppConfig.getImageUrl(at['url']), fit: BoxFit.cover),
                        ),
                      );
                    } else {
                      return Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isMe ? Colors.white24 : AppTheme.getBackgroundColor(context),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                             Icon(Icons.insert_drive_file, size: 16, color: isMe ? Colors.white : AppTheme.getTextColor(context).withValues(alpha: 0.5)),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                at['file_name'] ?? 'File',
                                style: TextStyle(fontSize: 12, color: isMe ? Colors.white : AppTheme.getTextColor(context).withValues(alpha: 0.7)),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                  }).toList(),
                ],
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            DateFormat('hh:mm a').format(time.toLocal()),
             style: TextStyle(fontSize: 10, color: AppTheme.getTextColor(context).withValues(alpha: 0.5)),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
             icon: HugeIcon(icon: HugeIcons.strokeRoundedAttachment01, color: AppTheme.getTextColor(context).withValues(alpha: 0.5), size: 24),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (context) => SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.image),
                        title: const Text('Send Image'),
                        onTap: () {
                          Navigator.pop(context);
                          _pickImage();
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.insert_drive_file),
                        title: const Text('Send File'),
                        onTap: () {
                          Navigator.pop(context);
                          _pickFile();
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppTheme.getBackgroundColor(context),
                borderRadius: BorderRadius.circular(30),
              ),
              child: TextField(
                controller: _messageController,
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.5), fontSize: 14),
                ),
                maxLines: null,
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _sendMessage,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: AppTheme.primary,
                shape: BoxShape.circle,
              ),
              child: const HugeIcon(
                icon: HugeIcons.strokeRoundedSent,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
