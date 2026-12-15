import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/hotel.dart';
import '../models/photo_viewer_args.dart';
import '../router/routes.dart';
import '../services/link_launcher.dart';
import '../theme/app_theme.dart';
import '../widgets/favorite_button.dart';
import '../widgets/info_row.dart';
import '../widgets/photo_gallery.dart';
import '../widgets/section_title.dart';

/// Everything about one place: photos, price, services and contacts.
/// The hotel itself arrives through the router (state.extra).
class HotelDetailsScreen extends ConsumerWidget {
  const HotelDetailsScreen({super.key, required this.hotel});

  final Hotel hotel;

  void _openPhoto(BuildContext context, int index) {
    context.pushNamed(
      AppRoutes.photosName,
      extra: PhotoViewerArgs(
        images: hotel.images,
        initialIndex: index,
        title: hotel.name,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: PhotoGallery(
              images: hotel.images,
              onTapPhoto: (index) => _openPhoto(context, index),
              leading: _CircleIconButton(
                icon: Icons.arrow_back,
                tooltip: 'Back',
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go(AppRoutes.home);
                  }
                },
              ),
              trailing: FavoriteButton(
                hotelName: hotel.name,
                iconSize: 22,
                withWhiteCircle: true,
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              _buildSummary(),
              _buildBookButton(context),
              if (hotel.description != null) _buildDescription(),
              if (hotel.amenities.isNotEmpty) _buildAmenities(),
              _buildContact(context),
              const SizedBox(height: 16),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(hotel.name, style: AppTextStyles.pageTitle),
          if (hotel.priceRange != null) ...<Widget>[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.brandDeep,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                hotel.priceRange!,
                style: AppTextStyles.label.copyWith(color: AppColors.card),
              ),
            ),
          ],
          if (hotel.address != null) ...<Widget>[
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                const Icon(Icons.location_on_outlined, size: 18),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(hotel.address!, style: AppTextStyles.body),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// Opens the booking form with this hotel.
  Widget _buildBookButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: FilledButton.icon(
        onPressed: () => context.pushNamed(AppRoutes.bookingName, extra: hotel),
        icon: const Icon(Icons.event_available),
        label: const Text('Book this place'),
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildDescription() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(text: 'Details'),
          const SizedBox(height: 8),
          Text(hotel.description!, style: AppTextStyles.body),
        ],
      ),
    );
  }

  Widget _buildAmenities() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(text: 'Services and features'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: hotel.amenities
                .map((amenity) => Chip(label: Text(amenity)))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildContact(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(text: 'Contact'),
          const SizedBox(height: 8),
          if (hotel.phone != null)
            InfoRow(
              icon: Icons.phone_outlined,
              text: hotel.phone!,
              onTap: () => openExternalLink(
                context,
                'tel:${hotel.phone!.replaceAll(' ', '')}',
              ),
            ),
          if (hotel.email != null)
            InfoRow(
              icon: Icons.email_outlined,
              text: hotel.email!,
              onTap: () => openExternalLink(context, 'mailto:${hotel.email}'),
            ),
          if (hotel.website != null)
            InfoRow(
              icon: Icons.language,
              text: hotel.website!,
              onTap: () => openExternalLink(context, hotel.website!),
            ),
          if (hotel.hasLocation)
            InfoRow(
              icon: Icons.map_outlined,
              text:
                  '${hotel.latitude!.toStringAsFixed(4)}, ${hotel.longitude!.toStringAsFixed(4)}',
            ),
          if (hotel.approximateLocation)
            const Text(
              'Approximate pin, taken from the street address.',
              style: AppTextStyles.label,
            ),
          if (hotel.hasLocation) ...<Widget>[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => openExternalLink(
                context,
                'https://www.google.com/maps/search/?api=1&query=${hotel.latitude},${hotel.longitude}',
              ),
              icon: const Icon(Icons.map_outlined),
              label: const Text('View on map'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A round white button that floats over the gallery.
class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon,
              size: 22, color: AppColors.ink, semanticLabel: tooltip),
        ),
      ),
    );
  }
}
