class DbProperty {
  final String? id;
  final String agentId;
  final String title;
  final String description;
  final String propertyType;
  final String purpose;
  final double price;
  final int? bedrooms;
  final int? bathrooms;
  final int? areaSqft;
  final String city;
  final String location;
  final bool parking;
  final bool petFriendly;
  final bool wifi;
  final bool heating;
  final bool ac;
  final bool pool;
  final bool isActive;

  DbProperty({
    this.id,
    required this.agentId,
    required this.title,
    required this.description,
    required this.propertyType,
    required this.purpose,
    required this.price,
    this.bedrooms,
    this.bathrooms,
    this.areaSqft,
    required this.city,
    required this.location,
    this.parking = false,
    this.petFriendly = false,
    this.wifi = false,
    this.heating = false,
    this.ac = false,
    this.pool = false,
    this.isActive = true,
  });

  factory DbProperty.fromMap(Map<String, dynamic> map) {
    return DbProperty(
      id: map['id'] as String?,
      agentId: map['agent_id'] as String,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      propertyType: map['property_type'] as String? ?? '',
      purpose: map['purpose'] as String? ?? 'rent',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      bedrooms: map['bedrooms'] as int?,
      bathrooms: map['bathrooms'] as int?,
      areaSqft: map['area_sqft'] as int?,
      city: map['city'] as String? ?? '',
      location: map['location'] as String? ?? '',
      parking: map['parking'] as bool? ?? false,
      petFriendly: map['pet_friendly'] as bool? ?? false,
      wifi: map['wifi'] as bool? ?? false,
      heating: map['heating'] as bool? ?? false,
      ac: map['ac'] as bool? ?? false,
      pool: map['pool'] as bool? ?? false,
      isActive: map['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'agent_id': agentId,
      'title': title,
      'description': description,
      'property_type': propertyType,
      'purpose': purpose,
      'price': price,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'area_sqft': areaSqft,
      'city': city,
      'location': location,
      'parking': parking,
      'pet_friendly': petFriendly,
      'wifi': wifi,
      'heating': heating,
      'ac': ac,
      'pool': pool,
      'is_active': isActive,
    };
  }
}
