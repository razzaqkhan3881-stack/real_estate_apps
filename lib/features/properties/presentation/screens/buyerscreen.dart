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
  final _searchController = TextEditingController();

  int selectedCategoryIndex = 0;
  bool isLoadingUser = true;
  bool isLoadingProperties = true;
  bool isLoadingCategories = true;

  app.User? currentUser;

  List<Map<String, dynamic>> _allProperties = [];
  List<Map<String, dynamic>> _filteredProperties = [];
  List<Map<String, dynamic>> favoriteIds = [];
  List<Map<String, dynamic>> categories = [];

  static const Map<String, IconData> _iconMap = {
    'grid_view': Icons.grid_view_rounded,
    'apartment': Icons.apartment_rounded,
    'house': Icons.home_rounded,
    'villa': Icons.account_balance_rounded,
    'office': Icons.work_rounded,
    'land': Icons.landscape_rounded,
    'commercial': Icons.store_rounded,
    'warehouse': Icons.warehouse_rounded,
    'default': Icons.category_rounded,
  };

  @override
  void initState() {
    super.initState();
    _fetchUser();
    _fetchCategories();
    _fetchFavorites();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredProperties = List.from(_allProperties);
      } else {
        _filteredProperties = _allProperties.where((p) {
          final title = (p['title'] ?? '').toString().toLowerCase();
          final location = (p['location'] ?? p['city'] ?? p['address'] ?? '')
              .toString()
              .toLowerCase();
          final type = (p['property_type'] ?? '').toString().toLowerCase();
          return title.contains(query) ||
              location.contains(query) ||
              type.contains(query);
        }).toList();
      }
    });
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
      debugPrint('Error fetching user: $e');
      if (mounted) setState(() => isLoadingUser = false);
    }
  }

  Future<void> _fetchCategories() async {
    try {
      final res = await _supabase
          .from('properties')
          .select('property_type')
          .eq('is_active', true);

      if (mounted) {
        final types = (res as List)
            .map((e) => e['property_type']?.toString() ?? '')
            .where((t) => t.isNotEmpty)
            .toSet()
            .toList()
          ..sort();

        setState(() {
          categories = [
            {'label': 'All', 'icon': 'grid_view', 'type': null},
            ...types.map((t) => {
                  'label': t,
                  'icon': t.toLowerCase().replaceAll(' ', '_'),
                  'type': t,
                }),
          ];
          isLoadingCategories = false;
        });

        _fetchProperties();
      }
    } catch (e) {
      debugPrint('Error fetching categories: $e');
      if (mounted) {
        setState(() {
          categories = [
            {'label': 'All', 'icon': 'grid_view', 'type': null},
            {'label': 'Apartment', 'icon': 'apartment', 'type': 'Apartment'},
            {'label': 'House', 'icon': 'house', 'type': 'House'},
            {'label': 'Villa', 'icon': 'villa', 'type': 'Villa'},
            {'label': 'Office', 'icon': 'office', 'type': 'Office'},
          ];
          isLoadingCategories = false;
        });
        _fetchProperties();
      }
    }
  }

  Future<void> _fetchProperties({String? type}) async {
    if (mounted) setState(() => isLoadingProperties = true);
    try {
      var query = _supabase
          .from('properties')
          .select('*, property_images(image_url, is_primary)')
          .eq('is_active', true);

      if (type != null) {
        query = query.eq('property_type', type);
      }

      final res = await query.order('created_at', ascending: false).limit(20);

      if (mounted) {
        final fetched = List<Map<String, dynamic>>.from(res);
        setState(() {
          _allProperties = fetched;
          _onSearchChanged();
          isLoadingProperties = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching properties: $e');
      if (mounted) setState(() => isLoadingProperties = false);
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
    } catch (e) {
      debugPrint('Error fetching favorites: $e');
    }
  }

  bool _isFavorited(String propertyId) =>
      favoriteIds.any((f) => f['property_id'] == propertyId);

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
      debugPrint('Favorite toggle error: $e');
      if (mounted) {
        setState(() {
          if (alreadyFavorited) {
            favoriteIds.add({'property_id': propertyId});
          } else {
            favoriteIds.removeWhere((f) => f['property_id'] == propertyId);
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to update favorite. Please try again.'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  String _formatPrice(Map<String, dynamic> property) {
    final price = property['price'];
    if (price == null) return 'Price on request';
    final listingType =
        property['listing_type']?.toString().toLowerCase() ?? '';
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

  String _getPrimaryImage(Map<String, dynamic> property) {
    final images = property['property_images'] as List?;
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

  IconData _getIcon(String key) =>
      _iconMap[key.toLowerCase()] ?? _iconMap['default']!;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await Future.wait([
              _fetchUser(),
              _fetchCategories(),
              _fetchFavorites(),
            ]);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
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
                    Text(
                      _searchController.text.isEmpty
                          ? "Recommended Properties"
                          : '${_filteredProperties.length} result${_filteredProperties.length == 1 ? '' : 's'} found',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const AdvancedFiltersScreen()),
                      ),
                      child: const Text("See All",
                          style: TextStyle(color: Color(0xFF2D68FF))),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _buildPropertiesList(),
                const SizedBox(height: 25),
                const Text(
                  "Categories",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                _buildCategories(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPropertiesList() {
    if (isLoadingProperties) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_filteredProperties.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Icon(Icons.search_off, size: 40, color: Colors.grey),
              const SizedBox(height: 8),
              Text(
                _searchController.text.isNotEmpty
                    ? 'No results for "${_searchController.text}"'
                    : 'No properties found',
                style: const TextStyle(color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: _filteredProperties.map((property) {
        final id = property['id'] as String;
        final isFav = _isFavorited(id);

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
                title: property['title'] ?? 'Untitled Property',
                location: property['location'] ??
                    property['city'] ??
                    property['address'] ??
                    'Location not specified',
                price: _formatPrice(property),
                match: property['match_label']?.toString() ?? 'New',
                beds: '${property['bedrooms'] ?? 0}',
                baths: '${property['bathrooms'] ?? 0}',
                sqft: '${property['area_sqft'] ?? property['area'] ?? 0}',
                imgUrl: _getPrimaryImage(property),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: () => _toggleFavorite(id),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.12),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? Colors.red : Colors.grey,
                      size: 18,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Welcome back",
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 4),
            isLoadingUser
                ? const SizedBox(
                    width: 120,
                    height: 16,
                    child: LinearProgressIndicator(),
                  )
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
              key: ValueKey(currentUser?.avatarUrl),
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
      controller: _searchController,
      onSubmitted: (value) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AdvancedFiltersScreen(initialQuery: value),
          ),
        );
      },
      decoration: InputDecoration(
        hintText: "Search location, property...",
        prefixIcon: const Icon(Icons.search),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: _searchController,
          builder: (_, value, __) => value.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => _searchController.clear(),
                )
              : const SizedBox.shrink(),
        ),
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
    if (isLoadingCategories) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(categories.length, (index) {
          final isSelected = selectedCategoryIndex == index;
          final category = categories[index];
          final label = category['label'] as String;
          final iconKey = category['icon'] as String;
          final type = category['type'] as String?;

          return Padding(
            padding: const EdgeInsets.only(right: 15),
            child: GestureDetector(
              onTap: () {
                _searchController.clear();
                setState(() => selectedCategoryIndex = index);
                _fetchProperties(type: type);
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
                    child: Icon(
                      _getIcon(iconKey),
                      color:
                          isSelected ? const Color(0xFF2D68FF) : Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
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
