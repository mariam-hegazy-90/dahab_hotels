import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/hotel.dart';
import '../providers/api_providers.dart';
import '../providers/auth_provider.dart';
import '../services/hotel_filters.dart';
import '../theme/app_theme.dart';
import '../widgets/assistant_card.dart';
import '../widgets/filter_chips.dart';
import '../widgets/hotel_card.dart';
import '../widgets/mini_hotel_card.dart';
import '../widgets/saved_copy_banner.dart';
import '../widgets/section_title.dart';
import '../widgets/state_views.dart';
import '../widgets/weather_card.dart';

/// The home tab: search, chips, top picks and the list of places.
/// It is stateful only for what the person types and taps;
/// the hotels themselves come from catalogProvider.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static const List<IconData> _categoryIcons = <IconData>[
    Icons.apps,
    Icons.thumb_up_alt_outlined,
    Icons.room_service_outlined,
  ];

  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  int _categoryIndex = 0;
  int _typeIndex = 0;
  String? _area;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasFilters =>
      _typeIndex != 0 ||
      _area != null ||
      _categoryIndex != 0 ||
      _query.trim().isNotEmpty;

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _categoryIndex = 0;
      _typeIndex = 0;
      _area = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider);

    return SafeArea(
      child: catalog.when(
        loading: () => const LoadingView(message: 'Loading hotels...'),
        error: (error, stackTrace) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(catalogProvider),
        ),
        data: (result) {
          if (result.hotels.isEmpty) {
            return EmptyView(
              icon: Icons.holiday_village,
              message: 'There are no places to show right now.',
              actionLabel: 'Try again',
              onAction: () => ref.invalidate(catalogProvider),
            );
          }
          return Column(
            children: <Widget>[
              if (result.isSavedCopy && result.message != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: SavedCopyBanner(
                    message: result.message!,
                    onRetry: () => ref.invalidate(catalogProvider),
                  ),
                ),
              Expanded(child: _buildList(result.hotels)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildList(List<Hotel> hotels) {
    final filtered = applyFilters(
      hotels: hotels,
      query: _query,
      category: categoryFilters[_categoryIndex],
      type: typeFilters[_typeIndex],
      area: _area,
    );
    final showExtras = _categoryIndex == 0 &&
        _query.trim().isEmpty &&
        _area == null &&
        _typeIndex == 0;

    return CustomScrollView(
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: _buildHeader(hotels, showExtras, filtered.length),
        ),
        if (filtered.isEmpty)
          SliverToBoxAdapter(child: _buildNoResults())
        else
          ..._buildHotelSlivers(filtered),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }

  Widget _buildHeader(List<Hotel> hotels, bool showExtras, int resultCount) {
    final picks = topPicks(hotels);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildTopBar(),
          const SizedBox(height: 4),
          Text(
            'Hello, ${ref.watch(authProvider).name ?? 'there'} 👋',
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: 2),
          const Text('Discover your\nperfect stay', style: AppTextStyles.hero),
          const SizedBox(height: 14),
          const WeatherCard(),
          const SizedBox(height: 12),
          const AssistantCard(),
          const SizedBox(height: 14),
          _buildSearchField(),
          const SizedBox(height: 12),
          FilterChips(
            labels: categoryFilters,
            selectedIndex: _categoryIndex,
            icons: _categoryIcons,
            onSelected: (index) => setState(() => _categoryIndex = index),
          ),
          const SizedBox(height: 8),
          FilterChips(
            labels: typeFilterLabels,
            selectedIndex: _typeIndex,
            selectedColor: AppColors.ink,
            onSelected: (index) => setState(() => _typeIndex = index),
          ),
          if (showExtras) ...<Widget>[
            const SizedBox(height: 20),
            const SectionTitle(text: 'Top picks'),
            const SizedBox(height: 10),
            SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: picks.length,
                itemBuilder: (context, index) => Padding(
                  padding: EdgeInsets.only(
                      right: index == picks.length - 1 ? 0 : 12),
                  child: MiniHotelCard(hotel: picks[index]),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const SectionTitle(text: 'Browse by area'),
            const SizedBox(height: 10),
            AreaChips(
              hotels: hotels,
              onSelected: (area) => setState(() => _area = area),
            ),
          ],
          if (_area != null) ...<Widget>[
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Chip(
                  label: Text(_area!),
                  onDeleted: () => setState(() => _area = null),
                  deleteIcon: const Icon(Icons.close, size: 16),
                ),
                const SizedBox(width: 8),
                Text('$resultCount places', style: AppTextStyles.caption),
              ],
            ),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(6),
          decoration: const BoxDecoration(
            color: AppColors.brand,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.holiday_village,
              color: AppColors.card, size: 18),
        ),
        const SizedBox(width: 8),
        const Text('Dahab Hotels', style: AppTextStyles.chip),
        const Spacer(),
        IconButton(
          icon: const Icon(Icons.notifications_none),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('No notifications yet')),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (value) => setState(() => _query = value),
      decoration: InputDecoration(
        hintText: 'Search a hotel by name',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _query.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
              ),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildNoResults() {
    return EmptyView(
      message: 'No hotels match these filters',
      actionLabel: _hasFilters ? 'Clear filters' : null,
      onAction: _hasFilters ? _clearFilters : null,
    );
  }

  /// With no type chosen the list is grouped by type, so each kind sits together.
  List<Widget> _buildHotelSlivers(List<Hotel> hotels) {
    if (_typeIndex != 0) {
      return <Widget>[
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => HotelCard(hotel: hotels[index]),
            childCount: hotels.length,
          ),
        ),
      ];
    }

    final groups = <String, List<Hotel>>{};
    for (final hotel in hotels) {
      groups.putIfAbsent(stayTypeOf(hotel), () => <Hotel>[]).add(hotel);
    }

    final slivers = <Widget>[];
    for (final type in stayTypes) {
      final list = groups[type];
      if (list == null || list.isEmpty) continue;
      slivers.add(
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: SectionTitle(text: sectionTitleFor(type, list.length)),
          ),
        ),
      );
      slivers.add(
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => HotelCard(hotel: list[index]),
            childCount: list.length,
          ),
        ),
      );
    }
    return slivers;
  }
}
