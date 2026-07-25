import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:real_estate_apps/features/profile/data/models/notification_model.dart';
import 'package:real_estate_apps/features/profile/presentation/widgets/notificationcard.dart';

class NotificationsScreen extends StatefulWidget {
  final VoidCallback? onRead;

  const NotificationsScreen({super.key, this.onRead});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _supabase = Supabase.instance.client;
  int selectedTab = 0;
  bool isLoading = true;
  List<AppNotification> notifications = [];
  RealtimeChannel? _channel;

  final List<String> tabs = ['All', 'Unread', 'Tours', 'Messages'];

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
    _subscribeToNotifications();
  }

  @override
  void dispose() {
    _channel?.unsubscribe();
    super.dispose();
  }

  Future<void> _fetchNotifications() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) {
      if (mounted) setState(() => isLoading = false);
      return;
    }

    try {
      final res = await _supabase
          .from('notifications')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      if (mounted) {
        setState(() {
          notifications = (res as List)
              .map((n) =>
                  AppNotification.fromMap(Map<String, dynamic>.from(n as Map)))
              .toList();
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Notification fetch error: $e');
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _subscribeToNotifications() {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    _channel = _supabase
        .channel('notifications_screen_$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: (_) => _fetchNotifications(),
        )
        .subscribe();
  }

  Future<void> _markRead(String id) async {
    try {
      await _supabase
          .from('notifications')
          .update({'is_read': true}).eq('id', id);
      if (mounted) {
        setState(() {
          final index = notifications.indexWhere((n) => n.id == id);
          if (index != -1) {
            notifications[index] = notifications[index].copyWith(isRead: true);
          }
        });
        widget.onRead?.call();
      }
    } catch (e) {
      debugPrint('Mark read error: $e');
    }
  }

  Future<void> _markAllRead() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;
    try {
      await _supabase
          .from('notifications')
          .update({'is_read': true}).eq('user_id', userId);
      if (mounted) {
        setState(() {
          notifications =
              notifications.map((n) => n.copyWith(isRead: true)).toList();
        });
        widget.onRead?.call();
      }
    } catch (e) {
      debugPrint('Mark all read error: $e');
    }
  }

  Future<void> _deleteNotification(String id) async {
    try {
      await _supabase.from('notifications').delete().eq('id', id);
      if (mounted) {
        setState(() => notifications.removeWhere((n) => n.id == id));
        widget.onRead?.call();
      }
    } catch (e) {
      debugPrint('Delete notification error: $e');
    }
  }

  List<AppNotification> get filtered {
    switch (selectedTab) {
      case 1:
        return notifications.where((n) => !n.isRead).toList();
      case 2:
        return notifications.where((n) => n.type == 0).toList();
      case 3:
        return notifications.where((n) => n.type == 2).toList();
      default:
        return notifications;
    }
  }

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F6FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Notifications${unreadCount > 0 ? ' ($unreadCount)' : ''}',
          style:
              const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: _markAllRead,
              child: const Text(
                'Mark All Read',
                style: TextStyle(color: Color(0xFF2D68FF)),
              ),
            ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                const SizedBox(height: 8),
                _buildTabs(),
                const SizedBox(height: 8),
                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.notifications_off_outlined,
                                  size: 60, color: Colors.grey[300]),
                              const SizedBox(height: 12),
                              Text(
                                selectedTab == 1
                                    ? 'No unread notifications'
                                    : 'No notifications yet',
                                style: TextStyle(color: Colors.grey[400]),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchNotifications,
                          child: ListView.builder(
                            padding: const EdgeInsets.only(bottom: 20),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final n = filtered[index];
                              return Dismissible(
                                key: ValueKey(n.id),
                                direction: DismissDirection.endToStart,
                                onDismissed: (_) => _deleteNotification(n.id),
                                background: Container(
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 6),
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Icon(Icons.delete,
                                      color: Colors.white),
                                ),
                                child: NotificationCard(
                                  notification: n,
                                  onTap: () => _markRead(n.id),
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildTabs() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: tabs.length,
        itemBuilder: (context, index) {
          final selected = selectedTab == index;
          final label = index == 1 && unreadCount > 0
              ? 'Unread ($unreadCount)'
              : tabs[index];
          return GestureDetector(
            onTap: () => setState(() => selectedTab = index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: selected ? const Color(0xFF2D68FF) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xffE5E7EB)),
              ),
              alignment: Alignment.center,
              child: Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(width: 8),
      ),
    );
  }
}
