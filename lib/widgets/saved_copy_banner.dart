import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A slim bar that says the list on screen is the copy saved inside the app,
/// what went wrong with the live copy, and offers to try the network again.
class SavedCopyBanner extends StatelessWidget {
  const SavedCopyBanner({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      decoration: BoxDecoration(
        color: AppColors.savedCopyBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.cloud_off, size: 18, color: AppColors.savedCopyInk),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style:
                  AppTextStyles.label.copyWith(color: AppColors.savedCopyInk),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style:
                TextButton.styleFrom(foregroundColor: AppColors.savedCopyInk),
            child: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}
