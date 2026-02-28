import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:real_estate_apps/core/widgets/my_elevatedbutton.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  final _supabase = Supabase.instance.client;

  String _selectedFilter = 'All';
  List<Map<String, dynamic>> _documents = [];
  List<Map<String, dynamic>> _filtered = [];
  bool _loading = true;

  final List<String> _filters = ['All', 'Contracts', 'Leases', 'Signed'];

  @override
  void initState() {
    super.initState();
    _loadDocuments();
  }

  Future<void> _loadDocuments() async {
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

      final res = await _supabase
          .from('documents')
          .select('*, leads(name), properties(title)')
          .eq('agent_id', agentId)
          .order('created_at', ascending: false);

      if (mounted) {
        setState(() {
          _documents = List<Map<String, dynamic>>.from(res);
          _applyFilter();
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _applyFilter() {
    if (_selectedFilter == 'All') {
      _filtered = List.from(_documents);
      return;
    }
    if (_selectedFilter == 'Signed') {
      _filtered = _documents
          .where((d) =>
              (d['status'] as String?)?.toLowerCase() == 'signed & verified')
          .toList();
      return;
    }
    _filtered = _documents
        .where((d) =>
            (d['doc_type'] as String?)?.toLowerCase() ==
            _selectedFilter
                .toLowerCase()
                .replaceAll('s', '')) 
        .toList();
  }

  Color _statusColor(String? status) {
    switch ((status ?? '').toLowerCase()) {
      case 'signed & verified':
        return Colors.teal;
      case 'pending signature':
        return Colors.blue;
      case 'draft':
        return Colors.grey;
      case 'completed':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _statusIcon(String? status) {
    switch ((status ?? '').toLowerCase()) {
      case 'signed & verified':
        return Icons.verified;
      case 'pending signature':
        return Icons.pending;
      case 'completed':
        return Icons.check_circle;
      default:
        return Icons.description;
    }
  }

  String _actionLabel(String? status) {
    switch ((status ?? '').toLowerCase()) {
      case 'signed & verified':
        return 'View Contract';
      case 'pending signature':
        return 'Send for Signature';
      case 'draft':
        return 'Edit Draft';
      case 'completed':
        return 'View Report';
      default:
        return 'View';
    }
  }

  String _formatDate(dynamic raw) {
    if (raw == null) return '—';
    try {
      final dt = DateTime.parse(raw.toString()).toLocal();
      const months = [
        '',
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December'
      ];
      return '${months[dt.month]} ${dt.day}, ${dt.year}';
    } catch (_) {
      return '—';
    }
  }

  Future<void> _addDocument() async {
    final titleCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    String selectedStatus = 'Draft';
    String selectedType = 'Contract';
    String? selectedLeadId;
    String? selectedPropertyId;

    List<Map<String, dynamic>> leads = [];
    List<Map<String, dynamic>> properties = [];

    try {
      final uid = _supabase.auth.currentUser?.id;
      if (uid == null) return;

      final agentRes = await _supabase
          .from('agents')
          .select('id')
          .eq('user_id', uid)
          .single();
      final agentId = agentRes['id'];

      leads = List<Map<String, dynamic>>.from(
        await _supabase
            .from('leads')
            .select('id, name')
            .eq('agent_id', agentId),
      );
      properties = List<Map<String, dynamic>>.from(
        await _supabase
            .from('properties')
            .select('id, title')
            .eq('agent_id', agentId),
      );
    } catch (_) {}

    if (!mounted) return;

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
          builder: (ctx, setModal) => SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('New Document',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Document Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedType,
                  decoration: const InputDecoration(
                    labelText: 'Document Type',
                    border: OutlineInputBorder(),
                  ),
                  items: ['Contract', 'Lease', 'Application', 'Report', 'Other']
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setModal(() => selectedType = v!),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedStatus,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    'Draft',
                    'Pending Signature',
                    'Signed & Verified',
                    'Completed'
                  ]
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) => setModal(() => selectedStatus = v!),
                ),
                if (leads.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedLeadId,
                    decoration: const InputDecoration(
                      labelText: 'Related Lead (optional)',
                      border: OutlineInputBorder(),
                    ),
                    items: leads
                        .map((l) => DropdownMenuItem(
                              value: l['id'] as String,
                              child: Text(l['name'] ?? ''),
                            ))
                        .toList(),
                    onChanged: (v) => setModal(() => selectedLeadId = v),
                  ),
                ],
                if (properties.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedPropertyId,
                    decoration: const InputDecoration(
                      labelText: 'Related Property (optional)',
                      border: OutlineInputBorder(),
                    ),
                    items: properties
                        .map((p) => DropdownMenuItem(
                              value: p['id'] as String,
                              child: Text(p['title'] ?? ''),
                            ))
                        .toList(),
                    onChanged: (v) => setModal(() => selectedPropertyId = v),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: notesCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (titleCtrl.text.isEmpty) return;
                      Navigator.pop(ctx);
                      await _saveDocument(
                        title: titleCtrl.text.trim(),
                        docType: selectedType,
                        status: selectedStatus,
                        leadId: selectedLeadId,
                        propertyId: selectedPropertyId,
                        notes: notesCtrl.text.trim(),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2D68FF),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Save Document',
                        style: TextStyle(color: Colors.white, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _saveDocument({
    required String title,
    required String docType,
    required String status,
    String? leadId,
    String? propertyId,
    String? notes,
  }) async {
    try {
      final uid = _supabase.auth.currentUser?.id;
      if (uid == null) return;

      final agentRes = await _supabase
          .from('agents')
          .select('id')
          .eq('user_id', uid)
          .single();

      await _supabase.from('documents').insert({
        'agent_id': agentRes['id'],
        'title': title,
        'doc_type': docType,
        'status': status,
        if (leadId != null) 'lead_id': leadId,
        if (propertyId != null) 'property_id': propertyId,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      });

      _loadDocuments();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _updateStatus(String docId, String newStatus) async {
    try {
      await _supabase
          .from('documents')
          .update({'status': newStatus}).eq('id', docId);
      _loadDocuments();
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
      appBar: AppBar(
        title: const Text('Documents'),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: _addDocument),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _filters.map((filter) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      selectedColor: const Color(0xFF2D68FF),
                      labelStyle: TextStyle(
                        color: _selectedFilter == filter
                            ? Colors.white
                            : Colors.black87,
                      ),
                      label: Text(filter),
                      selected: _selectedFilter == filter,
                      onSelected: (_) {
                        setState(() {
                          _selectedFilter = filter;
                          _applyFilter();
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.folder_open,
                                  size: 60, color: Colors.grey[400]),
                              const SizedBox(height: 12),
                              Text(
                                'No $_selectedFilter documents yet',
                                style: TextStyle(color: Colors.grey[500]),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadDocuments,
                          child: ListView.builder(
                            itemCount: _filtered.length,
                            itemBuilder: (context, index) {
                              final doc = _filtered[index];
                              final status = doc['status'] as String?;
                              final color = _statusColor(status);
                              final leadName = doc['leads']?['name'] as String?;
                              final propertyTitle =
                                  doc['properties']?['title'] as String?;
                              final subtitle = [leadName, propertyTitle]
                                  .where((s) => s != null)
                                  .join(' · ');

                              return Card(
                                margin: const EdgeInsets.only(bottom: 16),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                                elevation: 2,
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        leading: Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: color.withOpacity(0.15),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Icon(
                                            _statusIcon(status),
                                            color: color,
                                          ),
                                        ),
                                        title: Text(
                                          doc['title'] ?? '',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold),
                                        ),
                                        subtitle: Text(
                                          subtitle.isNotEmpty
                                              ? subtitle
                                              : doc['doc_type'] ?? '',
                                        ),
                                        trailing: PopupMenuButton<String>(
                                          onSelected: (newStatus) =>
                                              _updateStatus(
                                                  doc['id'], newStatus),
                                          itemBuilder: (_) => [
                                            'Draft',
                                            'Pending Signature',
                                            'Signed & Verified',
                                            'Completed',
                                          ]
                                              .map((s) => PopupMenuItem(
                                                    value: s,
                                                    child: Text(s),
                                                  ))
                                              .toList(),
                                          icon: const Icon(Icons.more_vert),
                                        ),
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Status: ${status ?? '—'}',
                                            style: TextStyle(
                                              color: color,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Text(_formatDate(doc['created_at'])),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      MyElevatedButton(
                                        backgroundColor: color,
                                        text: _actionLabel(status),
                                        onTap: () {},
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
