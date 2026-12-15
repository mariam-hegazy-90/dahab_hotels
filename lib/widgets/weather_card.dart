import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/api_providers.dart';
import '../theme/app_theme.dart';

/// A small card with the weather in Dahab right now.
class WeatherCard extends ConsumerWidget {
  const WeatherCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weather = ref.watch(weatherProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
      ),
      child: weather.when(
        loading: () => const Row(
          children: <Widget>[
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Checking the weather in Dahab...',
                style: AppTextStyles.caption,
              ),
            ),
          ],
        ),
        error: (error, stackTrace) => Row(
          children: <Widget>[
            const Icon(Icons.cloud_off, size: 20, color: AppColors.textMuted),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Weather is not available right now',
                style: AppTextStyles.caption,
              ),
            ),
            TextButton(
              onPressed: () => ref.invalidate(weatherProvider),
              child: const Text('Retry'),
            ),
          ],
        ),
        data: (data) => Row(
          children: <Widget>[
            Icon(_iconFor(data.code), size: 26, color: AppColors.brand),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '${data.temperature.round()} degrees in Dahab',
                    style: AppTextStyles.cardTitle,
                  ),
                  Text(
                    '${data.description} - wind ${data.windSpeed.round()} km/h',
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static IconData _iconFor(int code) {
    if (code == 0) return Icons.wb_sunny;
    if (code <= 3) return Icons.wb_cloudy;
    if (code == 45 || code == 48) return Icons.blur_on;
    if (code >= 51 && code <= 67) return Icons.grain;
    if (code >= 71 && code <= 77) return Icons.ac_unit;
    if (code >= 80 && code <= 82) return Icons.umbrella;
    if (code >= 95) return Icons.flash_on;
    return Icons.wb_cloudy;
  }
}
