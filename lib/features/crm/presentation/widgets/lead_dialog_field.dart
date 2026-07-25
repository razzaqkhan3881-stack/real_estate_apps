import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LeadDialogField extends StatelessWidget {
  final String label;
  final String value;

  const LeadDialogField({
    super.key,
    required this.label,
    required this.value,
  });

  void _copy(BuildContext context) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white, size: 16),
            SizedBox(width: 8),
            Text('Copied to clipboard'),
          ],
        ),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(value, style: const TextStyle(fontSize: 13)),
              ),
            ),
            IconButton(
              onPressed: () => _copy(context),
              icon: const Icon(Icons.copy, size: 16),
              tooltip: 'Copy',
            ),
          ],
        ),
      ],
    );
  }
}
