/// One place in Dahab: a hotel, a camp, apartments or a dive centre.
/// The data comes from a JSON file, so this class knows how to read
/// one JSON object and turn it into a Hotel.
class Hotel {
  const Hotel({
    required this.name,
    this.description,
    this.address,
    this.phone,
    this.email,
    this.website,
    this.priceRange,
    this.latitude,
    this.longitude,
    this.images = const <String>[],
    this.amenities = const <String>[],
    this.type,
    this.approximateLocation = false,
  });

  factory Hotel.fromJson(Map<String, dynamic> json) {
    return Hotel(
      name: json['name'] as String? ?? 'Unknown place',
      description: json['description'] as String?,
      address: json['address'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      website: json['website'] as String?,
      priceRange: json['price_range'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      images: _stringList(json['images']),
      amenities: _stringList(json['amenities']),
      type: json['type'] as String?,
      approximateLocation: json['location_approximate'] == true,
    );
  }

  final String name;
  final String? description;
  final String? address;
  final String? phone;
  final String? email;
  final String? website;
  final String? priceRange;
  final double? latitude;
  final double? longitude;
  final List<String> images;
  final List<String> amenities;
  final String? type;
  final bool approximateLocation;

  /// The first photo, used for cards and map pins.
  String get image => images.isEmpty ? '' : images.first;

  /// True when the place has a pin we can draw on the map.
  bool get hasLocation => latitude != null && longitude != null;

  static List<String> _stringList(Object? value) {
    if (value is! List) return const <String>[];
    return value.whereType<String>().toList();
  }
}
