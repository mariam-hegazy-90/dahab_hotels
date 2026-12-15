import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../models/catalog_result.dart';
import '../models/hotel.dart';
import '../providers/api_providers.dart';
import '../services/api_service.dart';
import '../services/link_launcher.dart';
import '../theme/app_theme.dart';
import '../widgets/map_hotel_card.dart';
import '../widgets/saved_copy_banner.dart';
import '../widgets/state_views.dart';

/// The map tab: a photo pin for every place, the person's own location,
/// and a driving route from the OSRM service.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final MapController _mapController = MapController();
  Hotel? _selected;
  LatLng? _myLocation;
  bool _locating = false;
  String? _routeSummary;
  List<LatLng> _route = const <LatLng>[];

  @override
  void initState() {
    super.initState();
    _locate();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider);

    return Scaffold(
      body: catalog.when(
        loading: () => const LoadingView(message: 'Loading the map...'),
        error: (error, stackTrace) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(catalogProvider),
        ),
        data: (result) => _buildMap(result),
      ),
    );
  }

  Widget _buildMap(CatalogResult result) {
    final located = result.hotels.where((hotel) => hotel.hasLocation).toList();

    return Stack(
      children: <Widget>[
        FlutterMap(
          mapController: _mapController,
          options: const MapOptions(
            initialCenter: LatLng(28.5091, 34.5136),
            initialZoom: 12.5,
          ),
          children: <Widget>[
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.dahab_hotels',
            ),
            if (_route.isNotEmpty)
              PolylineLayer(
                polylines: <Polyline>[
                  Polyline(
                    points: _route,
                    strokeWidth: 6,
                    color: AppColors.brand,
                  ),
                ],
              ),
            MarkerLayer(
              markers: <Marker>[
                ...located.map((hotel) {
                  final selected = _selected?.name == hotel.name;
                  final size = selected ? 62.0 : 46.0;
                  return Marker(
                    point: LatLng(hotel.latitude!, hotel.longitude!),
                    width: size,
                    height: size,
                    child: _buildPin(hotel, size, selected),
                  );
                }),
                if (_myLocation != null)
                  Marker(
                    point: _myLocation!,
                    width: 26,
                    height: 26,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.mapBlue,
                        border: Border.all(color: AppColors.card, width: 4),
                        boxShadow: const <BoxShadow>[
                          BoxShadow(color: AppColors.shadow, blurRadius: 8),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (result.isSavedCopy && result.message != null) ...<Widget>[
                    SavedCopyBanner(
                      message: result.message!,
                      onRetry: () => ref.invalidate(catalogProvider),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: const <BoxShadow>[
                        BoxShadow(
                          color: AppColors.shadow,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: <Widget>[
                        const Icon(Icons.map_outlined,
                            size: 18, color: AppColors.brand),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${located.length} hotels on the map',
                            style: AppTextStyles.chip,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          right: 12,
          bottom: _selected != null ? 180 : 12,
          child: FloatingActionButton.small(
            heroTag: 'my_location',
            backgroundColor: AppColors.card,
            onPressed: _locate,
            child: _locating
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location, color: AppColors.mapBlue),
          ),
        ),
        if (_selected != null)
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: MapHotelCard(
              hotel: _selected!,
              routeSummary: _routeSummary,
              onDirections: () => _openDirections(_selected!),
              onClose: () => setState(() {
                _selected = null;
                _route = const <LatLng>[];
                _routeSummary = null;
              }),
            ),
          ),
      ],
    );
  }

  Widget _buildPin(Hotel hotel, double size, bool selected) {
    final borderColor = selected
        ? AppColors.favourite
        : hotel.approximateLocation
            ? AppColors.approximatePin
            : AppColors.card;

    return GestureDetector(
      onTap: () => _selectHotel(hotel),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: borderColor, width: selected ? 4 : 3),
          boxShadow: const <BoxShadow>[
            BoxShadow(
                color: AppColors.shadow, blurRadius: 6, offset: Offset(0, 2)),
          ],
        ),
        child: ClipOval(
          child: hotel.image.isEmpty
              ? _buildPinFallback(size)
              : Image.asset(
                  hotel.image,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      _buildPinFallback(size),
                ),
        ),
      ),
    );
  }

  Widget _buildPinFallback(double size) {
    return Container(
      color: AppColors.brand,
      child: Icon(Icons.hotel, color: AppColors.card, size: size * 0.5),
    );
  }

  Future<void> _locate() async {
    if (_locating) return;
    setState(() => _locating = true);

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!mounted) return;
        setState(() => _locating = false);
        _showMessage('Turn on location to see the route');
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        setState(() => _locating = false);
        _showMessage('Location permission is needed to draw the route');
        return;
      }

      final position = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      setState(() {
        _myLocation = LatLng(position.latitude, position.longitude);
        _locating = false;
      });
      _mapController.move(_myLocation!, 13.5);

      final selected = _selected;
      if (selected != null) await _routeTo(selected);
    } catch (_) {
      if (!mounted) return;
      setState(() => _locating = false);
      _showMessage('Could not get your location');
    }
  }

  Future<void> _routeTo(Hotel hotel) async {
    final myLocation = _myLocation;
    if (myLocation == null) {
      await _locate();
      return;
    }
    if (!hotel.hasLocation) return;

    setState(() {
      _route = const <LatLng>[];
      _routeSummary = 'Getting the route...';
    });

    try {
      final route = await ref.read(apiServiceProvider).getRoute(
            fromLatitude: myLocation.latitude,
            fromLongitude: myLocation.longitude,
            toLatitude: hotel.latitude!,
            toLongitude: hotel.longitude!,
          );
      if (!mounted) return;
      setState(() {
        _route = route.points;
        _routeSummary = route.summary;
      });
      if (route.points.isNotEmpty) {
        _mapController.fitCamera(
          CameraFit.coordinates(
            coordinates: <LatLng>[
              myLocation,
              LatLng(hotel.latitude!, hotel.longitude!),
            ],
            padding: const EdgeInsets.fromLTRB(60, 120, 60, 240),
          ),
        );
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _route = const <LatLng>[];
        _routeSummary = null;
      });
      _showMessage(error.message);
    }
  }

  void _openDirections(Hotel hotel) {
    if (!hotel.hasLocation) return;
    openExternalLink(
      context,
      'https://www.google.com/maps/dir/?api=1'
      '&destination=${hotel.latitude},${hotel.longitude}&travelmode=driving',
    );
  }

  void _selectHotel(Hotel hotel) {
    setState(() => _selected = hotel);
    _routeTo(hotel);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
