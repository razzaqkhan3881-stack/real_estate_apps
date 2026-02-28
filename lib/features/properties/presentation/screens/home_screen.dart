import 'package:flutter/material.dart';
import 'package:real_estate_apps/core/widgets/buildbottomnavbar.dart';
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
  int _currentIndex = 0;

  final List<IconData> navIcons = [
    Icons.home_filled,
    Icons.favorite_border,
    Icons.notifications_outlined,
    Icons.person_outline,
  ];

  final List<String> navLabels = ["Home", "Saved", "Alerts", "Profile"];

  List<Widget> get screens => [
        BuyerHomeScreen(userId: widget.userId),
        const SavedPropertiesScreen(),
        const NotificationsScreen(),
        ProfileScreen(userId: widget.userId),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: BuildBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        icons: navIcons,
        labels: navLabels,
      ),
    );
  }
}
