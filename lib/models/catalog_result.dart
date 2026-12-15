import 'hotel.dart';

/// What getCatalog() gives back: the list of places, and where that list
/// came from. When the live file could not be reached, [isSavedCopy] is true
/// and [message] says why, so the screens can tell the person the truth
/// instead of showing old data as if it were fresh.
class CatalogResult {
  const CatalogResult({
    required this.hotels,
    this.isSavedCopy = false,
    this.message,
  });

  final List<Hotel> hotels;
  final bool isSavedCopy;
  final String? message;
}
