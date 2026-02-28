import 'package:flutter/material.dart';

class BuildSectionHeader extends StatelessWidget {
  final String title;
  final String action;
  final VoidCallback? nav;

  const BuildSectionHeader({
    super.key,
    required this.title,
    required this.action,
    this.nav,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        TextButton(
          onPressed: nav,
          child: Text(
            action,
            style: const TextStyle(color: Color(0xFF2563EB)),
          ),
        ),
      ],
    );
  }
}
