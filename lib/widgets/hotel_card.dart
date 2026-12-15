import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/hotel.dart';
import '../router/routes.dart';
import '../theme/app_theme.dart';
import 'favorite_button.dart';
import 'hotel_photo.dart';

/// The big card used in the home list.
class HotelCard extends StatelessWidget {
  const HotelCard({super.key, required this.hotel});

  final Hotel hotel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => context.pushNamed(AppRoutes.detailsName, extra: hotel),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _buildPhoto(),
            const SizedBox(height: 10),
            _buildNameRow(),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoto() {
    return Stack(
      children: <Widget>[
        HotelPhoto(path: hotel.image),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[Colors.transparent, AppColors.scrim],
              ),
            ),
          ),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: FavoriteButton(hotelName: hotel.name, withWhiteCircle: true),
        ),
        if (hotel.priceRange != null)
          Positioned(
            left: 12,
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(hotel.priceRange!, style: AppTextStyles.price),
            ),
          ),
      ],
    );
  }

  Widget _buildNameRow() {
    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(hotel.name, style: AppTextStyles.cardTitle),
              if (hotel.address != null) ...<Widget>[
                const SizedBox(height: 2),
                Row(
                  children: <Widget>[
                    const Icon(Icons.location_on_outlined,
                        size: 14, color: AppColors.textMuted),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        hotel.address!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const Icon(Icons.chevron_right, color: AppColors.textMuted),
      ],
    );
  }
}
