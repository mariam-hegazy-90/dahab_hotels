import 'package:dahab_hotels/models/hotel.dart';
import 'package:dahab_hotels/services/question_assistant.dart';
import 'package:flutter_test/flutter_test.dart';

Hotel hotel({
  required String name,
  String? price,
  String? address,
  String? type,
  List<String> amenities = const <String>[],
}) {
  return Hotel.fromJson(<String, dynamic>{
    'name': name,
    'price_range': price,
    'address': address,
    'type': type,
    'amenities': amenities,
  });
}

void main() {
  final hotels = <Hotel>[
    hotel(
      name: "Charlie's House",
      price: 'Dorm LE50 Double Room LE150',
      address: 'Lighthouse Rd',
      type: 'Camp',
      amenities: <String>['Near the beach', 'Garden'],
    ),
    hotel(
      name: 'Penguin Village',
      price: 'Double LE250',
      address: 'El Masbat',
      type: 'Hotel',
      amenities: <String>['Pool', 'Wi-Fi', 'Air conditioning'],
    ),
    hotel(
      name: 'Dahab Paradise',
      price: 'B&B double LE1,000',
      address: 'Mashraba',
      type: 'Hotel',
      amenities: <String>['Pool', 'Sea view', 'Restaurant', 'Breakfast'],
    ),
  ];

  test('a cheap place near the sea is understood and ranked first', () {
    final answer = askAssistant('عايزة مكان رخيص قريب من البحر', hotels);

    expect(answer.intent.priceTier, 'cheap');
    expect(answer.intent.services, contains('بحر'));
    expect(answer.intent.summary, contains('بحر'));
    expect(answer.matches, isNotEmpty);
    expect(answer.matches.first.hotel.name, "Charlie's House");
    expect(answer.matches.first.reason, contains('رخيص'));
  });

  test('an English question about a pool filters out places without one', () {
    final answer = askAssistant('cheap place with a pool', hotels);
    final names = answer.matches.map((match) => match.hotel.name).toList();

    expect(answer.intent.services, contains('مسبح'));
    expect(names, contains('Penguin Village'));
    expect(names, isNot(contains("Charlie's House")));
    expect(answer.matches.first.reason, contains('مسبح'));
  });

  test('a type and an area narrow the answer to one place', () {
    final answer = askAssistant('فندق في المشربة', hotels);

    expect(answer.intent.type, 'Hotel');
    expect(answer.intent.area, 'Mashraba');
    expect(answer.matches, hasLength(1));
    expect(answer.matches.single.hotel.name, 'Dahab Paradise');
    expect(answer.matches.single.reason, contains('Mashraba'));
  });

  test('expensive means the top of the price range', () {
    final answer = askAssistant('luxury', hotels);

    expect(answer.intent.priceTier, 'expensive');
    expect(answer.matches.single.hotel.name, 'Dahab Paradise');
  });

  test('a number she writes becomes a price limit', () {
    final answer = askAssistant('under 300', hotels);
    final names = answer.matches.map((match) => match.hotel.name).toList();

    expect(answer.intent.maxPrice, 300);
    expect(names, contains("Charlie's House"));
    expect(names, isNot(contains('Dahab Paradise')));
  });

  test('a question with nothing known is understood as nothing', () {
    final answer = askAssistant('مكان في المريخ', hotels);

    expect(answer.intent.isEmpty, isTrue);
    expect(answer.isEmpty, isTrue);
    expect(answer.intent.summary, isEmpty);
  });
}
