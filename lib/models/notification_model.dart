class NotificationModel {
  final String id;
  final String type;
  final String? readAt;
  final String createdAt;
  final String title;
  final String message;
  final Map<String, dynamic> data;

  bool get isRead => readAt != null;

  NotificationModel({
    required this.id,
    required this.type,
    this.readAt,
    required this.createdAt,
    required this.title,
    required this.message,
    required this.data,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> dataMap = json['data'] as Map<String, dynamic>? ?? {};
    
    // Extract title from data map
    final String title = dataMap['title'] as String? ?? 
                         dataMap['subject'] as String? ?? 
                         'Notification';
                         
    // Extract message/body from data map
    final String message = dataMap['message'] as String? ??
                           dataMap['body'] as String? ??
                           dataMap['description'] as String? ??
                           '';

    return NotificationModel(
      id: json['id']?.toString() ?? '',
      type: (json['type']?.toString() ?? '').split('\\').last,
      readAt: json['read_at']?.toString(),
      createdAt: json['created_at']?.toString() ?? '',
      title: title,
      message: message,
      data: dataMap,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'read_at': readAt,
      'created_at': createdAt,
      'data': data,
    };
  }
}
