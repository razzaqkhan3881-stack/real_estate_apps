import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:real_estate_apps/features/crm/presentation/widgets/leadcard.dart';
import 'package:real_estate_apps/features/crm/presentation/widgets/lead_contact_sheet.dart';
import 'package:real_estate_apps/features/crm/presentation/widgets/lead_add_form.dart';
import 'package:real_estate_apps/features/crm/presentation/widgets/lead_dialog_field.dart';

class LeadingListScreen extends StatefulWidget {
  const LeadingListScreen({super.key});

  @override
  State<LeadingListScreen> createState() => _LeadingListScreenState();
}

class _LeadingListScreenState extends State<LeadingListScreen> {
  final _supabase = Supabase.instance.client;

  int _selectedTab = 0;
  List<Map<String, dynamic>> _allLeads = [];
  List<Map<String, dynamic>> _displayLeads = [];
  bool _loading = true;
  String? _agentId;

  final List<String> _statuses = ['All', 'Hot', 'Warm', 'Cold'];

  @override
  void initState() {
    super.initState();
    _loadLeads();
  }

  Future<void> _loadLeads() async {
    if (mounted) setState(() => _loading = true);
    try {
      final uid = _supabase.auth.currentUser?.id;
      if (uid == null) {
        if (mounted) setState(() => _loading = false);
        return;
      }

      final agentRes = await _supabase
          .from('agents')
          .select('id')
          .eq('user_id', uid)
          .maybeSingle();
      if (agentRes == null) {
        if (mounted) setState(() => _loading = false);
        return;
      }

      _agentId = agentRes['id'] as String;

      final allRes = await _supabase
          .from('leads')
          .select()
          .eq('agent_id', _agentId!)
          .order('created_at', ascending: false);

      final allLeads = (allRes as List?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [];

      final selectedStatus = _statuses[_selectedTab];
      final filtered = selectedStatus == 'All'
          ? allLeads
          : allLeads.where((l) => l['status'] == selectedStatus).toList();

      if (mounted) {
        setState(() {
          _allLeads = allLeads;
          _displayLeads = filtered;
          _loading = false;
        });
      }
    } catch (e, stack) {
      debugPrint('Lead fetch error: $e\n$stack');
      if (mounted) setState(() => _loading = false);
    }
  }

  void _applyFilter() {
    final selectedStatus = _statuses[_selectedTab];
    setState(() {
      _displayLeads = selectedStatus == 'All'
          ? _allLeads
          : _allLeads.where((l) => l['status'] == selectedStatus).toList();
    });
  }

  Future<void> _saveLead({
    required String name,
    required String phone,
    required String email,
    required String budget,
    required String status,
  }) async {
    try {
      final uid = _supabase.auth.currentUser?.id;
      if (uid == null) return;

      String agentId = _agentId ?? '';
      if (agentId.isEmpty) {
        final agentRes = await _supabase
            .from('agents')
            .select('id')
            .eq('user_id', uid)
            .maybeSingle();
        if (agentRes == null) return;
        agentId = agentRes['id'] as String;
        _agentId = agentId;
      }

      await _supabase.from('leads').insert({
        'agent_id': agentId,
        'name': name,
        'phone': phone,
        'email': email,
        'budget': budget,
        'status': status,
        'last_contact': DateTime.now().toIso8601String(),
      });

      await _loadLeads();
    } catch (e) {
      debugPrint('Save lead error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _updateLastContact(String leadId) async {
    try {
      await _supabase.from('leads').update(
          {'last_contact': DateTime.now().toIso8601String()}).eq('id', leadId);
      await _loadLeads();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Last contact updated'),
              backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      debugPrint('Update last contact error: $e');
    }
  }

  int _countForStatus(String status) {
    if (status == 'All') return _allLeads.length;
    return _allLeads.where((l) => l['status'] == status).length;
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'hot':
        return Colors.red;
      case 'warm':
        return Colors.orange;
      case 'cold':
        return Colors.blue;
      case 'new':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(children: [
            Icon(Icons.check_circle, color: Colors.white, size: 16),
            SizedBox(width: 8),
            Text('Copied to clipboard'),
          ]),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _showError(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  // ── CALL ──────────────────────────────────────────────────────────
  // Always tries real dialer first on ALL platforms.
  // Falls back to dialog only if device truly can't handle tel: URI.
  Future<void> _callLead(String phone) async {
    if (phone.trim().isEmpty) {
      _showError('No phone number available');
      return;
    }

    final uri = Uri(scheme: 'tel', path: phone.trim());
    final launched = await launchUrl(uri);

    if (!launched && mounted) {
      // Fallback dialog — only shown if launchUrl failed
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(children: [
            Icon(Icons.phone_rounded, color: Colors.green),
            SizedBox(width: 8),
            Text('Call Lead'),
          ]),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Your device cannot make calls directly.\nDial this number manually:',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(phone,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2)),
                    ),
                    IconButton(
                      onPressed: () => _copyToClipboard(phone),
                      icon: const Icon(Icons.copy, size: 18),
                      tooltip: 'Copy number',
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close')),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () {
                _copyToClipboard(phone);
                Navigator.pop(ctx);
              },
              icon: const Icon(Icons.copy, color: Colors.white, size: 16),
              label: const Text('Copy Number',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }
  }

  // ── SMS ───────────────────────────────────────────────────────────
  Future<void> _smsLead(String phone, String name) async {
    if (phone.trim().isEmpty) {
      _showError('No phone number available');
      return;
    }

    final message =
        'Hi $name, I wanted to follow up on your property interest.';

    final uri = Uri(
      scheme: 'sms',
      path: phone.trim(),
      queryParameters: {'body': message},
    );
    final launched = await launchUrl(uri);

    if (!launched && mounted) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(children: [
            Icon(Icons.sms_rounded, color: Colors.blue),
            SizedBox(width: 8),
            Text('Send SMS'),
          ]),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your device cannot send SMS directly.\nCopy the message below:',
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 12),
              LeadDialogField(label: 'To', value: phone),
              const SizedBox(height: 12),
              const Text('Message',
                  style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(message, style: const TextStyle(fontSize: 13)),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close')),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              onPressed: () {
                _copyToClipboard('To: $phone\n\n$message');
                Navigator.pop(ctx);
              },
              icon: const Icon(Icons.copy, color: Colors.white, size: 16),
              label: const Text('Copy', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }
  }

  // ── EMAIL ─────────────────────────────────────────────────────────
  Future<void> _emailLead(String email, String name) async {
    if (email.trim().isEmpty) {
      _showError('No email address available');
      return;
    }

    const subject = 'Following up on your property interest';
    final body =
        'Hi $name,\n\nI wanted to follow up regarding your property inquiry.\n\nBest regards';

    final uri = Uri(
      scheme: 'mailto',
      path: email.trim(),
      queryParameters: {'subject': subject, 'body': body},
    );
    final launched = await launchUrl(uri);

    if (!launched && mounted) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(children: [
            Icon(Icons.email_outlined, color: Colors.orange),
            SizedBox(width: 8),
            Text('Send Email'),
          ]),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'No email app found. Copy the details below:',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const SizedBox(height: 12),
                LeadDialogField(label: 'To', value: email),
                const SizedBox(height: 8),
                const LeadDialogField(label: 'Subject', value: subject),
                const SizedBox(height: 12),
                const Text('Body',
                    style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(body, style: const TextStyle(fontSize: 13)),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close')),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              onPressed: () {
                _copyToClipboard('To: $email\nSubject: $subject\n\n$body');
                Navigator.pop(ctx);
              },
              icon: const Icon(Icons.copy, color: Colors.white, size: 16),
              label:
                  const Text('Copy All', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }
  }

  void _showContactOptions(Map<String, dynamic> lead) {
    final phone = lead['phone'] ?? '';
    final email = lead['email'] ?? '';
    final name = lead['name'] ?? '';

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => LeadContactSheet(
        lead: lead,
        statusColor: _statusColor(lead['status'] ?? 'New'),
        onCall: () {
          Navigator.pop(ctx);
          _callLead(phone);
        },
        onSms: () {
          Navigator.pop(ctx);
          _smsLead(phone, name);
        },
        onEmail: () {
          Navigator.pop(ctx);
          _emailLead(email, name);
        },
        onMarkContacted: () async {
          Navigator.pop(ctx);
          await _updateLastContact(lead['id'] as String);
        },
      ),
    );
  }

  void _addLead() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: LeadAddForm(onSave: _saveLead),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Lead Management',
                      style:
                          TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  Container(
                    decoration: BoxDecoration(
                        color: Colors.blue,
                        borderRadius: BorderRadius.circular(12)),
                    child: IconButton(
                      icon: const Icon(Icons.add, color: Colors.white),
                      onPressed: _addLead,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${_allLeads.length} total lead${_allLeads.length == 1 ? '' : 's'}',
                style: TextStyle(color: Colors.grey[500], fontSize: 13),
              ),
              const SizedBox(height: 16),
              Container(
                height: 45,
                decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(30)),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _statuses.length,
                  itemBuilder: (context, index) {
                    final isSelected = _selectedTab == index;
                    final count = _countForStatus(_statuses[index]);
                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedTab = index);
                        _applyFilter();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.blue : Colors.transparent,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          '${_statuses[index]} ($count)',
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black54,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _displayLeads.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.people_outline,
                                    size: 60, color: Colors.grey[400]),
                                const SizedBox(height: 12),
                                Text(
                                  'No ${_statuses[_selectedTab]} leads yet',
                                  style: TextStyle(color: Colors.grey[500]),
                                ),
                                const SizedBox(height: 8),
                                TextButton.icon(
                                  onPressed: _addLead,
                                  icon: const Icon(Icons.add),
                                  label: const Text('Add a lead'),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadLeads,
                            child: ListView.builder(
                              itemCount: _displayLeads.length,
                              itemBuilder: (context, index) {
                                final lead = _displayLeads[index];
                                final status = lead['status'] ?? 'New';
                                return GestureDetector(
                                  onTap: () => _showContactOptions(lead),
                                  child: LeadCard(
                                    name: lead['name'] ?? '',
                                    email: lead['email'] ?? '',
                                    phone: lead['phone'] ?? '',
                                    interest: lead['budget'] ?? '—',
                                    lastContact:
                                        _formatTime(lead['last_contact']),
                                    budget: lead['budget'] ?? '—',
                                    status: status,
                                    statusColor: _statusColor(status),
                                    onCall: () =>
                                        _callLead(lead['phone'] ?? ''),
                                    onEmail: () => _emailLead(
                                        lead['email'] ?? '',
                                        lead['name'] ?? ''),
                                    onSms: () => _smsLead(lead['phone'] ?? '',
                                        lead['name'] ?? ''),
                                  ),
                                );
                              },
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(dynamic raw) {
    if (raw == null) return 'Unknown';
    try {
      final dt = DateTime.parse(raw.toString()).toLocal();
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      return '${diff.inDays}d ago';
    } catch (_) {
      return '—';
    }
  }
}
