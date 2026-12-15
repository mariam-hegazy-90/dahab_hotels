import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/catalog_result.dart';
import '../models/weather.dart';
import '../services/api_service.dart';

/// One ApiService for the whole app.
final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

/// The 35 places of Dahab. FutureProvider because the answer arrives later:
/// it gives the screen loading, error and data in one value.
/// The value is a CatalogResult, because the screen must also know whether
/// it is reading the live list or the saved copy.
final catalogProvider = FutureProvider<CatalogResult>((ref) {
  return ref.watch(apiServiceProvider).getCatalog();
});

/// Today's weather in Dahab, a second FutureProvider.
final weatherProvider = FutureProvider<Weather>((ref) {
  return ref.watch(apiServiceProvider).getWeather();
});
