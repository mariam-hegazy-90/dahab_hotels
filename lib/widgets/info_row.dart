import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// One contact line on the details screen, e.g. the phone number.
class InfoRow extends StatelessWidget {
  const InfoRow(
      {super.key, required this.icon, required this.text, this.onTap});

  final IconData icon;
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 18, color: AppColors.ink),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: AppTextStyles.body)),
          if (onTap != null)
            const Icon(Icons.open_in_new, size: 16, color: AppColors.textMuted),
        ],
      ),
    );

    if (onTap == null) return row;
    return InkWell(onTap: onTap, child: row);
  }
}
