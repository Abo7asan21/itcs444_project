import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/mock_coffee_data.dart';
import '../../models/cafe_branch.dart';
import '../../services/auth_service.dart';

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
              child: const Icon(Icons.explore_rounded, color: AppTheme.primaryCaramel, size: 20),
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
                  style: TextStyle(fontSize: 11, color: AppTheme.textMuted, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Switch to Owner Mode (Rubric Demo)',
            icon: const Icon(Icons.swap_horiz_rounded, color: AppTheme.primaryCaramel),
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
      body: const SafeArea(
        child: CustomerExploreView(),
      ),
    );
  }
}

/// The core explore feed with neighborhood chips and cafe cards.
class CustomerExploreView extends StatefulWidget {
  const CustomerExploreView({super.key});

  @override
  State<CustomerExploreView> createState() => _CustomerExploreViewState();
}

class _CustomerExploreViewState extends State<CustomerExploreView> {
  String _selectedNeighborhood = 'All';
  final List<String> _filterAreas = ['All', 'Seef', 'Adliya', 'Saar', 'Zallaq'];

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    final user = auth.currentUser ?? MockCoffeeData.sampleCustomer;
    final theme = Theme.of(context);

    final filteredCafes = _selectedNeighborhood == 'All'
        ? MockCoffeeData.mockCafes
        : MockCoffeeData.mockCafes
            .where((c) => c.neighborhood.toLowerCase() == _selectedNeighborhood.toLowerCase())
            .toList();

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      children: [
        // Explorer Profile Header Card
        _buildProfileBanner(context, user),
        const SizedBox(height: 18),

        // Neighborhood Filter Chips
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _filterAreas.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final area = _filterAreas[index];
              final isSelected = _selectedNeighborhood == area;
              return ChoiceChip(
                label: Text(area),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) {
                    setState(() => _selectedNeighborhood = area);
                  }
                },
                selectedColor: AppTheme.primaryCaramel,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppTheme.deepEspresso,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),

        // Cafes Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Specialty Cafes in Bahrain',
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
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

        // Cafe List
        for (final cafe in filteredCafes) ...[
          _buildCafeCard(context, cafe),
          const SizedBox(height: 14),
        ],
      ],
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
          CircleAvatar(
            radius: 26,
            backgroundImage: NetworkImage(user.profileImageUrl),
            backgroundColor: AppTheme.primaryCaramel,
          ),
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

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Image & Badges
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.network(
                  cafe.primaryImageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (ctx, err, stack) => Container(
                    color: AppTheme.accentFroth,
                    child: const Center(
                      child: Icon(Icons.coffee, size: 40, color: AppTheme.primaryCaramel),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.deepEspresso.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.location_on, color: AppTheme.primaryCaramel, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        cafe.neighborhood,
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star_rounded, color: AppTheme.starGold, size: 16),
                      const SizedBox(width: 3),
                      Text(
                        cafe.rating.toStringAsFixed(1),
                        style: const TextStyle(color: AppTheme.darkRoast, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cafe.name,
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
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
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.creamOatMilk,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildMetric(Icons.wifi, 'Wi-Fi', cafe.wifiSpeedTier.split(' ').first, AppTheme.primaryCaramel),
                      _buildMetric(
                        Icons.power,
                        'Outlets',
                        cafe.hasPowerOutlets ? 'Yes' : 'No',
                        cafe.hasPowerOutlets ? AppTheme.successGreen : AppTheme.textMuted,
                      ),
                      _buildMetric(Icons.volume_down_rounded, 'Noise', cafe.noiseLevel, AppTheme.deepEspresso),
                      _buildMetric(Icons.event_seat_rounded, 'Seats', '${cafe.seatingCapacity}', AppTheme.deepEspresso),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Prices in BHD
                Row(
                  children: [
                    Expanded(child: _buildPriceBadge('Spanish Latte', cafe.formattedSpanishLatte)),
                    const SizedBox(width: 8),
                    Expanded(child: _buildPriceBadge('V60', cafe.formattedV60)),
                    const SizedBox(width: 8),
                    Expanded(child: _buildPriceBadge('Espresso', cafe.formattedEspresso)),
                  ],
                ),
              ],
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
        Text(value, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 9, color: AppTheme.textMuted)),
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
          Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.textMuted)),
          const SizedBox(height: 2),
          Text(
            price,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.deepEspresso),
          ),
        ],
      ),
    );
  }
}
