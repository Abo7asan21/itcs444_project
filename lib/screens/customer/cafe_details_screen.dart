import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_theme.dart';
import '../../models/cafe_branch.dart';
import '../../models/cafe_menu_item.dart';
import '../../services/cafe_repository.dart';
import '../../services/comparison_service.dart';
import '../../services/financial_and_review_service.dart';
import '../../services/order_service.dart';
import 'cafe_reviews_screen.dart';
import 'cart_screen.dart';
import 'item_details_screen.dart';
import 'table_booking_screen.dart';

class CafeDetailsScreen extends StatefulWidget {
  final CafeBranch cafe;

  const CafeDetailsScreen({
    super.key,
    required this.cafe,
  });

  @override
  State<CafeDetailsScreen> createState() => _CafeDetailsScreenState();
}

class _CafeDetailsScreenState extends State<CafeDetailsScreen> {
  static const List<String> _menuCategories = [
    'All',
    'Pour-Over (V60)',
    'Espresso Bar',
    'Signature Drinks',
    'Pastries',
  ];

  String _selectedCategory = 'All';
  bool _isBookmarked = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final reviewService = FinancialAndReviewService();

    return StreamBuilder<CafeBranch?>(
      stream: CafeRepository().getCafeStream(widget.cafe.id),
      initialData: widget.cafe,
      builder: (context, snapshot) {
        final cafe = snapshot.data ?? widget.cafe;
        final filteredMenu = _selectedCategory == 'All'
            ? cafe.menu
            : cafe.menu.where((item) => item.category == _selectedCategory).toList();

        return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Hero Image Header with Overlay Controls & Floating Badges
            _buildHeroHeader(context, cafe, reviewService),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 2. Roastery Story & Quick Info
                  Text(
                    cafe.name,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Address + Copy / Directions Chip
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 16, color: AppTheme.primaryCaramel),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          cafe.address,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ActionChip(
                        avatar: const Icon(Icons.copy_rounded, size: 14, color: AppTheme.primaryCaramel),
                        label: const Text('Copy', style: TextStyle(fontSize: 11)),
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: cafe.address));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Cafe address copied to clipboard!'),
                              duration: Duration(seconds: 1),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Operating Hours & Seating Capacity Badges
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildInfoPill(
                        context,
                        icon: Icons.access_time_rounded,
                        label: cafe.openingHours,
                        isDark: isDark,
                      ),
                      _buildInfoPill(
                        context,
                        icon: Icons.event_seat_rounded,
                        label: '${cafe.seatingCapacity} Seats Available',
                        isDark: isDark,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // 3. Work & Study Environment Matrix
                  Text(
                    'Work & Study Environment',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildEnvironmentMatrix(context, cafe, isDark),
                  const SizedBox(height: 22),

                  // 4. Interactive Specialty Coffee Menu Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Specialty Coffee Menu',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        '${filteredMenu.length} Items',
                        style: const TextStyle(
                          color: AppTheme.primaryCaramel,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Category Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _menuCategories.map((category) {
                        final isSelected = _selectedCategory == category;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(category),
                            selected: isSelected,
                            selectedColor: AppTheme.primaryCaramel,
                            backgroundColor: isDark ? const Color(0xFF261B14) : const Color(0xFFF5EFEA),
                            side: BorderSide(
                              color: isSelected
                                  ? AppTheme.primaryCaramel
                                  : (isDark ? Colors.white24 : Colors.black12),
                              width: 1.0,
                            ),
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : (isDark ? const Color(0xFFF9F6F0) : const Color(0xFF2B1704)),
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                              fontSize: 12,
                            ),
                            onSelected: (selected) {
                              if (selected) setState(() => _selectedCategory = category);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (filteredMenu.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark ? AppTheme.darkMocha : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: isDark ? AppTheme.mochaBorder : AppTheme.warmBorder),
                      ),
                      child: const Center(
                        child: Text('No items in this category yet.'),
                      ),
                    )
                  else
                    for (final item in filteredMenu) ...[
                      _buildMenuItemCard(context, cafe, item, isDark),
                      const SizedBox(height: 12),
                    ],
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomActionDock(context, cafe, isDark),
        );
      },
    );
  }

