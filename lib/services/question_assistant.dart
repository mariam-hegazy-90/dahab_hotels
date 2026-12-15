import '../models/hotel.dart';
import 'hotel_filters.dart';

/// One place that answers the question, with a short reason and a score.
class AssistantMatch {
  const AssistantMatch({
    required this.hotel,
    required this.reason,
    required this.score,
  });

  final Hotel hotel;
  final String reason;
  final int score;
}

/// What the parser understood from the sentence she typed.
class AssistantIntent {
  const AssistantIntent({
    this.priceTier,
    this.maxPrice,
    this.area,
    this.type,
    this.services = const <String>[],
    this.summary = '',
  });

  /// cheap, mid or expensive.
  final String? priceTier;

  /// A number of pounds she wrote herself, e.g. "under 300".
  final int? maxPrice;

  final String? area;

  /// Hotel, Camp, Apartments or Dive centre.
  final String? type;

  /// The service labels that were recognised, e.g. مسبح.
  final List<String> services;

  /// The same understanding, written for her.
  final String summary;

  bool get isEmpty =>
      priceTier == null &&
      maxPrice == null &&
      area == null &&
      type == null &&
      services.isEmpty;
}

/// The whole answer: what was understood, and the places that fit.
class AssistantAnswer {
  const AssistantAnswer({required this.intent, required this.matches});

  final AssistantIntent intent;
  final List<AssistantMatch> matches;

  bool get isEmpty => matches.isEmpty;
}

// ---------------------------------------------------------------------------
// The words the parser knows. Nothing here calls the internet: the question
// is matched against these lists, then the catalog is filtered and scored.
// ---------------------------------------------------------------------------

const List<String> _cheapWords = <String>[
  'cheap',
  'budget',
  'affordable',
  'رخيص',
  'رخيصة',
  'رخيصه',
  'ارخص',
  'أرخص',
  'مش غالي',
  'اقتصادي',
  'على قد الايد',
];

const List<String> _midWords = <String>[
  'mid',
  'medium',
  'average',
  'متوسط',
  'معقول'
];

const List<String> _expensiveWords = <String>[
  'luxury',
  'expensive',
  'فخم',
  'فخمة',
  'غالي',
  'غالية',
  'راقي',
  'ديلوكس',
];

/// area word in the sentence -> the area name the address matcher produces.
const Map<String, String> _areaWords = <String, String>{
  'masbat': 'El Masbat',
  'مصباط': 'El Masbat',
  'المسبط': 'El Masbat',
  'mashraba': 'Mashraba',
  'مشربة': 'Mashraba',
  'المشربة': 'Mashraba',
  'lighthouse': 'Lighthouse',
  'لايت هاوس': 'Lighthouse',
  'الفنار': 'El Fanar',
  'fanar': 'El Fanar',
  'assalah': 'Assalah',
  'عسلية': 'Assalah',
  'blue hole': 'Blue Hole',
  'بلو هول': 'Blue Hole',
  'lagona': 'Lagona',
  'لاجونا': 'Lagona',
  'eel garden': 'Eel Garden',
  'ايل جاردن': 'Eel Garden',
  'malal': 'El Malal',
  'مالل': 'El Malal',
};

/// type word in the sentence -> the value stayTypeOf() returns.
const Map<String, String> _typeWords = <String, String>{
  'فندق': 'Hotel',
  'hotel': 'Hotel',
  'كامب': 'Camp',
  'camp': 'Camp',
  'مخيم': 'Camp',
  'شقق': 'Apartments',
  'شقة': 'Apartments',
  'apartment': 'Apartments',
  'مركز غوص': 'Dive centre',
  'dive centre': 'Dive centre',
  'dive center': 'Dive centre',
  'دايف سنتر': 'Dive centre',
};

const Map<String, String> _typeLabels = <String, String>{
  'Hotel': 'فندق',
  'Camp': 'كامب',
  'Apartments': 'شقق',
  'Dive centre': 'مركز غوص',
};

/// A service: the label for her, the words she may type, and the words that
/// can appear inside an amenity name in the catalog.
class _ServiceRule {
  const _ServiceRule(this.label, this.questionWords, this.amenityWords);

  final String label;
  final List<String> questionWords;
  final List<String> amenityWords;
}

const List<_ServiceRule> _serviceRules = <_ServiceRule>[
  _ServiceRule('مسبح', <String>['مسبح', 'pool', 'swim'], <String>['pool']),
  _ServiceRule(
    'واي فاي',
    <String>['واي فاي', 'wifi', 'wi-fi', 'انترنت', 'إنترنت'],
    <String>['wi-fi', 'wifi'],
  ),
  _ServiceRule(
      'فطار', <String>['فطار', 'فطور', 'breakfast'], <String>['breakfast']),
  _ServiceRule(
    'بحر',
    <String>['بحر', 'شاطئ', 'الشاطئ', 'sea', 'beach'],
    <String>['sea', 'beach'],
  ),
  _ServiceRule('غوص', <String>['غوص', 'dive', 'diving'], <String>['div']),
  _ServiceRule(
    'تكييف',
    <String>['تكييف', 'مكيف', 'air condition', 'a/c'],
    <String>['air condition'],
  ),
];

