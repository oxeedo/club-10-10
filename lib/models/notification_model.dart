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
    final rawData = json['data'];
    final dataMap = rawData is Map<String, dynamic>
        ? rawData
        : <String, dynamic>{};
    final title =
        json['title']?.toString() ??
        dataMap['title']?.toString() ??
        dataMap['subject']?.toString() ??
        'Notification';
    final message =
        json['body']?.toString() ??
        json['message']?.toString() ??
        dataMap['message']?.toString() ??
        dataMap['body']?.toString() ??
        dataMap['description']?.toString() ??
        '';

    return NotificationModel(
      id: json['id']?.toString() ?? '',
      type: (json['type']?.toString() ?? 'message').split('\\').last,
      readAt: (json['read_at'] ?? json['readAt'])?.toString(),
      createdAt: (json['created_at'] ?? json['createdAt'])?.toString() ?? '',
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
      'title': title,
      'message': message,
      'data': data,
    };
  }
}
