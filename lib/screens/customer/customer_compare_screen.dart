import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/mock_coffee_data.dart';

class CustomerCompareScreen extends StatelessWidget {
  const CustomerCompareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cafeA = MockCoffeeData.mockCafes[0]; // Roast Craft (Seef)
    final cafeB = MockCoffeeData.mockCafes[1]; // The Dot (Adliya)

    return SingleChildScrollView(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Banner introducing Milestone feature
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.deepEspresso,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.deepEspresso.withValues(alpha: 0.15),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryCaramel,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.compare_arrows_rounded, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'RoastRadar Matrix',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Side-by-Side Specialty Cafe Comparison Tool',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Instantly compare Wi-Fi tiers, socket availability, study noise levels, and drink prices in BHD.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Side-by-side comparison preview cards
          Text(
            'Live Preview Comparison',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.deepEspresso,
            ),
          ),
          const SizedBox(height: 10),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Names Header
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          cafeA.name,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.accentFroth,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text('VS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
                      ),
                      Expanded(
                        child: Text(
                          cafeB.name,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),

                  _buildComparisonRow(
                    metric: 'Neighborhood',
                    valA: cafeA.neighborhood,
                    valB: cafeB.neighborhood,
                  ),
                  _buildComparisonRow(
                    metric: 'Wi-Fi Speed',
                    valA: 'Ultra (150+ Mbps)',
                    valB: 'Fast (80 Mbps)',
                    highlightA: true,
                  ),
                  _buildComparisonRow(
                    metric: 'Power Outlets',
                    valA: 'Available',
                    valB: 'Limited',
                    highlightA: true,
                  ),
                  _buildComparisonRow(
                    metric: 'Study Noise',
                    valA: 'Quiet',
                    valB: 'Lively (Social)',
                  ),
                  _buildComparisonRow(
                    metric: 'Spanish Latte',
                    valA: cafeA.formattedSpanishLatte,
                    valB: cafeB.formattedSpanishLatte,
                  ),
                  _buildComparisonRow(
                    metric: 'Specialty V60',
                    valA: cafeA.formattedV60,
                    valB: cafeB.formattedV60,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),

          // Call to action alert
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.accentFroth,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.warmBorder),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded, color: AppTheme.primaryCaramel),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Assignment #3 Signature Feature',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.deepEspresso,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Full customizable multi-cafe matrix with live seat reserving will unlock in Milestone 2.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonRow({
    required String metric,
    required String valA,
    required String valB,
    bool highlightA = false,
    bool highlightB = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              valA,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: highlightA ? FontWeight.bold : FontWeight.w500,
                color: highlightA ? AppTheme.primaryCaramel : AppTheme.darkRoast,
              ),
            ),
          ),
          SizedBox(
            width: 90,
            child: Text(
              metric,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10,
                color: AppTheme.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              valB,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: highlightB ? FontWeight.bold : FontWeight.w500,
                color: highlightB ? AppTheme.primaryCaramel : AppTheme.darkRoast,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
