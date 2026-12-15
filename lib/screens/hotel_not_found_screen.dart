import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/routes.dart';
import '../theme/app_theme.dart';

/// Shown if the details screen is opened without a hotel in state.extra.
class HotelNotFoundScreen extends StatelessWidget {
  const HotelNotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.holiday_village,
                  size: 48, color: AppColors.brand),
              const SizedBox(height: 12),
              const Text(
                'No hotel was chosen',
                textAlign: TextAlign.center,
                style: AppTextStyles.section,
              ),
              const SizedBox(height: 8),
              const Text(
                'Open a place from the home list first.',
                textAlign: TextAlign.center,
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go(AppRoutes.home),
                child: const Text('Back to the list'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
