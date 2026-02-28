import 'package:flutter/material.dart';
import 'package:real_estate_apps/core/widgets/card_container.dart';

class LogoutTile extends StatelessWidget {
  final VoidCallback onTap;

  const LogoutTile({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) => CardContainer(
        child: ListTile(
          onTap: onTap,
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text(
            'Sign Out',
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
          ),
        ),
      );
}
