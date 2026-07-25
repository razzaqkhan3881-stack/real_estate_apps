class AppNotification {
  final String id;
  final String title;
  final String message;
  final String time;
  final int type;
  final bool isRead;

  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.type,
    this.isRead = false,
  });

  factory AppNotification.fromMap(Map<String, dynamic> map) {
    return AppNotification(
      id: map['id']?.toString() ?? '',
      title: map['title'] as String? ?? '',
      message: map['message'] as String? ?? '',
      time: map['created_at'] != null
          ? _formatTime(map['created_at'].toString())
          : 'Just now',
      type: int.tryParse(map['type'].toString()) ?? 0,
      isRead: map['is_read'] as bool? ?? false,
    );
  }

  AppNotification copyWith({
    String? id,
    String? title,
    String? message,
    String? time,
    int? type,
    bool? isRead,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      time: time ?? this.time,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
    );
  }

  static String _formatTime(String isoDate) {
    try {
      final dt = DateTime.parse(isoDate).toLocal();
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      return '${diff.inDays}d ago';
    } catch (_) {
      return 'Recently';
    }
  }
}
