import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:real_estate_apps/core/providers/user_profile_provider.dart';
import 'package:real_estate_apps/features/crm/presentation/widgets/buildsection.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import 'package:real_estate_apps/features/auth/data/models/user_model.dart';
import 'package:real_estate_apps/features/crm/presentation/screens/addlist_screen.dart';
import 'package:real_estate_apps/features/crm/presentation/screens/analytics_screen.dart';
import 'package:real_estate_apps/features/crm/presentation/screens/document_screen.dart';
import 'package:real_estate_apps/features/crm/presentation/screens/lead_list_screen.dart';
import 'package:real_estate_apps/features/crm/presentation/widgets/buildactioncard.dart';
import 'package:real_estate_apps/features/crm/presentation/widgets/buildheader.dart';
import 'package:real_estate_apps/features/profile/presentation/screens/profile_screen.dart';
import 'package:real_estate_apps/core/widgets/buildbottomnavbar.dart';

class AgentDashboardScreen extends StatefulWidget {
  final String userId;
  const AgentDashboardScreen({super.key, required this.userId});

  @override
  State<AgentDashboardScreen> createState() => _AgentDashboardScreenState();
}

class _AgentDashboardScreenState extends State<AgentDashboardScreen> {
  final _supabase = Supabase.instance.client;
  int _currentIndex = 0;

  User? currentUser;
  Map<String, dynamic>? agentData;
  List<Map<String, dynamic>> agentProperties = [];
  List<Map<String, dynamic>> recentLeads = [];
  bool isLoading = true;

  late final UserProfileProvider _userProfileProvider;

  @override
  void initState() {
    super.initState();
    _userProfileProvider = UserProfileProvider()..fetchUser(widget.userId);
    _fetchData();
  }

