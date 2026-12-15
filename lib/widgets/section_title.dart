import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A bold line above a group of cards, e.g. "Top picks".
class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: AppTextStyles.section);
  }
}