/// Prices in the catalog run from LE 50 to LE 1450, so these two lines put a
/// place in one of three simple groups.
const int _cheapCeiling = 300;
const int _expensiveFloor = 600;

// ---------------------------------------------------------------------------

/// Reads the sentence, filters the catalog and returns the best matches.
AssistantAnswer askAssistant(String question, List<Hotel> hotels) {
  final text = question.toLowerCase();
  final intent = _readIntent(text);
  if (intent.isEmpty) {
    return AssistantAnswer(intent: intent, matches: const <AssistantMatch>[]);
  }

  final matches = <AssistantMatch>[];
  for (final hotel in hotels) {
    final amenities =
        hotel.amenities.map((amenity) => amenity.toLowerCase()).toList();
    final price = cheapestPrice(hotel);
    final reasons = <String>[];
    var score = 1;

    // 1. Type, area and price are filters: a place that fails them is out.
    if (intent.type != null && stayTypeOf(hotel) != intent.type) continue;
    if (intent.area != null && areaOf(hotel) != intent.area) continue;

    if (intent.priceTier != null) {
      if (price == null || _tierOf(price) != intent.priceTier) continue;
    }
    if (intent.maxPrice != null) {
      if (price == null || price > intent.maxPrice!) continue;
    }

    // 2. Services are filters too: every service she asked for must be there.
    final foundServices = <String>[];
    for (final rule in _serviceRules) {
      if (!intent.services.contains(rule.label)) continue;
      final hasService = amenities.any(
        (amenity) => rule.amenityWords.any((word) => amenity.contains(word)),
      );
      if (!hasService) break;
      foundServices.add(rule.label);
    }
    if (foundServices.length != intent.services.length) continue;

    // 3. Score what matched, and build the one line reason.
    if (intent.type != null) {
      score += 3;
      reasons.add(_typeLabels[intent.type] ?? intent.type!);
    }
    if (intent.area != null) {
      score += 3;
      reasons.add('في ${intent.area}');
    }
    if (intent.priceTier != null) {
      score += 2;
      reasons.add(_priceLabel(intent.priceTier!));
    }
    if (intent.maxPrice != null) {
      score += 2;
      reasons.add('أقل من ${intent.maxPrice} جنيه');
    }
    if (foundServices.isNotEmpty) {
      score += 3 * foundServices.length;
      reasons.add('وفيها ${foundServices.join(' و ')}');
    }
    if (hotel.amenities.length >= 4) {
      reasons.add('وفيها ${hotel.amenities.length} خدمة');
    }
    score += hotel.amenities.length;

    matches.add(
      AssistantMatch(
        hotel: hotel,
        reason: reasons.isEmpty ? 'مطابق لطلبك' : reasons.join(' · '),
        score: score,
      ),
    );
  }

  matches.sort((a, b) {
    final byScore = b.score.compareTo(a.score);
    if (byScore != 0) return byScore;
    return b.hotel.amenities.length.compareTo(a.hotel.amenities.length);
  });

  return AssistantAnswer(
    intent: intent,
    matches: matches.take(8).toList(),
  );
}

AssistantIntent _readIntent(String text) {
  String? priceTier;
  if (_containsAny(text, _cheapWords)) {
    priceTier = 'cheap';
  } else if (_containsAny(text, _expensiveWords)) {
    priceTier = 'expensive';
  } else if (_containsAny(text, _midWords)) {
    priceTier = 'mid';
  }

  // A number she wrote herself, e.g. "under 300" or "أقل من ٣٠٠"? Only the
  // digits of the keyboard are read, which is what people type in the app.
  int? maxPrice;
  for (final match in RegExp(r'[0-9]{2,5}').allMatches(text)) {
    final value = int.tryParse(match.group(0) ?? '');
    if (value != null && value >= 50) {
      maxPrice = value;
      break;
    }
  }

  String? area;
  for (final entry in _areaWords.entries) {
    if (text.contains(entry.key)) {
      area = entry.value;
      break;
    }
  }

  String? type;
  for (final entry in _typeWords.entries) {
    if (text.contains(entry.key)) {
      type = entry.value;
      break;
    }
  }

  final services = <String>[];
  for (final rule in _serviceRules) {
    if (_containsAny(text, rule.questionWords)) services.add(rule.label);
  }

  final parts = <String>[
    if (priceTier != null) _priceLabel(priceTier),
    if (maxPrice != null) 'أقل من $maxPrice جنيه',
    if (area != null) 'في $area',
    if (type != null) _typeLabels[type] ?? type,
    ...services,
  ];

  return AssistantIntent(
    priceTier: priceTier,
    maxPrice: maxPrice,
    area: area,
    type: type,
    services: services,
    summary: parts.join(' · '),
  );
}

String _tierOf(int price) {
  if (price <= _cheapCeiling) return 'cheap';
  if (price > _expensiveFloor) return 'expensive';
  return 'mid';
}

String _priceLabel(String tier) {
  if (tier == 'cheap') return 'رخيص';
  if (tier == 'expensive') return 'غالي شوية';
  return 'سعر متوسط';
}

bool _containsAny(String text, List<String> words) =>
    words.any((word) => text.contains(word));
