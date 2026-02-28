import 'package:flutter/material.dart';
import 'package:real_estate_apps/features/auth/data/models/user_model.dart'
    as app;
import 'package:real_estate_apps/features/booking/presentation/screens/property_detail_screen.dart';
import 'package:real_estate_apps/features/properties/presentation/screens/search_screen.dart';
import 'package:real_estate_apps/features/properties/presentation/widgets/propertycard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BuyerHomeScreen extends StatefulWidget {
  final String userId;
  const BuyerHomeScreen({super.key, required this.userId});

  @override
  State<BuyerHomeScreen> createState() => _BuyerHomeScreenState();
}

class _BuyerHomeScreenState extends State<BuyerHomeScreen> {
  final _supabase = Supabase.instance.client;
  int selectedCategoryIndex = 0;
  bool isLoadingUser = true;
  bool isLoadingProperties = true;

  app.User? currentUser;
  List<Map<String, dynamic>> properties = [];
  List<Map<String, dynamic>> favoriteIds = [];

  final List<String> categories = [
    "All",
    "Apartment",
    "House",
    "Villa",
    "Office"
  ];
  final List<IconData> categoryIcons = [
    Icons.grid_view_rounded,
    Icons.apartment_rounded,
    Icons.home_rounded,
    Icons.account_balance_rounded,
    Icons.work_rounded,
  ];

  @override
  void initState() {
    super.initState();
    _fetchUser();
    _fetchProperties();
    _fetchFavorites();
  }

  Future<void> _fetchUser() async {
    try {
      final res = await _supabase
          .from('users')
          .select()
          .eq('id', widget.userId)
          .maybeSingle();
      if (res != null && mounted) {
        setState(() {
          currentUser = app.User.fromMap(Map<String, dynamic>.from(res));
          isLoadingUser = false;
        });
      }
    } catch (e) {
      setState(() => isLoadingUser = false);
    }
  }

  Future<void> _fetchProperties({String? type}) async {
    setState(() => isLoadingProperties = true);
    try {
      var query = _supabase
          .from('properties')
          .select('*, property_images(image_url, is_primary)')
          .eq('is_active', true);

      if (type != null && type != 'All') {
        query = query.eq('property_type', type);
      }

      final res = await query.order('created_at', ascending: false).limit(10);

      if (mounted) {
        setState(() {
          properties = List<Map<String, dynamic>>.from(res);
          isLoadingProperties = false;
        });
      }
    } catch (e) {
      setState(() => isLoadingProperties = false);
    }
  }

  Future<void> _fetchFavorites() async {
    try {
      final res = await _supabase
          .from('favorites')
          .select('property_id')
          .eq('user_id', widget.userId);
      if (mounted) {
        setState(() {
          favoriteIds = List<Map<String, dynamic>>.from(res);
        });
      }
    } catch (_) {}
  }

  bool _isFavorited(String propertyId) {
    return favoriteIds.any((f) => f['property_id'] == propertyId);
  }

  Future<void> _toggleFavorite(String propertyId) async {
    final alreadyFavorited = _isFavorited(propertyId);
    setState(() {
      if (alreadyFavorited) {
        favoriteIds.removeWhere((f) => f['property_id'] == propertyId);
      } else {
        favoriteIds.add({'property_id': propertyId});
      }
    });
    try {
      if (alreadyFavorited) {
        await _supabase
            .from('favorites')
            .delete()
            .eq('user_id', widget.userId)
            .eq('property_id', propertyId);
      } else {
        await _supabase.from('favorites').insert({
          'user_id': widget.userId,
          'property_id': propertyId,
        });
      }
    } catch (e) {
      setState(() {
        if (alreadyFavorited) {
          favoriteIds.add({'property_id': propertyId});
        } else {
          favoriteIds.removeWhere((f) => f['property_id'] == propertyId);
        }
      });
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 25),
              _buildSearchBar(),
              const SizedBox(height: 25),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Recommended Properties",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text("See All",
                        style: TextStyle(color: Color(0xFF2D68FF))),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              isLoadingProperties
                  ? const Center(child: CircularProgressIndicator())
                  : properties.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Text("No properties found"),
                          ),
                        )
                      : Column(
                          children: properties.map((property) {
                            final id = property['id'] as String;
                            return Stack(
                              children: [
                                GestureDetector(
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => PropertyDetailsScreen(
                                        propertyId: id,
                                        userId: widget.userId,
                                      ),
                                    ),
                                  ),
                                  child: PropertyCard(
                                    title: property['title'] ?? '',
                                    location: property['location'] ??
                                        property['city'] ??
                                        '',
                                    price:
                                        '\$${property['price']?.toString() ?? '0'}/mo',
                                    match: 'New',
                                    beds: '${property['bedrooms'] ?? 0}',
                                    baths: '${property['bathrooms'] ?? 0}',
                                    sqft: '${property['area_sqft'] ?? 0}',
                                    imgUrl: _getPrimaryImage(property),
                                  ),
                                ),
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: CircleAvatar(
                                    backgroundColor: Colors.white,
                                    radius: 18,
                                    child: IconButton(
                                      onPressed: () => _toggleFavorite(id),
                                      icon: Icon(
                                        _isFavorited(id)
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        color: _isFavorited(id)
                                            ? Colors.red
                                            : Colors.grey,
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
              const SizedBox(height: 25),
              const Text("Categories",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              _buildCategories(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Welcome back",
                style: TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 4),
            isLoadingUser
                ? const SizedBox(
                    width: 120, height: 16, child: LinearProgressIndicator())
                : Text(
                    currentUser?.fullName ?? 'User',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                  ),
          ],
        ),
        Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade200),
              ),
              padding: const EdgeInsets.all(8),
              child: const Icon(Icons.notifications_none_rounded),
            ),
            const SizedBox(width: 10),
            CircleAvatar(
              radius: 20,
              backgroundColor: Colors.grey.shade200,
              backgroundImage: (currentUser?.avatarUrl.isNotEmpty == true)
                  ? NetworkImage(currentUser!.avatarUrl)
                  : null,
              child: (currentUser?.avatarUrl.isEmpty != false)
                  ? const Icon(Icons.person, size: 20)
                  : null,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      onSubmitted: (value) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AdvancedFiltersScreen()),
        );
      },
      decoration: InputDecoration(
        hintText: "Search location, property...",
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildCategories() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(categories.length, (index) {
          final isSelected = selectedCategoryIndex == index;
          return Padding(
            padding: const EdgeInsets.only(right: 15),
            child: GestureDetector(
              onTap: () {
                setState(() => selectedCategoryIndex = index);
                _fetchProperties(
                    type:
                        categories[index] == 'All' ? null : categories[index]);
              },
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color:
                          isSelected ? const Color(0xFFEBF2FF) : Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF2D68FF)
                            : Colors.grey.shade200,
                      ),
                    ),
                    child: Icon(categoryIcons[index],
                        color: isSelected
                            ? const Color(0xFF2D68FF)
                            : Colors.black54),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    categories[index],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
