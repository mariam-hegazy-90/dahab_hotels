import 'package:dahab_hotels/models/hotel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Hotel.fromJson reads the fields the app uses', () {
    final hotel = Hotel.fromJson(<String, dynamic>{
      'name': 'Bedouin Lodge Hotel',
      'type': 'Hotel',
      'price_range': '300 - 600 EGP',
      'latitude': 28.5,
      'longitude': 34.5,
      'images': <String>['assets/images/1.jpg', 'assets/images/2.jpg'],
      'amenities': <String>['Breakfast', 'Wi-Fi'],
    });

    expect(hotel.name, 'Bedouin Lodge Hotel');
    expect(hotel.priceRange, '300 - 600 EGP');
    expect(hotel.image, 'assets/images/1.jpg');
    expect(hotel.hasLocation, isTrue);
    expect(hotel.amenities, hasLength(2));
  });

  test('a place with no photo and no pin still loads', () {
    final hotel = Hotel.fromJson(<String, dynamic>{'name': 'Camp'});

    expect(hotel.image, '');
    expect(hotel.hasLocation, isFalse);
    expect(hotel.amenities, isEmpty);
  });
}
