import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:real_estate_apps/features/crm/presentation/widgets/leadcard.dart';

class LeadingListScreen extends StatefulWidget {
  const LeadingListScreen({super.key});

  @override
  State<LeadingListScreen> createState() => _LeadingListScreenState();
}

class _LeadingListScreenState extends State<LeadingListScreen> {
  final _supabase = Supabase.instance.client;

  int _selectedTab = 0;
  List<Map<String, dynamic>> _allLeads = [];
  bool _loading = true;

  final List<String> _statuses = ['All', 'Hot', 'Warm', 'Cold'];

  @override
  void initState() {
    super.initState();
    _loadLeads();
  }

  Future<void> _loadLeads() async {
    setState(() => _loading = true);
    try {
      final uid = _supabase.auth.currentUser?.id;
      if (uid == null) return;

      final agentRes = await _supabase
          .from('agents')
          .select('id')
          .eq('user_id', uid)
          .single();
      final agentId = agentRes['id'];

      var query = _supabase
          .from('leads')
          .select('*, properties(title)')
          .eq('agent_id', agentId);

      final selectedStatus = _statuses[_selectedTab];
      if (selectedStatus != 'All') {
        query = query.eq('status', selectedStatus);
      }

      final res = await query.order('created_at', ascending: false);

      if (mounted) {
        setState(() {
          _allLeads = List<Map<String, dynamic>>.from(res);
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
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

  Future<void> _addLead() async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final budgetCtrl = TextEditingController();
    String selectedStatus = 'New';

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: StatefulBuilder(
          builder: (ctx, setModalState) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Add New Lead',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: budgetCtrl,
                decoration: const InputDecoration(
                  labelText: 'Budget (e.g. \$2,000–\$3,000)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: ['New', 'Hot', 'Warm', 'Cold']
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => setModalState(() => selectedStatus = v!),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    if (nameCtrl.text.isEmpty) return;
                    Navigator.pop(ctx);
                    await _saveLead(
                      name: nameCtrl.text.trim(),
                      email: emailCtrl.text.trim(),
                      budget: budgetCtrl.text.trim(),
                      status: selectedStatus,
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
        ),
      ),
    );
  }

  Future<void> _saveLead({
    required String name,
    required String email,
    required String budget,
    required String status,
  }) async {
    try {
      final uid = _supabase.auth.currentUser?.id;
      if (uid == null) return;

      final agentRes = await _supabase
          .from('agents')
          .select('id')
          .eq('user_id', uid)
          .single();

      await _supabase.from('leads').insert({
        'agent_id': agentRes['id'],
        'name': name,
        'email': email,
        'budget': budget,
        'status': status,
        'last_contact': DateTime.now().toIso8601String(),
      });

      _loadLeads();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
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
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.add, color: Colors.white),
                      onPressed: _addLead,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              Container(
                height: 45,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(30),
                ),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _statuses.length,
                  itemBuilder: (context, index) {
                    final isSelected = _selectedTab == index;
                    final count = _countForStatus(_statuses[index]);
                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedTab = index);
                        _loadLeads();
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
                    : _allLeads.isEmpty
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
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadLeads,
                            child: ListView.builder(
                              itemCount: _allLeads.length,
                              itemBuilder: (context, index) {
                                final lead = _allLeads[index];
                                final status = lead['status'] ?? 'New';
                                final propertyTitle = lead['properties']
                                        ?['title'] ??
                                    'No property';
                                final lastContact =
                                    _formatTime(lead['last_contact']);

                                return LeadCard(
                                  name: lead['name'] ?? '',
                                  email: lead['email'] ?? '',
                                  interest: propertyTitle,
                                  lastContact: lastContact,
                                  budget: lead['budget'] ?? '—',
                                  status: status,
                                  statusColor: _statusColor(status),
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
