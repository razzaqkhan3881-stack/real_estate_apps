import 'package:flutter/material.dart';
import 'lead_contact_button.dart';

class LeadContactSheet extends StatelessWidget {
  final Map<String, dynamic> lead;
  final Color statusColor;
  final VoidCallback onCall;
  final VoidCallback onSms;
  final VoidCallback onEmail;
  final VoidCallback onMarkContacted;

  const LeadContactSheet({
    super.key,
    required this.lead,
    required this.statusColor,
    required this.onCall,
    required this.onSms,
    required this.onEmail,
    required this.onMarkContacted,
  });

  @override
  Widget build(BuildContext context) {
    final name = lead['name'] ?? 'Lead';
    final phone = lead['phone'] ?? '';
    final email = lead['email'] ?? '';

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: statusColor.withOpacity(0.15),
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: statusColor,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    if (phone.isNotEmpty)
                      Text(phone,
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 13)),
                    if (email.isNotEmpty)
                      Text(email,
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: LeadContactButton(
                  icon: Icons.phone_rounded,
                  label: 'Call',
                  color: Colors.green,
                  onTap: phone.isNotEmpty ? onCall : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: LeadContactButton(
                  icon: Icons.sms_rounded,
                  label: 'SMS',
                  color: Colors.blue,
                  onTap: phone.isNotEmpty ? onSms : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: LeadContactButton(
                  icon: Icons.email_rounded,
                  label: 'Email',
                  color: Colors.orange,
                  onTap: email.isNotEmpty ? onEmail : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onMarkContacted,
              icon: const Icon(Icons.update),
              label: const Text('Mark as Contacted'),
            ),
          ),
        ],
      ),
    );
  }
}
