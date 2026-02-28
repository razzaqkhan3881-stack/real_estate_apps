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

  int totalListings = 0;
  int activeListings = 0;
  int totalFavorites = 0;

  List<Map<String, dynamic>> topProperties = [];

  @override
  void initState() {
    super.initState();
    _fetchAnalytics();
  }

  Future<void> _fetchAnalytics() async {
    try {
      final agentRes = await _supabase
          .from('agents')
          .select('id')
          .eq('user_id', _supabase.auth.currentUser!.id)
          .maybeSingle();

      if (agentRes != null) {
        final agentId = agentRes['id'];

        final props = await _supabase
            .from('properties')
            .select('id, title, is_active')
            .eq('agent_id', agentId);

        final propList = List<Map<String, dynamic>>.from(props);
        totalListings = propList.length;
        activeListings = propList.where((p) => p['is_active'] == true).length;

        if (propList.isNotEmpty) {
          final propIds = propList.map((p) => p['id']).toList();
          final favRes = await _supabase
              .from('favorites')
              .select('property_id')
              .inFilter('property_id', propIds);
          totalFavorites = (favRes as List).length;
        }

        topProperties = propList.take(3).toList();
      }
    } catch (e) {
      debugPrint('Analytics error: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f6fa),
      appBar: AppBar(
        title: const Text("Analytics"),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                          title: "Active Listings",
                          value: activeListings.toString(),
                          change: "Listed publicly",
                          color: Colors.purple,
                        ),
                        StatCard(
                          title: "Inactive",
                          value: (totalListings - activeListings).toString(),
                          change: "Needs review",
                          color: Colors.orange,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text("Views Over Time",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 16),
                    const BarChartWidget(),
                    const SizedBox(height: 24),
                    const Text("Top Performing Listings",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    ...topProperties.asMap().entries.map(
                          (e) => ListingTile(
                            title: e.value['title'] ?? 'Property',
                            views: e.value['is_active'] == true
                                ? 'Active'
                                : 'Inactive',
                            isTop: e.key == 0,
                          ),
                        ),
                    const SizedBox(height: 24),
                    const Text("Lead Conversion Rate",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    const ProgressRow(
                        label: "Views to Leads",
                        value: 0.019,
                        percentText: "1.9%",
                        color: Colors.blue),
                    const ProgressRow(
                        label: "Leads to Tours",
                        value: 0.75,
                        percentText: "75%",
                        color: Colors.teal),
                    const ProgressRow(
                        label: "Tours to Contracts",
                        value: 0.28,
                        percentText: "28%",
                        color: Colors.purple),
                  ],
                ),
              ),
            ),
    );
  }
}
