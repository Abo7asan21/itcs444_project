import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/mock_coffee_data.dart';
import '../../models/cafe_branch.dart';
import '../../services/auth_service.dart';
import '../../services/cafe_repository.dart';
import '../../services/comparison_service.dart';
import '../../widgets/shimmer_loading_skeleton.dart';
import '../../widgets/user_avatar.dart';
import 'cafe_details_screen.dart';
import 'cafe_reviews_screen.dart';
import 'search_filter_sheet.dart';
import 'table_booking_screen.dart';

/// Standalone Customer Dashboard (can be used directly or inside CustomerMainShell).
class CustomerDashboard extends StatelessWidget {
  const CustomerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppTheme.primaryCaramel.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.explore_rounded,
                color: AppTheme.primaryCaramel,
                size: 20,
              ),
            ),
            const SizedBox(width: 8),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'RoastRadar',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                Text(
                  'Coffee Explorer Portal',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          if (AuthService().isDemoAccount)
            IconButton(
              tooltip: 'Switch to Owner Mode (Rubric Demo)',
              icon: const Icon(
                Icons.swap_horiz_rounded,
                color: AppTheme.primaryCaramel,
              ),
              onPressed: () {
                auth.switchRole();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Switched to Cafe Owner role!'),
                    backgroundColor: AppTheme.primaryCaramel,
                    duration: Duration(seconds: 1),
                  ),
                );
              },
            ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout_rounded, color: AppTheme.textMuted),
            onPressed: () {
              auth.logout();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Logged out successfully.'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
          ),
        ],
      ),
      body: const SafeArea(child: CustomerExploreView()),
    );
  }
}

/// The core explore feed with search bar, multi-parameter filter sheet,
/// neighborhood chips, and cafe comparison shortcuts.
class CustomerExploreView extends StatefulWidget {
  const CustomerExploreView({super.key});

  @override
  State<CustomerExploreView> createState() => _CustomerExploreViewState();
}

class _CustomerExploreViewState extends State<CustomerExploreView> {
  final ComparisonService _comparisonService = ComparisonService();
  final TextEditingController _searchController = TextEditingController();
  final List<String> _filterAreas = ['All', 'Seef', 'Adliya', 'Saar', 'Zallaq'];
  final List<String> _quickCategories = [
    'Best for Study',
    'Specialty V60',
    'Open Late',
  ];

  final List<IconData> _categoryIcons = [
    Icons.school_outlined,
    Icons.coffee_outlined,
    Icons.nightlight_round,
  ];
  bool _isLoading = true;
  Timer? _shimmerTimer;

  @override
  void initState() {
    super.initState();
    _searchController.text = _comparisonService.filterCriteria.searchQuery;
    _startShimmerTimer();
  }

