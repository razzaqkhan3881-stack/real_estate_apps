class AppNotification {
  final String id;
  final String title;
  final String message;
  final String time;
  final int type;
  bool isRead;

  AppNotification({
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
          ? _formatTime(map['created_at'] as String)
          : 'Just now',
      type: map['type'] as int? ?? 0,
      isRead: map['is_read'] as bool? ?? false,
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
