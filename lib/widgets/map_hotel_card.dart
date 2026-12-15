import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/hotel.dart';
import '../router/routes.dart';
import '../theme/app_theme.dart';
import 'hotel_photo.dart';

/// The card that appears at the bottom of the map when a pin is tapped.
class MapHotelCard extends StatelessWidget {
  const MapHotelCard({
    super.key,
    required this.hotel,
    required this.onDirections,
    required this.onClose,
    this.routeSummary,
  });

  final Hotel hotel;
  final String? routeSummary;
  final VoidCallback onDirections;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.pushNamed(AppRoutes.detailsName, extra: hotel),
        child: Row(
          children: <Widget>[
            HotelPhoto(
                path: hotel.image, width: 110, height: 110, borderRadius: 0),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      hotel.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.cardTitle,
                    ),
                    if (hotel.address != null) ...<Widget>[
                      const SizedBox(height: 4),
                      Text(
                        hotel.address!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption,
                      ),
                    ],
                    if (hotel.priceRange != null) ...<Widget>[
                      const SizedBox(height: 6),
                      Text(
                        hotel.priceRange!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.price,
                      ),
                    ],
                    if (routeSummary != null) ...<Widget>[
                      const SizedBox(height: 6),
                      Row(
                        children: <Widget>[
                          const Icon(Icons.route,
                              size: 14, color: AppColors.mapBlue),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              routeSummary!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.label.copyWith(
                                color: AppColors.mapBlue,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.directions, size: 20),
              color: AppColors.mapBlue,
              tooltip: 'Directions',
              onPressed: onDirections,
            ),
            IconButton(
              icon: const Icon(Icons.close, size: 18),
              onPressed: onClose,
            ),
          ],
        ),
      ),
    );
  }
}
