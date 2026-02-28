import 'package:flutter/material.dart';
import 'package:real_estate_apps/features/booking/presentation/screens/property_detail_screen.dart';
import 'package:real_estate_apps/features/properties/presentation/widgets/propertycard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SavedPropertiesScreen extends StatefulWidget {
  const SavedPropertiesScreen({super.key});

  @override
  State<SavedPropertiesScreen> createState() => _SavedPropertiesScreenState();
}

class _SavedPropertiesScreenState extends State<SavedPropertiesScreen> {
  final _supabase = Supabase.instance.client;
  int selectedTab = 0;
  bool isLoading = true;
  List<Map<String, dynamic>> savedProperties = [];
  final tabs = ["All", "Apartments", "Houses"];

  @override
  void initState() {
    super.initState();
    _loadSavedProperties();
  }

  Future<void> _loadSavedProperties() async {
    setState(() => isLoading = true);
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        setState(() => isLoading = false);
        return;
      }

      final res = await _supabase
          .from('favorites')
          .select(
              'property_id, properties(*, property_images(image_url, is_primary))')
          .eq('user_id', userId);

      setState(() {
        savedProperties = List<Map<String, dynamic>>.from(
          (res as List).map((e) => e['properties']).whereType<Map>(),
        );
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading saved properties: $e');
      setState(() => isLoading = false);
    }
  }

  Future<void> _removeFromFavorites(String propertyId) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    try {
      await _supabase
          .from('favorites')
          .delete()
          .eq('user_id', userId)
          .eq('property_id', propertyId);

      setState(() {
        savedProperties.removeWhere((p) => p['id'] == propertyId);
      });
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error removing: $e')));
    }
  }

  String _getPrimaryImage(Map<String, dynamic> property) {
    final images = property['property_images'] as List?;
    if (images != null && images.isNotEmpty) {
      final primary = images.firstWhere(
        (img) => img['is_primary'] == true,
        orElse: () => images.first,
      );
      return primary['image_url'] ?? '';
    }
    return 'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=800';
  }

  List<Map<String, dynamic>> get _filteredProperties {
    if (selectedTab == 0) return savedProperties;
    final typeMap = {1: 'Apartment', 2: 'House'};
    return savedProperties
        .where((p) => p['property_type'] == typeMap[selectedTab])
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F6FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Saved Properties",
            style: TextStyle(color: Colors.black)),
        actions: [
          TextButton(
            onPressed: () async {
              final userId = _supabase.auth.currentUser?.id;
              if (userId == null) return;
              await _supabase.from('favorites').delete().eq('user_id', userId);
              setState(() => savedProperties.clear());
            },
            child: const Text("Clear All",
                style: TextStyle(
                    color: Color(0xff2D68FF), fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildTabs(),
          const SizedBox(height: 8),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (isLoading) return const Center(child: CircularProgressIndicator());
    if (_filteredProperties.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite_border, size: 60, color: Colors.grey),
            SizedBox(height: 12),
            Text("No saved properties yet",
                style: TextStyle(color: Colors.grey, fontSize: 16)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadSavedProperties,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 20),
        itemCount: _filteredProperties.length,
        itemBuilder: (context, index) {
          final property = _filteredProperties[index];
          final id = property['id'] as String;

          return Stack(
            children: [
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PropertyDetailsScreen(
                      propertyId: id,
                      userId: _supabase.auth.currentUser?.id,
                    ),
                  ),
                ),
                child: PropertyCard(
                  imgUrl: _getPrimaryImage(property),
                  match: property['property_type'] ?? 'Property',
                  title: property['title'] ?? '',
                  price: '\$${property['price']}/mo',
                  location: property['location'] ?? property['city'] ?? '',
                  beds: '${property['bedrooms'] ?? 0}',
                  baths: '${property['bathrooms'] ?? 0}',
                  sqft: '${property['area_sqft'] ?? 0}',
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  radius: 18,
                  child: IconButton(
                    onPressed: () => _removeFromFavorites(id),
                    icon:
                        const Icon(Icons.favorite, color: Colors.red, size: 18),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTabs() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final selected = selectedTab == index;
          return GestureDetector(
            onTap: () => setState(() => selectedTab = index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: selected ? const Color(0xff2D68FF) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xffE5E7EB)),
              ),
              alignment: Alignment.center,
              child: Text(
                tabs[index],
                style: TextStyle(
                  color: selected ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemCount: tabs.length,
      ),
    );
  }
}
