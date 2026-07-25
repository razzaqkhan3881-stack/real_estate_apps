import 'package:flutter/material.dart';

class LeadCard extends StatelessWidget {
  final String name;
  final String email;
  final String phone;
  final String interest;
  final String lastContact;
  final String budget;
  final String status;
  final Color statusColor;
  final VoidCallback? onCall;
  final VoidCallback? onEmail;
  final VoidCallback? onSms;

  const LeadCard({
    super.key,
    required this.name,
    required this.email,
    this.phone = '',
    required this.interest,
    required this.lastContact,
    required this.budget,
    required this.status,
    required this.statusColor,
    this.onCall,
    this.onEmail,
    this.onSms,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: statusColor.withOpacity(0.15),
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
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
                            fontWeight: FontWeight.bold, fontSize: 15)),
                    if (email.isNotEmpty)
                      Text(email,
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 12)),
                    if (phone.isNotEmpty)
                      Text(phone,
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.attach_money, size: 14, color: Colors.grey[500]),
              Text(budget,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              const SizedBox(width: 16),
              Icon(Icons.access_time, size: 14, color: Colors.grey[500]),
              const SizedBox(width: 4),
              Text(lastContact,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _actionBtn(
                icon: Icons.phone_rounded,
                label: 'Call',
                color: Colors.green,
                onTap: onCall,
              ),
              const SizedBox(width: 8),
              _actionBtn(
                icon: Icons.sms_rounded,
                label: 'SMS',
                color: Colors.blue,
                onTap: onSms,
              ),
              const SizedBox(width: 8),
              _actionBtn(
                icon: Icons.email_rounded,
                label: 'Email',
                color: Colors.orange,
                onTap: onEmail,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionBtn({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback? onTap,
  }) {
    final disabled = onTap == null;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: disabled ? Colors.grey.shade100 : color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: disabled ? Colors.grey.shade200 : color.withOpacity(0.3),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: disabled ? Colors.grey : color),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  color: disabled ? Colors.grey : color,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