  Widget _buildHeroHeader(
    BuildContext context,
    CafeBranch cafe,
    FinancialAndReviewService reviewService,
  ) {
    return ListenableBuilder(
      listenable: reviewService,
      builder: (context, _) {
        final summary = reviewService.getCafeRatingSummary(cafe.id);

        return Stack(
          children: [
            Hero(
              tag: 'cafe_image_${cafe.id}',
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: Image.network(
                  cafe.primaryImageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, error, stack) => Container(
                    color: AppTheme.accentFroth,
                    child: const Center(
                      child: Icon(Icons.coffee, size: 48, color: AppTheme.primaryCaramel),
                    ),
                  ),
                ),
              ),
            ),
            // Subtle top gradient for icon legibility
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 90,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.55),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            // Top Overlay Buttons (Back, Bookmark, Share)
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              left: 12,
              right: 12,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildOverlayCircleButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'Back',
                    onPressed: () => Navigator.pop(context),
                  ),
                  Row(
                    children: [
                      _buildOverlayCircleButton(
                        icon: _isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                        tooltip: 'Bookmark Cafe',
                        iconColor: _isBookmarked ? AppTheme.primaryCaramel : Colors.white,
                        onPressed: () {
                          setState(() => _isBookmarked = !_isBookmarked);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                _isBookmarked
                                    ? 'Saved "${cafe.name}" to your favorites!'
                                    : 'Removed "${cafe.name}" from favorites.',
                              ),
                              duration: const Duration(seconds: 1),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                      _buildOverlayCircleButton(
                        icon: Icons.share_rounded,
                        tooltip: 'Share Cafe',
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(
                              text:
                                  'Check out ${cafe.name} in ${cafe.neighborhood} on RoastRadar Bahrain! '
                                  'Wi-Fi: ${cafe.wifiSpeedTier} • Spanish Latte: ${cafe.formattedSpanishLatte} '
                                  '• Rating: ${cafe.rating.toStringAsFixed(1)}/5',
                            ),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Copied "${cafe.name}" details to clipboard!'),
                              duration: const Duration(seconds: 1),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                      ListenableBuilder(
                        listenable: OrderService(),
                        builder: (context, _) {
                          final cartCount = OrderService().cartCount;
                          return Material(
                            color: Colors.black.withValues(alpha: 0.48),
                            shape: const CircleBorder(),
                            child: IconButton(
                              tooltip: 'View Cart',
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const CartScreen()),
                                );
                              },
                              icon: Badge(
                                isLabelVisible: cartCount > 0,
                                label: Text('$cartCount', style: const TextStyle(fontSize: 10)),
                                backgroundColor: AppTheme.primaryCaramel,
                                child: const Icon(
                                  Icons.shopping_bag_outlined,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Floating Bottom Header Badges (Neighborhood + Rating)
            Positioned(
              bottom: 12,
              left: 12,
              right: 12,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.deepEspresso.withValues(alpha: 0.88),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.location_on, color: AppTheme.primaryCaramel, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          cafe.neighborhood,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: Colors.white.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => CafeReviewsScreen(cafe: cafe)),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star_rounded, color: AppTheme.starGold, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              '${summary.overall.toStringAsFixed(1)} (${summary.reviewCount} reviews)',
                              style: const TextStyle(
                                color: AppTheme.darkRoast,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildOverlayCircleButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
    Color iconColor = Colors.white,
  }) {
    return Material(
      color: Colors.black.withValues(alpha: 0.48),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        icon: Icon(icon, color: iconColor, size: 20),
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildInfoPill(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF261B14) : AppTheme.accentFroth,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isDark ? AppTheme.mochaBorder : AppTheme.warmBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.primaryCaramel),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? AppTheme.creamOatMilk : AppTheme.deepEspresso,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnvironmentMatrix(BuildContext context, CafeBranch cafe, bool isDark) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildEnvTile(
                    icon: Icons.wifi_rounded,
                    title: 'Wi-Fi Speed',
                    value: cafe.wifiSpeedTier,
                    color: AppTheme.primaryCaramel,
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildEnvTile(
                    icon: Icons.power_rounded,
                    title: 'Power Outlets',
                    value: cafe.hasPowerOutlets ? 'Available at booths' : 'Limited',
                    color: cafe.hasPowerOutlets ? AppTheme.successGreen : AppTheme.textMuted,
                    isDark: isDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildEnvTile(
                    icon: Icons.volume_down_rounded,
                    title: 'Noise Level',
                    value: '${cafe.noiseLevel} (${cafe.noiseLevel == 'Quiet' ? 'Focus Zone' : 'Social'})',
                    color: isDark ? AppTheme.amberCaramel : AppTheme.deepEspresso,
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildEnvTile(
                    icon: Icons.local_parking_rounded,
                    title: 'Parking & Patio',
                    value: '${cafe.hasParking ? 'Dedicated Parking' : 'Street'} • ${cafe.hasOutdoorSeating ? 'Patio' : 'Indoor'}',
                    color: AppTheme.primaryCaramel,
                    isDark: isDark,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnvTile({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF261B14) : AppTheme.creamOatMilk,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? AppTheme.mochaBorder : AppTheme.warmBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.white60 : AppTheme.textMuted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isDark ? AppTheme.creamOatMilk : AppTheme.deepEspresso,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItemCard(BuildContext context, CafeBranch cafe, CafeMenuItem item, bool isDark) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              // Use the live-streamed cafe so add-to-cart binds the current id/name.
              builder: (_) => ItemDetailsScreen(cafe: cafe, item: item),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                item.imageUrl,
                width: 74,
                height: 74,
                fit: BoxFit.cover,
                errorBuilder: (_, error, stack) => Container(
                  width: 74,
                  height: 74,
                  color: AppTheme.accentFroth,
                  child: const Icon(Icons.coffee, color: AppTheme.primaryCaramel),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: isDark ? AppTheme.creamOatMilk : AppTheme.deepEspresso,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        item.formattedPrice,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: AppTheme.primaryCaramel,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Origin: ${item.beanOrigin}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppTheme.amberCaramel : AppTheme.textMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.description,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.white70 : AppTheme.darkRoast,
                    ),
                  ),
                  if (item.tastingNotes.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: item.tastingNotes.map((note) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF261B14) : AppTheme.creamOatMilk,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isDark ? Colors.white24 : AppTheme.warmBorder,
                            ),
                          ),
                          child: Text(
                            note,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: isDark ? AppTheme.creamOatMilk : AppTheme.deepEspresso,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildBottomActionDock(BuildContext context, CafeBranch cafe, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkMocha : Colors.white,
        border: Border(
          top: BorderSide(color: isDark ? AppTheme.mochaBorder : AppTheme.warmBorder),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Reviews TextButton
            TextButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => CafeReviewsScreen(cafe: cafe)),
                );
              },
              icon: const Icon(Icons.star_rounded, color: AppTheme.starGold, size: 18),
              label: Text(
                cafe.rating.toStringAsFixed(1),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppTheme.creamOatMilk : AppTheme.deepEspresso,
                ),
              ),
            ),
            const SizedBox(width: 6),
            // Compare OutlinedButton
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              icon: const Icon(Icons.compare_arrows_rounded, size: 16),
              label: const Text('Compare', style: TextStyle(fontSize: 12)),
              onPressed: () {
                ComparisonService().addCafeAndNavigateToCompare(cafe.id);
                Navigator.pop(context);
              },
            ),
            const SizedBox(width: 8),
            // Book a Table ElevatedButton
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                icon: const Icon(Icons.table_restaurant_rounded, size: 16),
                label: const Text('Book a Table', style: TextStyle(fontSize: 13)),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => TableBookingScreen(cafe: cafe)),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
