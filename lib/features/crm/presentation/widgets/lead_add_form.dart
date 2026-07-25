import 'package:flutter/material.dart';

class LeadAddForm extends StatefulWidget {
  final Future<void> Function({
    required String name,
    required String phone,
    required String email,
    required String budget,
    required String status,
  }) onSave;

  const LeadAddForm({super.key, required this.onSave});

  @override
  State<LeadAddForm> createState() => _LeadAddFormState();
}

class _LeadAddFormState extends State<LeadAddForm> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController();
  String _status = 'New';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _budgetCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Add New Lead',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _field(_nameCtrl, 'Full Name *', Icons.person_outline,
              TextInputType.name),
          const SizedBox(height: 12),
          _field(_phoneCtrl, 'Phone Number', Icons.phone_outlined,
              TextInputType.phone),
          const SizedBox(height: 12),
          _field(_emailCtrl, 'Email', Icons.email_outlined,
              TextInputType.emailAddress),
          const SizedBox(height: 12),
          _field(_budgetCtrl, 'Budget (e.g. \$2,000–\$3,000)',
              Icons.attach_money, TextInputType.text),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _status,
            decoration: const InputDecoration(
              labelText: 'Status',
              border: OutlineInputBorder(),
            ),
            items: ['New', 'Hot', 'Warm', 'Cold']
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: (v) => setState(() => _status = v!),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () async {
                if (_nameCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Name is required')),
                  );
                  return;
                }
                Navigator.pop(context);
                await widget.onSave(
                  name: _nameCtrl.text.trim(),
                  phone: _phoneCtrl.text.trim(),
                  email: _emailCtrl.text.trim(),
                  budget: _budgetCtrl.text.trim(),
                  status: _status,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Save Lead',
                  style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String label, IconData icon,
      TextInputType type) {
    return TextField(
      controller: ctrl,
      keyboardType: type,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        prefixIcon: Icon(icon),
      ),
    );
  }
}
