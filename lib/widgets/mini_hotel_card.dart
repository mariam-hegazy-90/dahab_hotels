import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/hotel.dart';
import '../router/routes.dart';
import '../theme/app_theme.dart';
import 'favorite_button.dart';
import 'hotel_photo.dart';

/// The small card used in the "Top picks" row.
class MiniHotelCard extends StatelessWidget {
  const MiniHotelCard({super.key, required this.hotel});

  final Hotel hotel;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 190,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => context.pushNamed(AppRoutes.detailsName, extra: hotel),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Stack(
              children: <Widget>[
                HotelPhoto(path: hotel.image, height: 140, borderRadius: 18),
                Positioned(
                  top: 6,
                  right: 6,
                  child: FavoriteButton(
                    hotelName: hotel.name,
                    iconSize: 16,
                    withWhiteCircle: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              hotel.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.chip,
            ),
            if (hotel.priceRange != null)
              Text(
                hotel.priceRange!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.price,
              ),
          ],
        ),
      ),
    );
  }
}
