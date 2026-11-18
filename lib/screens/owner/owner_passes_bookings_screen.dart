import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/mock_coffee_data.dart';

class OwnerPassesBookingsScreen extends StatefulWidget {
  const OwnerPassesBookingsScreen({super.key});

  @override
  State<OwnerPassesBookingsScreen> createState() => _OwnerPassesBookingsScreenState();
}

class _OwnerPassesBookingsScreenState extends State<OwnerPassesBookingsScreen> {
  int _selectedFilter = 0; // 0: All, 1: Bookings, 2: Passes

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bookings = MockCoffeeData.mockTableBookings;
    final passes = MockCoffeeData.mockCoffeePasses;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header summary
          Container(
            padding: const EdgeInsets.all(16),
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
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryCaramel,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.confirmation_number_outlined, color: Colors.white, size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PASSES & RESERVATIONS',
                        style: TextStyle(
                          color: AppTheme.primaryCaramel,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Live Branch Activity',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      Text(
                        '${bookings.length} Table Reservations • ${passes.length} Active Passes',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Segmented filter
          SegmentedButton<int>(
            segments: const [
              ButtonSegment<int>(value: 0, label: Text('All')),
              ButtonSegment<int>(value: 1, label: Text('Reservations')),
              ButtonSegment<int>(value: 2, label: Text('Coffee Passes')),
            ],
            selected: {_selectedFilter},
            onSelectionChanged: (set) => setState(() => _selectedFilter = set.first),
          ),

          const SizedBox(height: 18),

          // Table Bookings Section
          if (_selectedFilter == 0 || _selectedFilter == 1) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Today’s Table Reservations',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.deepEspresso,
                  ),
                ),
                Text(
                  '${bookings.length} Booked',
                  style: const TextStyle(
                    color: AppTheme.primaryCaramel,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final booking in bookings) ...[
              _buildBookingCard(booking),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 16),
          ],

          // Coffee Passes Section
          if (_selectedFilter == 0 || _selectedFilter == 2) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Active Member Coffee Passes',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.deepEspresso,
                  ),
                ),
                Text(
                  '${passes.length} Active',
                  style: const TextStyle(
                    color: AppTheme.successGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final pass in passes) ...[
              _buildPassCard(pass),
              const SizedBox(height: 10),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildBookingCard(Map<String, dynamic> booking) {
    final status = booking['status'] as String;
    final isConfirmed = status == 'Confirmed';
    final isSeated = status == 'Seated';

    final badgeColor = isConfirmed
        ? AppTheme.successGreen
        : isSeated
            ? AppTheme.primaryCaramel
            : Colors.amber.shade800;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.person, size: 18, color: AppTheme.primaryCaramel),
                    const SizedBox(width: 6),
                    Text(
                      booking['customerName'] as String,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: badgeColor.withValues(alpha: 0.5)),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: badgeColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.access_time, size: 14, color: AppTheme.textMuted),
                const SizedBox(width: 4),
                Text(
                  booking['timeSlot'] as String,
                  style: const TextStyle(fontSize: 12, color: AppTheme.darkRoast),
                ),
                const SizedBox(width: 14),
                const Icon(Icons.people_outline, size: 14, color: AppTheme.textMuted),
                const SizedBox(width: 4),
                Text(
                  '${booking['partySize']} Guests',
                  style: const TextStyle(fontSize: 12, color: AppTheme.darkRoast),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Location: ${booking['tableArea']}',
              style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPassCard(Map<String, dynamic> pass) {
    final remaining = pass['remainingCups'] as int;
    final total = pass['totalCups'] as int;
    final progress = remaining / total;

    return Card(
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
                    pass['tier'] as String,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  pass['passId'] as String,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Customer: ${pass['customerName']}',
                    style: const TextStyle(fontSize: 12, color: AppTheme.darkRoast),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$remaining / $total Cups left',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryCaramel,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: AppTheme.warmBorder,
                valueColor: AlwaysStoppedAnimation<Color>(
                  remaining > 3 ? AppTheme.primaryCaramel : AppTheme.alertRed,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Expires: ${pass['expiryDate']}',
              style: const TextStyle(fontSize: 10, color: AppTheme.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
