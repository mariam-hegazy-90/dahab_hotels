import 'package:latlong2/latlong.dart';

/// A driving route between two points, built from the OSRM answer.
class RouteInfo {
  const RouteInfo({
    required this.points,
    required this.distanceMeters,
    required this.durationSeconds,
  });

  final List<LatLng> points;
  final double distanceMeters;
  final double durationSeconds;

  String get distanceLabel =>
      '${(distanceMeters / 1000).toStringAsFixed(1)} km';

  String get durationLabel => '${(durationSeconds / 60).round()} min';

  String get summary => '$distanceLabel - about $durationLabel';
}
