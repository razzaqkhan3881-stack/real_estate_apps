import 'package:flutter/material.dart';
import 'package:real_estate_apps/features/crm/presentation/screens/agent_dashboard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:real_estate_apps/features/profile/presentation/screens/notification_screen.dart';
import 'package:real_estate_apps/features/profile/presentation/screens/profile_screen.dart';
import 'package:real_estate_apps/features/profile/presentation/screens/saveproperties.dart';
import 'package:real_estate_apps/features/properties/presentation/screens/buyerscreen.dart';

class UserDashBoardScreen extends StatefulWidget {
  final String userId;
  const UserDashBoardScreen({super.key, required this.userId});

  @override
  State<UserDashBoardScreen> createState() => _UserDashBoardScreenState();
}

class _UserDashBoardScreenState extends State<UserDashBoardScreen> {
  final _supabase = Supabase.instance.client;

  int _currentIndex = 0;
  int _unreadCount = 0;
  RealtimeChannel? _channel;

  String? _role;

  @override
  void initState() {
    super.initState();
    _fetchRole();
    _loadUnreadCount();
    _subscribeToNotifications();
  }

  @override
  void dispose() {
    _channel?.unsubscribe();
    super.dispose();
  }

  Future<void> _fetchRole() async {
    try {
      final res = await _supabase
          .from('users')
          .select('role')
          .eq('id', widget.userId)
          .maybeSingle();

      if (mounted) {
        final role = res?['role']?.toString().toLowerCase() ?? 'buyer';
        setState(() => _role = role);
      }
    } catch (e) {
      debugPrint('Role fetch error: $e');
      if (mounted) setState(() => _role = 'buyer');
    }
  }

  Future<void> _loadUnreadCount() async {
    try {
      final res = await _supabase
          .from('notifications')
          .select()
          .eq('user_id', widget.userId)
          .eq('is_read', false);
      if (mounted) {
        setState(() => _unreadCount = (res as List).length);
      }
    } catch (_) {}
  }

  void _subscribeToNotifications() {
    _channel = _supabase
        .channel('badge_${widget.userId}')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: widget.userId,
          ),
          callback: (_) => _loadUnreadCount(),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: widget.userId,
          ),
          callback: (_) => _loadUnreadCount(),
        )
        .subscribe();
  }

  List<Widget> get _buyerScreens => [
        BuyerHomeScreen(userId: widget.userId),
        const SavedPropertiesScreen(),
        NotificationsScreen(onRead: _loadUnreadCount),
        ProfileScreen(userId: widget.userId),
      ];

  @override
  Widget build(BuildContext context) {
    if (_role == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_role == 'agent') {
      return AgentDashboardScreen(userId: widget.userId);
    }

    return Scaffold(
      body: _buyerScreens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          if (index != 2) _loadUnreadCount();
        },
        selectedItemColor: const Color(0xFF2D68FF),
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_filled),
            label: 'Home',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            label: 'Saved',
          ),
          BottomNavigationBarItem(
            label: 'Alerts',
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_outlined),
                if (_unreadCount > 0)
                  Positioned(
                    top: -4,
                    right: -6,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        _unreadCount > 99 ? '99+' : '$_unreadCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
