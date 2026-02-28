import 'package:flutter/material.dart';
import 'package:real_estate_apps/core/widgets/card_container.dart';

class ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? color;
  final Widget? trailing;

  const ActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.color,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) => CardContainer(
        child: ListTile(
          onTap: onTap,
          leading: Icon(icon, color: color ?? Colors.grey),
          title: Text(title, style: TextStyle(color: color ?? Colors.black87)),
          trailing: trailing ??
              Icon(Icons.chevron_right, color: color ?? Colors.grey),
        ),
      );
}
