import 'package:flutter/material.dart';
import 'package:real_estate_apps/core/widgets/card_container.dart';

class InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onEdit;

  const InfoTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) => CardContainer(
        child: ListTile(
          leading: Icon(icon, color: const Color(0xFF2D68FF)),
          title: Text(title,
              style: const TextStyle(fontSize: 13, color: Colors.grey)),
          subtitle: Text(
            subtitle.isEmpty ? '—' : subtitle,
            style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.black87),
          ),
          trailing: TextButton(
            onPressed: onEdit,
            child:
                const Text('Edit', style: TextStyle(color: Color(0xFF2D68FF))),
          ),
        ),
      );
}
