import 'package:flutter/material.dart';
import 'package:real_estate_apps/features/booking/presentation/screens/property_detail_screen.dart';
import 'package:real_estate_apps/features/properties/presentation/widgets/buildcategorybar.dart';
import 'package:real_estate_apps/features/properties/presentation/widgets/propertycard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SearchResultScreen extends StatefulWidget {
  final String type;
  final String bedrooms;
  final String bathrooms;
  final String vibe;
  final String commute;
  final Map<String, bool> amenities;

  const SearchResultScreen({
    super.key,
    required this.type,
    required this.bedrooms,
    required this.bathrooms,
    required this.vibe,
    required this.commute,
    required this.amenities,
  });

  @override
  State<SearchResultScreen> createState() => _SearchResultScreenState();
}

class _SearchResultScreenState extends State<SearchResultScreen> {
  final _supabase = Supabase.instance.client;
  bool isLoading = true;
  List<Map<String, dynamic>> results = [];

  @override
  void initState() {
    super.initState();
    _search();
  }

  Future<void> _search() async {
    setState(() => isLoading = true);
    try {
      var query = _supabase
          .from('properties')
          .select('*, property_images(image_url, is_primary)')
          .eq('is_active', true);

      if (widget.type != 'Apartment' || widget.type.isNotEmpty) {
        query = query.eq('property_type', widget.type);
      }

      if (widget.bedrooms != 'Any') {
        final minBeds = int.tryParse(widget.bedrooms.replaceAll('+', '')) ?? 0;
        query = query.gte('bedrooms', minBeds);
      }

      if (widget.amenities['Parking'] == true) {
        query = query.eq('parking', true);
      }
      if (widget.amenities['Pet Friendly'] == true) {
        query = query.eq('pet_friendly', true);
      }
      if (widget.amenities['Pool'] == true) {
        query = query.eq('pool', true);
      }

      final res = await query.order('created_at', ascending: false);

      setState(() {
        results = List<Map<String, dynamic>>.from(res);
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Search error: $e');
      setState(() => isLoading = false);
    }
  }

  String _getImage(Map<String, dynamic> p) {
    final images = p['property_images'] as List?;
    if (images != null && images.isNotEmpty) {
      return images.first['image_url'] ?? '';
    }
    return 'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=600';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Search Results",
              style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 18),
            ),
            Text(
              "${results.length} properties found",
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: Column(
        children: [
          const BuildCategoryBar(),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : results.isEmpty
                    ? const Center(child: Text("No properties found"))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: results.length,
                        itemBuilder: (context, index) {
                          final p = results[index];
                          return GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PropertyDetailsScreen(
                                  propertyId: p['id'],
                                  userId: _supabase.auth.currentUser?.id,
                                ),
                              ),
                            ),
                            child: PropertyCard(
                              title: p['title'] ?? '',
                              location: p['location'] ?? p['city'] ?? '',
                              price: '\$${p['price']?.toString() ?? '0'}/mo',
                              match: p['property_type'] ?? 'Property',
                              beds: '${p['bedrooms'] ?? 0}',
                              baths: '${p['bathrooms'] ?? 0}',
                              sqft: '${p['area_sqft'] ?? 0}',
                              imgUrl: _getImage(p),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
