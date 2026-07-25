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
  final String query;

  const SearchResultScreen({
    super.key,
    required this.type,
    required this.bedrooms,
    required this.bathrooms,
    required this.vibe,
    required this.commute,
    required this.amenities,
    this.query = '',
  });

  @override
  State<SearchResultScreen> createState() => _SearchResultScreenState();
}

class _SearchResultScreenState extends State<SearchResultScreen> {
  final _supabase = Supabase.instance.client;

  bool isLoading = true;
  List<Map<String, dynamic>> results = [];

  List<Map<String, dynamic>> _allResults = [];

  String? _selectedCategoryType;

  late final TextEditingController _searchController;

  List<Map<String, dynamic>> get _displayedResults {
    if (_selectedCategoryType == null) return _allResults;
    return _allResults
        .where((p) => p['property_type']?.toString() == _selectedCategoryType)
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.query);
    _searchController.addListener(_onSearchChanged);
    _search();
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _search();
    });
  }

  Future<void> _search() async {
    if (mounted) setState(() => isLoading = true);
    try {
      var query = _supabase
          .from('properties')
          .select('*, property_images(image_url, is_primary)')
          .eq('is_active', true);

      final searchText = _searchController.text.trim();
      if (searchText.isNotEmpty) {
        query = query.or(
          'title.ilike.%$searchText%,'
          'location.ilike.%$searchText%,'
          'city.ilike.%$searchText%,'
          'address.ilike.%$searchText%',
        );
      }

      if (widget.type.isNotEmpty) {
        query = query.eq('property_type', widget.type);
      }

      if (widget.bedrooms != 'Any') {
        final minBeds = int.tryParse(widget.bedrooms.replaceAll('+', '')) ?? 0;
        query = query.gte('bedrooms', minBeds);
      }

      if (widget.bathrooms != 'Any') {
        final minBaths =
            int.tryParse(widget.bathrooms.replaceAll('+', '')) ?? 0;
        query = query.gte('bathrooms', minBaths);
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
      if (widget.amenities['Gym'] == true) {
        query = query.eq('gym', true);
      }
      if (widget.amenities['Balcony'] == true) {
        query = query.eq('balcony', true);
      }

      final res = await query.order('created_at', ascending: false);

      if (mounted) {
        setState(() {
          _allResults = List<Map<String, dynamic>>.from(res);
          _selectedCategoryType = null;
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Search error: $e');
      if (mounted) setState(() => isLoading = false);
    }
  }

  String _formatPrice(Map<String, dynamic> p) {
    final price = p['price'];
    if (price == null) return 'Price on request';
    final listingType = p['listing_type']?.toString().toLowerCase() ?? '';
    final num = double.tryParse(price.toString()) ?? 0;
    String formatted;
    if (num >= 1000000) {
      formatted = '\$${(num / 1000000).toStringAsFixed(1)}M';
    } else if (num >= 1000) {
      formatted = '\$${(num / 1000).toStringAsFixed(0)}K';
    } else {
      formatted = '\$${num.toStringAsFixed(0)}';
    }
    return listingType == 'rent' ? '$formatted/mo' : formatted;
  }

  String _getImage(Map<String, dynamic> p) {
    final images = p['property_images'] as List?;
    if (images != null && images.isNotEmpty) {
      final primary = images.firstWhere(
        (img) => img['is_primary'] == true,
        orElse: () => images.first,
      );
      final url = primary['image_url']?.toString() ?? '';
      if (url.isNotEmpty) return url;
    }
    return 'https://placehold.co/800x600/e8f0fe/2D68FF?text=No+Image';
  }

  @override
  Widget build(BuildContext context) {
    final displayed = _displayedResults;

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
              isLoading
                  ? 'Searching...'
                  : '${displayed.length} propert${displayed.length == 1 ? 'y' : 'ies'} found',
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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: TextField(
              controller: _searchController,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                hintText: 'Search location, property...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _searchController,
                  builder: (_, value, __) => value.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            _search();
                          },
                        )
                      : const SizedBox.shrink(),
                ),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          BuildCategoryBar(
            results: _allResults,
            onCategorySelected: (type) {
              setState(() => _selectedCategoryType = type);
            },
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : displayed.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.search_off,
                                size: 48, color: Colors.grey),
                            const SizedBox(height: 12),
                            Text(
                              _searchController.text.isNotEmpty
                                  ? 'No results for "${_searchController.text}"'
                                  : 'No properties found',
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: displayed.length,
                        itemBuilder: (context, index) {
                          final p = displayed[index];
                          return GestureDetector(
                            onTap: () {
                              final uid = _supabase.auth.currentUser?.id;
                              if (uid == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text(
                                          'Please log in to view details')),
                                );
                                return;
                              }
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PropertyDetailsScreen(
                                    propertyId: p['id'] as String,
                                    userId: uid,
                                  ),
                                ),
                              );
                            },
                            child: PropertyCard(
                              title: p['title'] ?? 'Untitled Property',
                              location: p['location'] ??
                                  p['city'] ??
                                  p['address'] ??
                                  'Location not specified',
                              price: _formatPrice(p),
                              match: p['property_type'] ?? 'Property',
                              beds: '${p['bedrooms'] ?? 0}',
                              baths: '${p['bathrooms'] ?? 0}',
                              sqft: '${p['area_sqft'] ?? p['area'] ?? 0}',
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
