import 'package:flutter/material.dart';
import 'package:real_estate_apps/features/booking/presentation/screens/booking_screen.dart';
import 'package:real_estate_apps/features/booking/presentation/screens/neighborhood_screen.dart';
import 'package:real_estate_apps/features/booking/presentation/screens/virtual_3d_screen.dart';
import 'package:real_estate_apps/features/properties/presentation/screens/mapviewscreens/mapviewscreenstub.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PropertyDetailsScreen extends StatefulWidget {
  final String propertyId;
  final String userId;

  const PropertyDetailsScreen({
    super.key,
    required this.propertyId,
    required this.userId,
  });

  @override
  State<PropertyDetailsScreen> createState() => _PropertyDetailsScreenState();
}

class _PropertyDetailsScreenState extends State<PropertyDetailsScreen> {
  final _supabase = Supabase.instance.client;
  bool isLoading = true;
  Map<String, dynamic>? property;
  Map<String, dynamic>? agent;
  List<Map<String, dynamic>> images = [];
  bool _isFavorited = false;

  @override
  void initState() {
    super.initState();
    _fetchProperty();
    _checkFavorite();
  }

  Future<void> _fetchProperty() async {
    try {
      final res = await _supabase
          .from('properties')
          .select(
              '*, property_images(*), agents(*, users(full_name, avatar_url, phone))')
          .eq('id', widget.propertyId)
          .maybeSingle();

      if (res != null && mounted) {
        final rawImages = res['property_images'];
        final parsedImages = rawImages is List
            ? rawImages.map((e) => Map<String, dynamic>.from(e as Map)).toList()
            : <Map<String, dynamic>>[];

        setState(() {
          property = Map<String, dynamic>.from(res);
          images = parsedImages;
          agent = res['agents'] != null
              ? Map<String, dynamic>.from(res['agents'])
              : null;
          isLoading = false;
        });
      } else {
        if (mounted) setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint('Property fetch error: $e');
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _checkFavorite() async {
    try {
      final res = await _supabase
          .from('favorites')
          .select()
          .eq('user_id', widget.userId)
          .eq('property_id', widget.propertyId)
          .maybeSingle();
      if (mounted) setState(() => _isFavorited = res != null);
    } catch (_) {}
  }

  Future<void> _toggleFavorite() async {
    try {
      if (_isFavorited) {
        await _supabase
            .from('favorites')
            .delete()
            .eq('user_id', widget.userId)
            .eq('property_id', widget.propertyId);
      } else {
        await _supabase.from('favorites').insert({
          'user_id': widget.userId,
          'property_id': widget.propertyId,
        });
      }
      if (mounted) setState(() => _isFavorited = !_isFavorited);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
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

  void _openMap(String title, String location) {
    final lat = property?['latitude'] != null
        ? double.tryParse(property!['latitude'].toString())
        : null;
    final lng = property?['longitude'] != null
        ? double.tryParse(property!['longitude'].toString())
        : null;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MapViewScreen(
          propertyTitle: title,
          propertyLocation: location,
          latitude: lat,
          longitude: lng,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (property == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Property not found')),
      );
    }

    final title = property!['title'] ?? 'Modern Loft Downtown';
    final location =
        property!['location'] ?? property!['city'] ?? 'San Francisco, CA';
    final price = property!['price']?.toString() ?? '3,200';
    final beds = property!['bedrooms']?.toString() ?? '2';
    final baths = property!['bathrooms']?.toString() ?? '2';
    final sqft = property!['area_sqft']?.toString() ?? '1,200';
    final description = property!['description'] ??
        'Beautiful modern property with stunning views and premium finishes.';
    final agentName =
        agent?['users']?['full_name'] ?? agent?['agency_name'] ?? 'Agent';
    final agentAvatar = agent?['users']?['avatar_url'] ?? '';
    final agentPhone = agent?['users']?['phone'] ?? '';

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
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: CircleAvatar(
                      backgroundColor: Colors.white.withOpacity(0.9),
                      child: IconButton(
                        icon: Icon(
                          _isFavorited ? Icons.favorite : Icons.favorite_border,
                          color: _isFavorited ? Colors.red : Colors.black87,
                        ),
                        onPressed: _toggleFavorite,
                      ),
                    ),
                  ),
                ],
                flexibleSpace: ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(bottom: Radius.circular(32)),
                  child: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          _primaryImage,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: Colors.grey[200],
                            child: const Icon(Icons.home, size: 60),
                          ),
                        ),
                        if (images.length > 1)
                          Positioned(
                            bottom: 16,
                            left: 16,
                            right: 16,
                            child: SizedBox(
                              height: 60,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: images.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (context, i) => ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    images[i]['image_url'] ?? '',
                                    width: 80,
                                    height: 60,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      width: 80,
                                      color: Colors.grey[300],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withOpacity(0.2),
                                Colors.transparent,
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
                      GestureDetector(
                        onTap: () => _openMap(title, location),
                        child: Row(children: [
                          const Icon(Icons.location_on,
                              size: 16, color: Colors.blue),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              location,
                              style: const TextStyle(
                                color: Colors.blue,
                                fontSize: 15,
                                decoration: TextDecoration.underline,
                                decorationColor: Colors.blue,
                              ),
                            ),
                          ),
                          const Icon(Icons.map_outlined,
                              size: 16, color: Colors.blue),
                        ]),
                      ),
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
                                    fontWeight: FontWeight.bold, fontSize: 16)),
                            const Text('Property Agent',
                                style: TextStyle(
                                    color: Colors.grey, fontSize: 13)),
                          ],
                        ),
                        const Spacer(),
                        _agentAction(Icons.chat_bubble_outline, () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Opening chat...')),
                          );
                        }),
                        const SizedBox(width: 12),
                        _agentAction(Icons.phone_outlined, () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(agentPhone.isNotEmpty
                                    ? 'Calling $agentPhone...'
                                    : 'No phone available')),
                          );
                        }),
                      ]),
                      const SizedBox(height: 24),
                      if (_hasAmenities()) ...[
                        const Text('Amenities',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: _buildAmenityChips(),
                        ),
                        const SizedBox(height: 24),
                      ],
                      _featureButton(
                        icon: Icons.view_in_ar_rounded,
                        label: 'Start 3D Virtual Tour',
                        color: Colors.blue,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => VirtualTourScreen(
                              propertyId: widget.propertyId,
                              propertyTitle: title,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _featureButton(
                        icon: Icons.analytics_outlined,
                        label: 'Neighborhood Insights',
                        color: Colors.indigo,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const NeighborhoodInsightsScreen(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _featureButton(
                        icon: Icons.map_outlined,
                        label: 'View on Map',
                        color: Colors.teal,
                        onTap: () => _openMap(title, location),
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
                    offset: const Offset(0, -5),
                  ),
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
                  child: const Text(
                    'Book a Tour',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  bool _hasAmenities() {
    if (property == null) return false;
    return property!['parking'] == true ||
        property!['pet_friendly'] == true ||
        property!['wifi'] == true ||
        property!['heating'] == true ||
        property!['ac'] == true ||
        property!['pool'] == true;
  }

  List<Widget> _buildAmenityChips() {
    final Map<String, IconData> amenities = {
      if (property!['parking'] == true) 'Parking': Icons.local_parking,
      if (property!['pet_friendly'] == true) 'Pet Friendly': Icons.pets,
      if (property!['wifi'] == true) 'Wi-Fi': Icons.wifi,
      if (property!['heating'] == true) 'Heating': Icons.thermostat,
      if (property!['ac'] == true) 'Air Conditioning': Icons.ac_unit,
      if (property!['pool'] == true) 'Pool': Icons.pool,
    };

    return amenities.entries.map((e) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.07),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(e.value, size: 16, color: Colors.blue),
            const SizedBox(width: 6),
            Text(e.key,
                style: const TextStyle(color: Colors.blue, fontSize: 13)),
          ],
        ),
      );
    }).toList();
  }

  Widget _specItem(IconData icon, String label) {
    return Row(children: [
      Icon(icon, size: 20, color: Colors.blue.shade700),
      const SizedBox(width: 8),
      Text(label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
    ]);
  }

  Widget _agentAction(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade200),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 20, color: Colors.black87),
      ),
    );
  }

  Widget _featureButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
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
