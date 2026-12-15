import 'dart:convert';

/// One booking the person saved inside the app.
/// There is no payment and no server: it is only a note kept on the phone.
class Booking {
  const Booking({
    required this.id,
    required this.hotelName,
    required this.arrival,
    required this.nights,
    required this.guests,
    required this.phone,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] as String? ?? '',
      hotelName: json['hotel_name'] as String? ?? '',
      arrival:
          DateTime.tryParse(json['arrival'] as String? ?? '') ?? DateTime.now(),
      nights: (json['nights'] as num?)?.toInt() ?? 1,
      guests: (json['guests'] as num?)?.toInt() ?? 1,
      phone: json['phone'] as String? ?? '',
    );
  }

  /// Reads one booking that was saved as text. Returns null when the text
  /// is broken, so one bad line can never crash the list.
  static Booking? fromStorage(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return Booking.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  final String id;
  final String hotelName;
  final DateTime arrival;
  final int nights;
  final int guests;
  final String phone;

  DateTime get departure => arrival.add(Duration(days: nights));

  String get arrivalLabel => formatDate(arrival);

  String get departureLabel => formatDate(departure);

  /// One line for the list, e.g. "20/12/2026 - 3 nights - 2 guests".
  String get summary =>
      '$arrivalLabel - $nights ${nights == 1 ? 'night' : 'nights'} - '
      '$guests ${guests == 1 ? 'guest' : 'guests'}';

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'hotel_name': hotelName,
        'arrival': arrival.toIso8601String(),
        'nights': nights,
        'guests': guests,
        'phone': phone,
      };

  String toStorage() => jsonEncode(toJson());
}

/// day/month/year, so the app does not need the intl package.
String formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';
