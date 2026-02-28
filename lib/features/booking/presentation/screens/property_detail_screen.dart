import 'package:flutter/material.dart';
import 'package:real_estate_apps/features/booking/presentation/screens/booking_screen.dart';
import 'package:real_estate_apps/features/booking/presentation/screens/neighborhood_screen.dart';
import 'package:real_estate_apps/features/booking/presentation/screens/virtual_3d_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PropertyDetailsScreen extends StatefulWidget {
  final String? propertyId;
  final String? userId;
  const PropertyDetailsScreen({super.key, this.propertyId, this.userId});

  @override
  State<PropertyDetailsScreen> createState() => _PropertyDetailsScreenState();
}

class _PropertyDetailsScreenState extends State<PropertyDetailsScreen> {
  final _supabase = Supabase.instance.client;
  bool isLoading = true;
  Map<String, dynamic>? property;
  Map<String, dynamic>? agent;
  List<Map<String, dynamic>> images = [];

  @override
  void initState() {
    super.initState();
    if (widget.propertyId != null) {
      _fetchProperty();
    } else {
      isLoading = false;
    }
  }

  Future<void> _fetchProperty() async {
    try {
      final res = await _supabase
          .from('properties')
          .select(
              '*, property_images(*), agents(*, users(full_name, avatar_url, phone))')
          .eq('id', widget.propertyId!)
          .maybeSingle();

      if (res != null && mounted) {
        setState(() {
          property = Map<String, dynamic>.from(res);
          images =
              List<Map<String, dynamic>>.from(res['property_images'] ?? []);
          agent = res['agents'] != null
              ? Map<String, dynamic>.from(res['agents'])
              : null;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  String get _primaryImage {
    if (images.isNotEmpty) {
      final primary = images.firstWhere(
        (img) => img['is_primary'] == true,
        orElse: () => images.first,
      );
      return primary['image_url'] ?? '';
    }
    return 'https://images.unsplash.com/photo-1600585154340-be6161a56a0c';
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final title = property?['title'] ?? 'Modern Loft Downtown';
    final location =
        property?['location'] ?? property?['city'] ?? 'San Francisco, CA';
    final price = property?['price']?.toString() ?? '3,200';
    final beds = property?['bedrooms']?.toString() ?? '2';
    final baths = property?['bathrooms']?.toString() ?? '2';
    final sqft = property?['area_sqft']?.toString() ?? '1,200';
    final description = property?['description'] ??
        'Beautiful modern property with stunning views and premium finishes.';
    final agentName =
        agent?['users']?['full_name'] ?? agent?['agency_name'] ?? 'Agent';
    final agentAvatar = agent?['users']?['avatar_url'] ?? '';

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: 400,
                pinned: true,
                elevation: 0,
                automaticallyImplyLeading: false,
                backgroundColor: Colors.white,
                shape: const RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(32)),
                ),
                flexibleSpace: ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(bottom: Radius.circular(32)),
                  child: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(_primaryImage,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                                color: Colors.grey[200],
                                child: const Icon(Icons.home, size: 60))),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withOpacity(0.2),
                                Colors.transparent
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              fontSize: 28, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(children: [
                        const Icon(Icons.location_on,
                            size: 16, color: Colors.blue),
                        const SizedBox(width: 4),
                        Text(location,
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 15)),
                      ]),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.03),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _specItem(Icons.king_bed_outlined, '$beds Beds'),
                            _specItem(Icons.bathtub_outlined, '$baths Baths'),
                            _specItem(Icons.square_foot_outlined, '$sqft sqft'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundImage: agentAvatar.isNotEmpty
                              ? NetworkImage(agentAvatar)
                              : null,
                          child: agentAvatar.isEmpty
                              ? const Icon(Icons.person)
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(agentName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16)),
                              const Text('Property Agent',
                                  style: TextStyle(
                                      color: Colors.grey, fontSize: 13)),
                            ]),
                        const Spacer(),
                        _agentAction(Icons.chat_bubble_outline),
                        const SizedBox(width: 12),
                        _agentAction(Icons.phone_outlined),
                      ]),
                      const SizedBox(height: 24),
                      _featureButton(
                        icon: Icons.view_in_ar_rounded,
                        label: 'Start 3D Virtual Tour',
                        color: Colors.blue,
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const VirtualTourScreen())),
                      ),
                      const SizedBox(height: 12),
                      _featureButton(
                        icon: Icons.analytics_outlined,
                        label: 'Neighborhood Insights',
                        color: Colors.indigo,
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    const NeighborhoodInsightsScreen())),
                      ),
                      const SizedBox(height: 24),
                      const Text('Description',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Text(description,
                          style: const TextStyle(
                              color: Colors.black54,
                              height: 1.6,
                              fontSize: 15)),
                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 20,
            child: CircleAvatar(
              backgroundColor: Colors.white.withOpacity(0.9),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black87),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 20,
                      offset: const Offset(0, -5))
                ],
              ),
              child: Row(children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('\$$price',
                        style: const TextStyle(
                            fontSize: 26, fontWeight: FontWeight.bold)),
                    const Text('Monthly Rent',
                        style: TextStyle(color: Colors.grey, fontSize: 14)),
                  ],
                ),
                const Spacer(),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade600,
                    minimumSize: const Size(170, 58),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    elevation: 0,
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PropertyBookingScreen(
                        propertyId: widget.propertyId,
                        userId: widget.userId,
                      ),
                    ),
                  ),
                  child: const Text('Book a Tour',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16)),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _specItem(IconData icon, String label) {
    return Row(children: [
      Icon(icon, size: 20, color: Colors.blue.shade700),
      const SizedBox(width: 8),
      Text(label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
    ]);
  }

  Widget _agentAction(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade200),
          shape: BoxShape.circle),
      child: Icon(icon, size: 20, color: Colors.black87),
    );
  }

  Widget _featureButton(
      {required IconData icon,
      required String label,
      required Color color,
      required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Text(label,
              style: TextStyle(
                  color: color, fontWeight: FontWeight.bold, fontSize: 15)),
          const Spacer(),
          Icon(Icons.chevron_right, color: color, size: 20),
        ]),
      ),
    );
  }
}
