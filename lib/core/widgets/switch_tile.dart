import 'package:flutter/material.dart';
import 'package:real_estate_apps/core/widgets/card_container.dart';

class SwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const SwitchTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => CardContainer(
        child: ListTile(
          leading: Icon(icon, color: Colors.grey),
          title: Text(title),
          trailing: Switch(
            value: value,
            activeThumbColor: const Color(0xFF2D68FF),
            onChanged: onChanged,
          ),
        ),
      );
}
