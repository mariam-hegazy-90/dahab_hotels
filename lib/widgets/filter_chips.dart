import 'package:flutter/material.dart';

import '../models/hotel.dart';
import '../services/hotel_filters.dart';
import '../theme/app_theme.dart';

/// One row of chips where only one chip can be chosen, e.g. the categories.
class FilterChips extends StatelessWidget {
  const FilterChips({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
    this.selectedColor = AppColors.brand,
    this.icons,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Color selectedColor;
  final List<IconData>? icons;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: labels.length,
        itemBuilder: (context, index) {
          final selected = index == selectedIndex;
          final icon = icons == null ? null : icons![index];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              avatar: icon == null
                  ? null
                  : Icon(icon,
                      size: 18,
                      color: selected ? AppColors.card : AppColors.brand),
              label: Text(labels[index]),
              labelStyle: AppTextStyles.chip.copyWith(
                color: selected ? AppColors.card : AppColors.ink,
              ),
              selected: selected,
              showCheckmark: false,
              selectedColor: selectedColor,
              backgroundColor: AppColors.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
                side: const BorderSide(color: AppColors.placeholder),
              ),
              onSelected: (_) => onSelected(index),
            ),
          );
        },
      ),
    );
  }
}

/// The "Browse by area" row, with the number of places in each area.
class AreaChips extends StatelessWidget {
  const AreaChips({
    super.key,
    required this.hotels,
    required this.onSelected,
  });

  final List<Hotel> hotels;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final areas = areasIn(hotels);
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: areas.length,
        itemBuilder: (context, index) {
          final area = areas[index];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ActionChip(
              label: Text('$area (${countInArea(hotels, area)})'),
              labelStyle: AppTextStyles.chip,
              backgroundColor: AppColors.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
                side: const BorderSide(color: AppColors.placeholder),
              ),
              onPressed: () => onSelected(area),
            ),
          );
        },
      ),
    );
  }
}
