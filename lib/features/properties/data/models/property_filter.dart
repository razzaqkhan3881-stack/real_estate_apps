class PropertyFilter {
  final String type;
  final String bedrooms;
  final String bathrooms;
  final List<String> amenities;
  final double? minPrice;
  final double? maxPrice;

  PropertyFilter({
    required this.type,
    required this.bedrooms,
    required this.bathrooms,
    required this.amenities,
    this.minPrice,
    this.maxPrice,
  });
}
