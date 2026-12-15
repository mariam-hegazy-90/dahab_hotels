import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// One photo from assets/images, with a grey box when the file is missing.
class HotelPhoto extends StatelessWidget {
  const HotelPhoto({
    super.key,
    required this.path,
    this.width = double.infinity,
    this.height = 190,
    this.borderRadius = 20,
    this.iconSize = 40,
  });

  final String path;
  final double width;
  final double height;
  final double borderRadius;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: path.isEmpty
          ? _buildFallback()
          : Image.asset(
              path,
              width: width,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => _buildFallback(),
            ),
    );
  }

  Widget _buildFallback() {
    return Container(
      width: width,
      height: height,
      color: AppColors.placeholder,
      child: Icon(Icons.image_not_supported,
          size: iconSize, color: AppColors.textMuted),
    );
  }
}
