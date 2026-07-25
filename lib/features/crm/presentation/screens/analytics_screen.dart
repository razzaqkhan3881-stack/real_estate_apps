import 'package:flutter/material.dart';
import 'package:real_estate_apps/features/crm/presentation/widgets/buildbarchart.dart';
import 'package:real_estate_apps/features/crm/presentation/widgets/buildlisttile.dart';
import 'package:real_estate_apps/features/crm/presentation/widgets/buildprogressrow.dart';
import 'package:real_estate_apps/features/crm/presentation/widgets/statecard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final _supabase = Supabase.instance.client;
  bool isLoading = true;
  String? errorMessage;

  int totalListings = 0;
  int activeListings = 0;
  int totalFavorites = 0;
  int totalViews = 0;
  int totalLeads = 0;
  int warmLeads = 0;
  int hotLeads = 0;
  int coldLeads = 0;

  List<Map<String, dynamic>> topProperties = [];
  List<Map<String, dynamic>> viewsOverTime = [];

  @override
  void initState() {
    super.initState();
    _fetchAnalytics();
  }

  Future<void> _fetchAnalytics() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not logged in');

      // 1. Get agent
      final agentRes = await _supabase
          .from('agents')
          .select('id')
          .eq('user_id', userId)
          .maybeSingle();

      if (agentRes == null) {
        setState(() {
          isLoading = false;
          errorMessage = 'Agent profile not found.';
        });
        return;
      }

      final agentId = agentRes['id'];

      // 2. Fetch properties
      final props = await _supabase
          .from('properties')
          .select('id, title, is_active, view_count')
          .eq('agent_id', agentId);

      final propList = List<Map<String, dynamic>>.from(props);
      totalListings = propList.length;
      activeListings = propList.where((p) => p['is_active'] == true).length;
      totalViews =
          propList.fold(0, (sum, p) => sum + ((p['view_count'] ?? 0) as int));

      if (propList.isNotEmpty) {
        final propIds = propList.map((p) => p['id']).toList();

        // 3. Favorites
        final favRes = await _supabase
            .from('favorites')
            .select('property_id')
            .inFilter('property_id', propIds);
        totalFavorites = (favRes as List).length;

        // 4. Top properties by view_count
        final sorted = [...propList]..sort((a, b) =>
            ((b['view_count'] ?? 0) as int)
                .compareTo((a['view_count'] ?? 0) as int));
        topProperties = sorted.take(3).toList();

        // 5. Bar chart — top 7 by views
        viewsOverTime = sorted.take(7).map((p) {
          final title = (p['title'] ?? 'Property').toString();
          return {
            'month': title.split(' ').first,
            'count': (p['view_count'] ?? 0) as int,
          };
        }).toList();
      }

      // 6. Leads — queried by agent_id (not property_id)
      final leadsRes = await _supabase
          .from('leads')
          .select('id, status')
          .eq('agent_id', agentId);

      final leadsList = List<Map<String, dynamic>>.from(leadsRes);
      totalLeads = leadsList.length;
      hotLeads = leadsList.where((l) => l['status'] == 'Hot').length;
      warmLeads = leadsList.where((l) => l['status'] == 'Warm').length;
      coldLeads = leadsList.where((l) => l['status'] == 'Cold').length;
    } catch (e) {
      debugPrint('Analytics error: $e');
      if (mounted) {
        setState(() => errorMessage = 'Failed to load analytics: $e');
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // ── Conversion helpers ──────────────────────────────────────────
  double get viewsToLeads =>
      totalViews > 0 ? (totalLeads / totalViews).clamp(0.0, 1.0) : 0.0;

  double get hotRate =>
      totalLeads > 0 ? (hotLeads / totalLeads).clamp(0.0, 1.0) : 0.0;

  double get warmRate =>
      totalLeads > 0 ? (warmLeads / totalLeads).clamp(0.0, 1.0) : 0.0;

  String _pct(double v) => '${(v * 100).toStringAsFixed(1)}%';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f6fa),
      appBar: AppBar(
        title: const Text("Analytics"),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                isLoading = true;
                errorMessage = null;
              });
              _fetchAnalytics();
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 48, color: Colors.red),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.red, fontSize: 14)),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            isLoading = true;
                            errorMessage = null;
                          });
                          _fetchAnalytics();
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : SafeArea(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      setState(() => isLoading = true);
                      await _fetchAnalytics();
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Stat Cards ────────────────────────────
                          GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 1.6,
                            children: [
                              StatCard(
                                title: "Total Listings",
                                value: totalListings.toString(),
                                change: "Active: $activeListings",
                                color: Colors.blue,
                              ),
                              StatCard(
                                title: "Saved by Users",
                                value: totalFavorites.toString(),
                                change: "Across all properties",
                                color: Colors.teal,
                              ),
                              StatCard(
                                title: "Total Views",
                                value: totalViews.toString(),
                                change: "All properties",
                                color: Colors.purple,
                              ),
                              StatCard(
                                title: "Total Leads",
                                value: totalLeads.toString(),
                                change: "Hot: $hotLeads  Warm: $warmLeads",
                                color: Colors.orange,
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),

                          // ── Bar Chart ─────────────────────────────
                          const Text("Views Per Property",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 16),
                          BarChartWidget(data: viewsOverTime),

                          const SizedBox(height: 24),

                          // ── Top Properties ────────────────────────
                          const Text("Top Performing Listings",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 12),
                          topProperties.isEmpty
                              ? const Text('No listings found.',
                                  style: TextStyle(color: Colors.grey))
                              : Column(
                                  children: topProperties
                                      .asMap()
                                      .entries
                                      .map(
                                        (e) => ListingTile(
                                          title: e.value['title'] ?? 'Property',
                                          views:
                                              '${e.value['view_count'] ?? 0} views',
                                          isTop: e.key == 0,
                                        ),
                                      )
                                      .toList(),
                                ),

                          const SizedBox(height: 24),

                          // ── Lead Status Breakdown ─────────────────
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("Lead Status Breakdown",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16)),
                              Text('$totalLeads total leads',
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ProgressRow(
                            label: "Views to Leads",
                            value: viewsToLeads,
                            percentText: _pct(viewsToLeads),
                            color: Colors.blue,
                          ),
                          ProgressRow(
                            label: "Hot Leads",
                            value: hotRate,
                            percentText: _pct(hotRate),
                            color: Colors.red,
                          ),
                          ProgressRow(
                            label: "Warm Leads",
                            value: warmRate,
                            percentText: _pct(warmRate),
                            color: Colors.orange,
                          ),

                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }
}
