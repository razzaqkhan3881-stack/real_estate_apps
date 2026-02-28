import 'package:flutter/material.dart';
import 'package:real_estate_apps/features/crm/presentation/screens/addlist_screen.dart';
import 'package:real_estate_apps/features/profile/data/models/notification_model.dart';
import 'package:real_estate_apps/features/profile/presentation/widgets/notificationcard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _supabase = Supabase.instance.client;
  int selectedTab = 0;
  bool isLoading = true;
  List<AppNotification> notifications = [];

  final List<String> tabs = ["All", "Unread", "Tours", "Messages"];

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
    _subscribeToNotifications();
  }

  Future<void> markNotificationRead(String notificationId) async {
    await supabase
        .from('notifications')
        .update({'is_read': true}).eq('id', notificationId);
  }

  Future<List<Map<String, dynamic>>> getUserNotifications(String userId) async {
    final res = await supabase
        .from('notifications')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return res;
  }

  Future<void> _fetchNotifications() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) {
      setState(() => isLoading = false);
      return;
    }

    try {
      final res = await _supabase
          .from('notifications')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      setState(() {
        notifications = (res as List)
            .map((n) => AppNotification.fromMap(Map<String, dynamic>.from(n)))
            .toList();
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Notification fetch error: $e');
      setState(() => isLoading = false);
    }
  }

  void _subscribeToNotifications() {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    _supabase
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at')
        .listen((data) {
          if (mounted) {
            setState(() {
              notifications = data
                  .map((n) =>
                      AppNotification.fromMap(Map<String, dynamic>.from(n)))
                  .toList();
            });
          }
        });
  }

  Future<void> _markRead(String id) async {
    await _supabase
        .from('notifications')
        .update({'is_read': true}).eq('id', id);
    setState(() {
      final n = notifications.firstWhere((n) => n.id == id);
      n.isRead = true;
    });
  }

  Future<void> _markAllRead() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;
    await _supabase
        .from('notifications')
        .update({'is_read': true}).eq('user_id', userId);
    setState(() {
      for (var n in notifications) {
        n.isRead = true;
      }
    });
  }

  Future<void> _deleteNotification(String id) async {
    await _supabase.from('notifications').delete().eq('id', id);
    setState(() => notifications.removeWhere((n) => n.id == id));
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
        title: Text("Notifications ($unreadCount)",
            style: const TextStyle(color: Colors.black)),
        actions: [
          TextButton(
              onPressed: _markAllRead, child: const Text("Mark All Read")),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildTabs(),
                Expanded(
                  child: filtered.isEmpty
                      ? const Center(child: Text("No notifications"))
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
        itemBuilder: (context, index) {
          final selected = selectedTab == index;
          return GestureDetector(
            onTap: () => setState(() => selectedTab = index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: selected ? const Color(0xff2D68FF) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xffE5E7EB)),
              ),
              alignment: Alignment.center,
              child: Text(tabs[index],
                  style: TextStyle(
                    color: selected ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w600,
                  )),
            ),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemCount: tabs.length,
      ),
    );
  }
}
