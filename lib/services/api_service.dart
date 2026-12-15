import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:latlong2/latlong.dart';

import '../models/catalog_result.dart';
import '../models/hotel.dart';
import '../models/route_info.dart';
import '../models/weather.dart';

/// A readable error for the user. The service throws this,
/// the screens only show its message.
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;

  /// Turns a DioException into a sentence a person can understand.
  static String messageFor(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return 'The server took too long to answer. Check your internet and try again.';
      case DioExceptionType.connectionError:
        return 'No internet connection. Turn on Wi-Fi or mobile data, then try again.';
      case DioExceptionType.badResponse:
        final code = error.response?.statusCode;
        if (code == 404) {
          return 'The data file was not found on the server (404).';
        }
        if (code != null && code >= 500) {
          return 'The server has a problem right now ($code). Try again in a moment.';
        }
        return 'The server refused the request (${code ?? 'no code'}).';
      case DioExceptionType.badCertificate:
        return 'The secure connection to the server failed.';
      case DioExceptionType.cancel:
        return 'The request was cancelled.';
      case DioExceptionType.unknown:
        return 'Something went wrong while loading. Check your internet and try again.';
    }
  }
}

/// Every network call of the app lives in this class.
/// No screen is allowed to talk to the internet by itself.
class ApiService {
  ApiService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
              ),
            );

  final Dio _dio;

  /// The hotels file, served by GitHub.
  /// Replace USERNAME with the GitHub account that holds the repository.
  static const String catalogUrl =
      'https://raw.githubusercontent.com/mariam-hegazy-90/dahab_hotels/main/dahab_hotels.json';

  /// The copy of the hotels file that ships inside the app. It is used only
  /// when the live file cannot be reached.
  static const String savedCatalogAsset = 'assets/dahab_hotels.json';

  static const String _weatherUrl = 'https://api.open-meteo.com/v1/forecast';
  static const String _routeUrl =
      'https://router.project-osrm.org/route/v1/driving';

  static const double dahabLatitude = 28.5091;
  static const double dahabLongitude = 34.5136;

  /// Loads the 35 places of Dahab.
  ///
  /// The live file is tried first. If it cannot be reached, the copy saved in
  /// assets/ is used, and the answer says so, so the screen can explain what
  /// happened. A real problem is never hidden.
  Future<CatalogResult> getCatalog() async {
    try {
      // GitHub sends this file as plain text, not as JSON, so the text is
      // downloaded first and decoded here. This also works on any other host.
      final response = await _dio.get<String>(
        catalogUrl,
        options: Options(responseType: ResponseType.plain),
      );
      final body = response.data;
      if (body == null || body.isEmpty) {
        throw const ApiException('The hotels file on the server is empty.');
      }
      return CatalogResult(hotels: _readHotels(body));
    } on DioException catch (error) {
      return _readSavedCopy(ApiException.messageFor(error));
    } on ApiException catch (error) {
      return _readSavedCopy(error.message);
    } on FormatException {
      return _readSavedCopy('The hotels file on the server could not be read.');
    }
  }

  /// Turns the text of the hotels file into a list of places.
  List<Hotel> _readHotels(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! List) {
      throw const ApiException('The hotels file has an unexpected shape.');
    }
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(Hotel.fromJson)
        .toList();
  }

  /// The copy that was put in assets/. The reason the live file failed is kept
  /// in the message, so the banner never says "no connection" when the real
  /// problem was something else.
  Future<CatalogResult> _readSavedCopy(String reason) async {
    try {
      final body = await rootBundle.loadString(savedCatalogAsset);
      return CatalogResult(
        hotels: _readHotels(body),
        isSavedCopy: true,
        message: '$reason Showing the saved copy of the list.',
      );
    } catch (_) {
      throw ApiException(
        '$reason The saved copy inside the app could not be read either.',
      );
    }
  }

  /// Today's weather in Dahab. Open-Meteo is free and needs no key.
  Future<Weather> getWeather() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        _weatherUrl,
        queryParameters: <String, dynamic>{
          'latitude': dahabLatitude,
          'longitude': dahabLongitude,
          'current': 'temperature_2m,weather_code,wind_speed_10m',
          'timezone': 'Africa/Cairo',
        },
      );
      final data = response.data;
      if (data == null) {
        throw const ApiException('The weather service sent an empty answer.');
      }
      return Weather.fromJson(data);
    } on DioException catch (error) {
      throw ApiException(ApiException.messageFor(error));
    }
  }

  /// A driving route from one point to another, using the OSRM service.
  Future<RouteInfo> getRoute({
    required double fromLatitude,
    required double fromLongitude,
    required double toLatitude,
    required double toLongitude,
  }) async {
    final url =
        '$_routeUrl/$fromLongitude,$fromLatitude;$toLongitude,$toLatitude';
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        url,
        queryParameters: <String, dynamic>{
          'overview': 'full',
          'geometries': 'geojson',
        },
      );
      final data = response.data;
      final routes = data?['routes'];
      if (routes is! List || routes.isEmpty) {
        throw const ApiException('No route to this place was found.');
      }
      final first = routes.first as Map<String, dynamic>;
      final geometry =
          first['geometry'] as Map<String, dynamic>? ?? <String, dynamic>{};
      final coordinates = geometry['coordinates'];
      final points = <LatLng>[];
      if (coordinates is List) {
        for (final coordinate in coordinates) {
          if (coordinate is! List || coordinate.length < 2) continue;
          final longitude = (coordinate[0] as num).toDouble();
          final latitude = (coordinate[1] as num).toDouble();
          points.add(LatLng(latitude, longitude));
        }
      }
      return RouteInfo(
        points: points,
        distanceMeters: (first['distance'] as num?)?.toDouble() ?? 0,
        durationSeconds: (first['duration'] as num?)?.toDouble() ?? 0,
      );
    } on DioException catch (error) {
      throw ApiException(ApiException.messageFor(error));
    }
  }
}
