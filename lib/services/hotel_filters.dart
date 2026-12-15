import '../models/hotel.dart';

/// All the search and sorting rules of the home screen live here,
/// so the screen only draws the result and holds no logic.

const List<String> stayTypes = <String>[
  'Hotel',
  'Camp',
  'Apartments',
  'Dive centre'
];

const List<String> categoryFilters = <String>[
  'All',
  'Recommended',
  'Most services'
];

/// The value used for filtering. null means "all types".
const List<String?> typeFilters = <String?>[
  null,
  'Hotel',
  'Camp',
  'Apartments',
  'Dive centre'
];

/// The label shown on the chip for each value above.
const List<String> typeFilterLabels = <String>[
  'All types',
  'Hotels',
  'Camps',
  'Apartments',
  'Dive centre',
];

/// The area of Dahab comes from the hotel's real street.
/// Each known area is matched against the address text.
const List<List<String>> _areaRules = <List<String>>[
  <String>['lighthouse', 'Lighthouse'],
  <String>['masbat', 'El Masbat'],
  <String>['mashraba', 'Mashraba'],
  <String>['peace', 'Peace'],
  <String>['fanar', 'El Fanar'],
  <String>['blue hole', 'Blue Hole'],
  <String>['assalah', 'Assalah'],
  <String>['eel garden', 'Eel Garden'],
  <String>['lagona', 'Lagona'],
  <String>['malal', 'El Malal'],
  <String>['melal', 'El Malal'],
  <String>['talat harb', 'Eel Garden'],
];

/// Is this place a hotel, a camp, apartments or a dive centre?
String stayTypeOf(Hotel hotel) {
  final declared = hotel.type;
  if (declared != null && declared.trim().isNotEmpty) return declared.trim();

  const Set<String> camps = <String>{
    "Charlie's House",
    'Sindbad Camp',
    'Alaska Camp and Hotel',
  };
  const Set<String> apartments = <String>{
    'Sea Stars Apartments',
    'Pearl of South Sinai',
  };
  const Set<String> diveCentres = <String>{'Dahab Divers'};

  if (camps.contains(hotel.name)) return 'Camp';
  if (apartments.contains(hotel.name)) return 'Apartments';
  if (diveCentres.contains(hotel.name)) return 'Dive centre';
  return 'Hotel';
}

/// The title above each group of cards, e.g. "Camps (3)".
String sectionTitleFor(String type, int count) {
  if (type == 'Camp') return 'Camps ($count)';
  if (type == 'Apartments') return 'Apartments ($count)';
  if (type == 'Dive centre') return 'Dive centre ($count)';
  return 'Hotels ($count)';
}

/// The area of Dahab this hotel sits in, or null when unknown.
String? areaOf(Hotel hotel) {
  final address = hotel.address;
  if (address == null) return null;
  final lower = address.toLowerCase();
  for (final rule in _areaRules) {
    if (lower.contains(rule[0])) return rule[1];
  }
  return null;
}

/// Every area that appears in the list, sorted.
List<String> areasIn(List<Hotel> hotels) {
  final found = <String>{};
  for (final hotel in hotels) {
    final area = areaOf(hotel);
    if (area != null) found.add(area);
  }
  final list = found.toList()..sort();
  return list;
}

/// How many places sit in one area.
int countInArea(List<Hotel> hotels, String area) {
  return hotels.where((hotel) => areaOf(hotel) == area).length;
}

/// The cheapest LE amount written in the price text,
/// e.g. "Dorm LE50 Single Room LE100" gives 50.
int? cheapestPrice(Hotel hotel) {
  final price = hotel.priceRange;
  if (price == null) return null;
  int? lowest;
  for (final match in RegExp(r'LE\s*([0-9,]+)').allMatches(price)) {
    final digits = (match.group(1) ?? '').replaceAll(',', '');
    final value = int.tryParse(digits);
    if (value == null || value <= 0) continue;
    if (lowest == null || value < lowest) lowest = value;
  }
  return lowest;
}

/// The price of a double room, so places are compared on the same room type.
int? doubleRoomPrice(Hotel hotel) {
  final price = hotel.priceRange;
  if (price == null) return null;
  final match =
      RegExp(r'double[^0-9]{0,30}LE\s*([0-9,]+)', caseSensitive: false)
          .firstMatch(price);
  if (match == null) return null;
  final digits = (match.group(1) ?? '').replaceAll(',', '');
  final value = int.tryParse(digits);
  if (value == null || value <= 0) return null;
  return value;
}

/// Services per pound: how much you get for the money. Higher is better.
double? valueScore(Hotel hotel) {
  final price = doubleRoomPrice(hotel) ?? cheapestPrice(hotel);
  final services = hotel.amenities.length;
  if (price == null || price <= 0 || services == 0) return null;
  return services / price;
}

/// The six places with the most services.
List<Hotel> topPicks(List<Hotel> hotels) {
  final sorted = <Hotel>[...hotels]
    ..sort((a, b) => b.amenities.length.compareTo(a.amenities.length));
  return sorted.take(6).toList();
}

/// Type, area and the search word narrow the list first,
/// then the chosen category sorts or trims what is left.
List<Hotel> applyFilters({
  required List<Hotel> hotels,
  required String query,
  required String category,
  required String? type,
  required String? area,
}) {
  var result = hotels;
  if (type != null) {
    result = result.where((hotel) => stayTypeOf(hotel) == type).toList();
  }
  if (area != null) {
    result = result.where((hotel) => areaOf(hotel) == area).toList();
  }
  final search = query.trim().toLowerCase();
  if (search.isNotEmpty) {
    result = result
        .where((hotel) => hotel.name.toLowerCase().contains(search))
        .toList();
  }
  return _applyCategory(result, category);
}

List<Hotel> _applyCategory(List<Hotel> hotels, String category) {
  if (category == 'Recommended') {
    final scored = hotels.where((hotel) => valueScore(hotel) != null).toList()
      ..sort((a, b) => valueScore(b)!.compareTo(valueScore(a)!));
    return scored.take(8).toList();
  }
  if (category == 'Most services') {
    final sorted = <Hotel>[...hotels]
      ..sort((a, b) => b.amenities.length.compareTo(a.amenities.length));
    return sorted.take(8).toList();
  }
  return hotels;
}