  void _startShimmerTimer() {
    _shimmerTimer?.cancel();
    _shimmerTimer = Timer(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    });
  }

  Future<void> _handleRefresh() async {
    setState(() => _isLoading = true);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _shimmerTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    final user = auth.currentUser ?? MockCoffeeData.sampleCustomer;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _comparisonService,
      builder: (context, _) {
        return StreamBuilder<List<CafeBranch>>(
          stream: CafeRepository().getCafesStream(),
          initialData: MockCoffeeData.mockCafes,
          builder: (context, cafeSnap) {
            final allCafes = cafeSnap.data ?? MockCoffeeData.mockCafes;
            final criteria = _comparisonService.filterCriteria;
            final filteredCafes = _comparisonService.applyFilters(allCafes);
            final activeFiltersCount = criteria.activeRuleCount;

            return RefreshIndicator(
              color: AppTheme.primaryCaramel,
              onRefresh: _handleRefresh,
              child: ListView(
                padding: const EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 12,
                  bottom: 80,
                ),
                children: [
                  // Explorer Profile Header Card
                  _buildProfileBanner(context, user),
                  const SizedBox(height: 16),

                  // Smart Search & Filter Row
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: (query) =>
                              _comparisonService.updateSearchQuery(query),
                          style: TextStyle(
                            color: isDark
                                ? AppTheme.creamOatMilk
                                : AppTheme.darkRoast,
                            fontSize: 14,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Search cafes, areas, or brew styles...',
                            hintStyle: TextStyle(
                              color: isDark ? Colors.white38 : Colors.black38,
                              fontSize: 13,
                            ),
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: AppTheme.primaryCaramel,
                              size: 20,
                            ),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: Icon(
                                      Icons.clear,
                                      size: 16,
                                      color: isDark
                                          ? Colors.white54
                                          : AppTheme.textMuted,
                                    ),
                                    onPressed: () {
                                      _searchController.clear();
                                      _comparisonService.updateSearchQuery('');
                                    },
                                  )
                                : null,
                            filled: true,
                            fillColor: isDark
                                ? AppTheme.darkMocha
                                : Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: isDark
                                    ? Colors.white24
                                    : AppTheme.warmBorder,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: isDark
                                    ? Colors.white24
                                    : AppTheme.warmBorder,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppTheme.primaryCaramel,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Filter Button with Badge
                      Badge(
                        isLabelVisible: activeFiltersCount > 0,
                        label: Text(
                          '$activeFiltersCount',
                          style: const TextStyle(fontSize: 10),
                        ),
                        backgroundColor: AppTheme.primaryCaramel,
                        child: IconButton.filledTonal(
                          style: IconButton.styleFrom(
                            backgroundColor: activeFiltersCount > 0
                                ? AppTheme.primaryCaramel.withValues(
                                    alpha: 0.15,
                                  )
                                : (isDark ? AppTheme.darkMocha : Colors.white),
                            side: BorderSide(
                              color: isDark
                                  ? Colors.white24
                                  : AppTheme.warmBorder,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.all(12),
                          ),
                          icon: Icon(
                            Icons.tune_rounded,
                            color: activeFiltersCount > 0
                                ? AppTheme.primaryCaramel
                                : (isDark
                                      ? AppTheme.creamOatMilk
                                      : AppTheme.deepEspresso),
                          ),
                          onPressed: () => SearchFilterSheet.show(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Neighborhood Filter Chips
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _filterAreas.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final area = _filterAreas[index];
                        final isSelected =
                            criteria.neighborhood.toLowerCase() ==
                            area.toLowerCase();
                        return ChoiceChip(
                          label: Text(area),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) {
                              _comparisonService.updateFilterCriteria(
                                criteria.copyWith(neighborhood: area),
                              );
                            }
                          },
                          selectedColor: AppTheme.primaryCaramel,
                          backgroundColor: isDark
                              ? const Color(0xFF261B14)
                              : const Color(0xFFF5EFEA),
                          side: BorderSide(
                            color: isSelected
                                ? AppTheme.primaryCaramel
                                : (isDark ? Colors.white24 : Colors.black12),
                            width: 1.0,
                          ),
                          labelStyle: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : (isDark
                                      ? const Color(0xFFF9F6F0)
                                      : const Color(0xFF2B1704)),
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w500,
                            fontSize: 12,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Quick Category Chips
                  Text(
                    'Quick Categories',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _quickCategories.length,

                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 8),

                      itemBuilder: (context, index) {
                        final category = _quickCategories[index];

                        final isSelected = criteria.category == category;

                        return ChoiceChip(
                          avatar: Icon(
                            _categoryIcons[index],
                            size: 16,
                            color: isSelected
                                ? Colors.white
                                : AppTheme.primaryCaramel,
                          ),

                          label: Text(category),

                          selected: isSelected,

                          onSelected: (selected) {
                            _comparisonService.updateFilterCriteria(
                              criteria.copyWith(
                                category: selected ? category : '',
                              ),
                            );
                          },

                          selectedColor: AppTheme.primaryCaramel,

                          backgroundColor: isDark
                              ? const Color(0xFF261B14)
                              : const Color(0xFFF5EFEA),

                          side: BorderSide(
                            color: isSelected
                                ? AppTheme.primaryCaramel
                                : (isDark ? Colors.white24 : Colors.black12),
                            width: 1.0,
                          ),

                          labelStyle: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : (isDark
                                      ? const Color(0xFFF9F6F0)
                                      : const Color(0xFF2B1704)),
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w500,
                            fontSize: 12,
                          ),

                          showCheckmark: false,
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Active Filters Banner (if any filters applied)
                  if (activeFiltersCount > 0 ||
                      criteria.searchQuery.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.accentFroth,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppTheme.warmBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.filter_alt_outlined,
                            size: 16,
                            color: AppTheme.primaryCaramel,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Filtered by: ${activeFiltersCount > 0 ? "$activeFiltersCount parameters" : ""}${criteria.searchQuery.isNotEmpty ? " \"${criteria.searchQuery}\"" : ""}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.deepEspresso,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              _searchController.clear();
                              _comparisonService.resetFilterCriteria();
                            },
                            child: const Text(
                              'Clear',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryCaramel,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // Cafes Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Specialty Cafes in Bahrain',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        '${filteredCafes.length} Found',
                        style: const TextStyle(
                          color: AppTheme.primaryCaramel,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Cafe List, Shimmer Loading Skeleton, or Empty State
                  if (_isLoading)
                    const ShimmerCafeListSkeleton(itemCount: 2)
                  else if (filteredCafes.isEmpty)
                    _buildEmptyFilterState(context)
                  else
                    for (final cafe in filteredCafes) ...[
                      _buildCafeCard(context, cafe),
                      const SizedBox(height: 14),
                    ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyFilterState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      child: Column(
        children: [
          const Icon(
            Icons.coffee_maker_outlined,
            size: 48,
            color: AppTheme.textMuted,
          ),
          const SizedBox(height: 12),
          const Text(
            'No Cafes Match Your Filter Criteria',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.deepEspresso,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Try widening your max price limit or clearing the search query.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Reset All Filters'),
            onPressed: () {
              _searchController.clear();
              _comparisonService.resetFilterCriteria();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProfileBanner(BuildContext context, dynamic user) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.deepEspresso,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          UserAvatar(imageUrl: user.profileImageUrl, radius: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Preferred: ${user.preferredBrew} • ${user.preferredRoast} Roast',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 12,
                  ),
                ),
                Text(
                  'Bahrain Specialty Coffee Explorer',
                  style: TextStyle(
                    color: AppTheme.primaryCaramel.withValues(alpha: 0.9),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCafeCard(BuildContext context, CafeBranch cafe) {
    final theme = Theme.of(context);
    final isAlreadyComparing = _comparisonService.isCafeSelected(cafe.id);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Image & Badges (Hero transition to CafeDetailsScreen)
          Stack(
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CafeDetailsScreen(cafe: cafe),
                    ),
                  );
                },
                child: Hero(
                  tag: 'cafe_image_${cafe.id}',
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Image.network(
                      cafe.primaryImageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => Container(
                        color: AppTheme.accentFroth,
                        child: const Center(
                          child: Icon(
                            Icons.coffee,
                            size: 40,
                            color: AppTheme.primaryCaramel,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.deepEspresso.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: AppTheme.primaryCaramel,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        cafe.neighborhood,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Material(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CafeReviewsScreen(cafe: cafe),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: AppTheme.starGold,
                            size: 16,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            cafe.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              color: AppTheme.darkRoast,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppTheme.textMuted,
                            size: 14,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CafeDetailsScreen(cafe: cafe),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          cafe.name,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      // Quick Compare Action Button
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          backgroundColor: isAlreadyComparing
                              ? AppTheme.primaryCaramel.withValues(alpha: 0.12)
                              : Colors.transparent,
                          side: BorderSide(
                            color: isAlreadyComparing
                                ? AppTheme.primaryCaramel
                                : AppTheme.warmBorder,
                          ),
                        ),
                        icon: Icon(
                          isAlreadyComparing
                              ? Icons.check_rounded
                              : Icons.compare_arrows_rounded,
                          size: 14,
                          color: AppTheme.primaryCaramel,
                        ),
                        label: Text(
                          isAlreadyComparing ? 'Comparing' : 'Compare',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onPressed: () {
                          _comparisonService.addCafeAndNavigateToCompare(
                            cafe.id,
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Added "${cafe.name}" to comparison matrix!',
                              ),
                              backgroundColor: AppTheme.primaryCaramel,
                              duration: const Duration(seconds: 1),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    cafe.address,
                    style: theme.textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),

                  // Metrics Row
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.creamOatMilk,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildMetric(
                          Icons.wifi,
                          'Wi-Fi',
                          cafe.wifiSpeedTier.split(' ').first,
                          AppTheme.primaryCaramel,
                        ),
                        _buildMetric(
                          Icons.power,
                          'Outlets',
                          cafe.hasPowerOutlets ? 'Yes' : 'No',
                          cafe.hasPowerOutlets
                              ? AppTheme.successGreen
                              : AppTheme.textMuted,
                        ),
                        _buildMetric(
                          Icons.volume_down_rounded,
                          'Noise',
                          cafe.noiseLevel,
                          AppTheme.deepEspresso,
                        ),
                        _buildMetric(
                          Icons.event_seat_rounded,
                          'Seats',
                          '${cafe.seatingCapacity}',
                          AppTheme.deepEspresso,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Prices in BHD
                  Row(
                    children: [
                      Expanded(
                        child: _buildPriceBadge(
                          'Spanish Latte',
                          cafe.formattedSpanishLatte,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildPriceBadge('V60', cafe.formattedV60),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildPriceBadge(
                          'Espresso',
                          cafe.formattedEspresso,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Table Booking CTA Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      icon: const Icon(
                        Icons.table_restaurant_rounded,
                        size: 16,
                      ),
                      label: const Text('Book a Table'),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (ctx) => TableBookingScreen(cafe: cafe),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetric(IconData icon, String label, String value, Color color) {
    return Column(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 9, color: AppTheme.textMuted),
        ),
      ],
    );
  }

  Widget _buildPriceBadge(String label, String price) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.warmBorder),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 2),
          Text(
            price,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppTheme.deepEspresso,
            ),
          ),
        ],
      ),
    );
  }
}
