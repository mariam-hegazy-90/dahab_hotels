import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/favorites_provider.dart';
import '../theme/app_theme.dart';

/// The heart button. It reads and changes the favourites provider,
/// so no screen has to pass a callback around.
class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({
    super.key,
    required this.hotelName,
    this.iconSize = 22,
    this.withWhiteCircle = false,
  });

  final String hotelName;
  final double iconSize;
  final bool withWhiteCircle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);
    final isFavorite = favorites.contains(hotelName);

    final icon = Icon(
      isFavorite ? Icons.favorite : Icons.favorite_border,
      size: iconSize,
      color: isFavorite ? AppColors.favourite : AppColors.textMuted,
    );

    void toggle() => ref.read(favoritesProvider.notifier).toggle(hotelName);

    if (!withWhiteCircle) {
      return IconButton(
        onPressed: toggle,
        icon: icon,
        tooltip: isFavorite ? 'Remove from favourites' : 'Add to favourites',
      );
    }

    return Material(
      color: AppColors.card,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: toggle,
        child: Padding(padding: const EdgeInsets.all(6), child: icon),
      ),
    );
  }
}
