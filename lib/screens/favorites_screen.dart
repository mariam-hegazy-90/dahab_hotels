import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/hotel.dart';
import '../providers/api_providers.dart';
import '../providers/favorites_provider.dart';
import '../router/routes.dart';
import '../theme/app_theme.dart';
import '../widgets/hotel_photo.dart';
import '../widgets/state_views.dart';

/// The saved hotels, read from favoritesProvider.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);
    final catalog = ref.watch(catalogProvider);

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text('Your favourites', style: AppTextStyles.pageTitle),
          ),
          Expanded(
            child: catalog.when(
              loading: () => const LoadingView(),
              error: (error, stackTrace) => ErrorView(
                message: error.toString(),
                onRetry: () => ref.invalidate(catalogProvider),
              ),
              data: (result) {
                final saved = result.hotels
                    .where((hotel) => favorites.contains(hotel.name))
                    .toList();
                if (saved.isEmpty) {
                  return const EmptyView(
                    icon: Icons.favorite_border,
                    message:
                        'No favourites yet. Tap the heart on any hotel to save it here.',
                  );
                }
                return _buildGrid(context, saved);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(BuildContext context, List<Hotel> saved) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.78,
      ),
      itemCount: saved.length,
      itemBuilder: (context, index) {
        final hotel = saved[index];
        return InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => context.pushNamed(AppRoutes.detailsName, extra: hotel),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: HotelPhoto(
                  path: hotel.image,
                  height: double.infinity,
                  borderRadius: 16,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                hotel.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.chip,
              ),
            ],
          ),
        );
      },
    );
  }
}