  Future<void> _fetchData() async {
    if (mounted) setState(() => isLoading = true);
    try {
      final userRes = await _supabase
          .from('users')
          .select()
          .eq('id', widget.userId)
          .maybeSingle();
      if (userRes != null) {
        currentUser = User.fromMap(Map<String, dynamic>.from(userRes));
      }

      final agentRes = await _supabase
          .from('agents')
          .select()
          .eq('user_id', widget.userId)
          .maybeSingle();

      if (agentRes != null) {
        agentData = Map<String, dynamic>.from(agentRes);
        final agentId = agentData!['id'];

        final propsRes = await _supabase
            .from('properties')
            .select('*, property_images(image_url, is_primary)')
            .eq('agent_id', agentId)
            .order('created_at', ascending: false)
            .limit(5);

        agentProperties = (propsRes as List?)
                ?.map((e) => Map<String, dynamic>.from(e as Map))
                .toList() ??
            [];

        final leadsRes = await _supabase
            .from('leads')
            .select()
            .eq('agent_id', agentId)
            .order('created_at', ascending: false)
            .limit(3);

        recentLeads = (leadsRes as List?)
                ?.map((e) => Map<String, dynamic>.from(e as Map))
                .toList() ??
            [];
      }
    } catch (e) {
      debugPrint('Agent fetch error: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _onRefresh() async {
    _userProfileProvider.refresh();
    await _fetchData();
  }

  List<Widget> get _screens => [
        _buildDashboardBody(),
        const LeadingListScreen(),
        const DocumentsScreen(),
        ProfileScreen(userId: widget.userId),
      ];

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _userProfileProvider,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : _screens[_currentIndex],
        bottomNavigationBar: BuildBottomNavBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          icons: const [
            Icons.dashboard_outlined,
            Icons.people_outline,
            Icons.article_outlined,
            Icons.person_outline,
          ],
          labels: const ['Dashboard', 'Leads', 'Docs', 'Profile'],
        ),
      ),
    );
  }

  Widget _buildDashboardBody() {
    final totalListings = agentProperties.length;
    final activeListings =
        agentProperties.where((p) => p['is_active'] == true).length;

    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            BuildHeader(
              userId: widget.userId,
              fallbackName: 'Agent',
              onTapAvatar: () {},
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      _statCard('Listings', '$totalListings', Colors.blue),
                      const SizedBox(width: 12),
                      _statCard('Active', '$activeListings', Colors.green),
                      const SizedBox(width: 12),
                      _statCard(
                          'Leads', '${recentLeads.length}', Colors.orange),
                    ],
                  ),
                  const SizedBox(height: 28),
                  BuildSectionHeader(
                    title: 'Recent Leads',
                    action: 'Manage',
                    nav: () => setState(() => _currentIndex = 1),
                  ),
                  const SizedBox(height: 12),
                  recentLeads.isEmpty
                      ? _emptyState(Icons.people_outline, 'No leads yet')
                      : Column(
                          children: recentLeads.map((lead) {
                            final status = lead['status'] ?? 'New';
                            return _leadTile(
                              name: lead['name'] ?? '',
                              sub: lead['budget'] ?? '—',
                              label: status,
                              labelBg: _statusBg(status),
                              labelText: _statusFg(status),
                            );
                          }).toList(),
                        ),
                  const SizedBox(height: 28),
                  const Text(
                    'Quick Actions',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.4,
                    children: [
                      BuildActionCard(
                        icon: Icons.add,
                        label: 'Add Listing',
                        bgColor: const Color(0xFFEFF6FF),
                        iconColor: const Color(0xFF2563EB),
                        ontap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const AddListScreen()),
                          );
                          _fetchData();
                        },
                      ),
                      BuildActionCard(
                        icon: Icons.people_outline,
                        label: 'View Leads',
                        bgColor: const Color(0xFFF8FAFC),
                        iconColor: Colors.blueGrey,
                        ontap: () => setState(() => _currentIndex = 1),
                      ),
                      BuildActionCard(
                        icon: Icons.bar_chart_rounded,
                        label: 'Analytics',
                        bgColor: const Color(0xFFF8FAFC),
                        iconColor: Colors.blueGrey,
                        ontap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const AnalyticsScreen()),
                        ),
                      ),
                      BuildActionCard(
                        icon: Icons.article_outlined,
                        label: 'Documents',
                        bgColor: const Color(0xFFF8FAFC),
                        iconColor: Colors.blueGrey,
                        ontap: () => setState(() => _currentIndex = 2),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  const BuildSectionHeader(
                    title: 'My Listings',
                    action: 'View All',
                  ),
                  const SizedBox(height: 12),
                  agentProperties.isEmpty
                      ? _emptyState(Icons.home_outlined, 'No listings yet')
                      : Column(
                          children: agentProperties
                              .map((prop) => _buildListingTile(prop))
                              .toList(),
                        ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: color, fontSize: 12)),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                  color: color, fontSize: 26, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _leadTile({
    required String name,
    required String sub,
    required String label,
    required Color labelBg,
    required Color labelText,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.blue.shade100,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: Colors.blue),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(sub,
                    style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: labelBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              label,
              style: TextStyle(
                  color: labelText, fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListingTile(Map<String, dynamic> prop) {
    final rawImages = prop['property_images'];
    final images = rawImages is List
        ? rawImages.map((e) => Map<String, dynamic>.from(e as Map)).toList()
        : <Map<String, dynamic>>[];

    final imgUrl = images.isNotEmpty
        ? (images.firstWhere(
              (i) => i['is_primary'] == true,
              orElse: () => images.first,
            )['image_url'] ??
            '')
        : '';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: imgUrl.isNotEmpty
                ? Image.network(
                    imgUrl,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _imgPlaceholder(),
                  )
                : _imgPlaceholder(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  prop['title'] ?? '',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
                Text(
                  prop['city'] ?? '',
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
                Text(
                  '\$${prop['price']}/mo',
                  style: const TextStyle(
                      color: Color(0xFF2563EB), fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: prop['is_active'] == true
                  ? const Color(0xFFD1FAE5)
                  : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              prop['is_active'] == true ? 'Active' : 'Inactive',
              style: TextStyle(
                color: prop['is_active'] == true
                    ? Colors.green.shade700
                    : Colors.grey,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imgPlaceholder() => Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.home, color: Colors.grey),
      );

  Widget _emptyState(IconData icon, String message) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: Column(
            children: [
              Icon(icon, size: 48, color: Colors.grey[300]),
              const SizedBox(height: 8),
              Text(
                message,
                style: TextStyle(color: Colors.grey[400], fontSize: 14),
              ),
            ],
          ),
        ),
      );

  Color _statusBg(String status) {
    switch (status.toLowerCase()) {
      case 'hot':
        return const Color(0xFFFEE2E2);
      case 'warm':
        return const Color(0xFFFEF3C7);
      case 'cold':
        return const Color(0xFFDCFCE7);
      default:
        return const Color(0xFFEFF6FF);
    }
  }

  Color _statusFg(String status) {
    switch (status.toLowerCase()) {
      case 'hot':
        return Colors.red.shade700;
      case 'warm':
        return Colors.orange.shade700;
      case 'cold':
        return Colors.green.shade700;
      default:
        return const Color(0xFF2563EB);
    }
  }
}
