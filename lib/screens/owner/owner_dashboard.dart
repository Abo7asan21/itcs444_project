import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/mock_coffee_data.dart';
import '../../models/booking_and_pass_models.dart';
import '../../models/cafe_branch.dart';
import '../../services/auth_service.dart';
import '../../services/booking_service.dart';
import '../../services/cafe_repository.dart';
import '../../services/financial_and_review_service.dart';
import '../../services/pass_lifecycle_service.dart';
import '../../widgets/user_avatar.dart';
import 'financial_analytics_screen.dart';

/// Standalone Owner Dashboard (usable directly or inside OwnerMainShell).
class OwnerDashboard extends StatelessWidget {
  const OwnerDashboard({super.key});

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
                color: AppTheme.deepEspresso,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 20),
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
                  'Cafe Owner & Barista Console',
                  style: TextStyle(fontSize: 11, color: AppTheme.textMuted, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Switch to Customer Mode (Rubric Demo)',
            icon: const Icon(Icons.swap_horiz_rounded, color: AppTheme.primaryCaramel),
            onPressed: () {
              auth.switchRole();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Switched to Coffee Explorer role!'),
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
        child: OwnerOverviewView(),
      ),
    );
  }
}

/// The Overview tab content of the Cafe Owner Console.
class OwnerOverviewView extends StatefulWidget {
  const OwnerOverviewView({super.key});

  @override
  State<OwnerOverviewView> createState() => _OwnerOverviewViewState();
}

class _OwnerOverviewViewState extends State<OwnerOverviewView> {
  // Editable branch metrics for owner
  double _spanishLattePrice = 2.300;
  double _v60Price = 2.600;
  double _espressoPrice = 1.400;
  String _wifiTier = 'Ultra (150+ Mbps)';
  bool _outletsAvailable = true;
  String _noiseLevel = 'Quiet';
  int _seats = 65;

  @override
  void initState() {
    super.initState();
    final user = AuthService().currentUser;
    final cafeId = user?.managedCafeId ?? 'cafe_seef_01';
    final defaultCafe = MockCoffeeData.getCafeById(cafeId) ?? MockCoffeeData.mockCafes.first;
    _spanishLattePrice = defaultCafe.spanishLattePrice;
    _v60Price = defaultCafe.v60Price;
    _espressoPrice = defaultCafe.espressoPrice;
    _wifiTier = defaultCafe.wifiSpeedTier;
    _outletsAvailable = defaultCafe.hasPowerOutlets;
    _noiseLevel = defaultCafe.noiseLevel;
    _seats = defaultCafe.seatingCapacity;
  }

  void _syncCafeUpdate(CafeBranch currentCafe, CafeBranch updatedCafe) {
    CafeRepository().updateCafe(updatedCafe);
    setState(() {
      _spanishLattePrice = updatedCafe.spanishLattePrice;
      _v60Price = updatedCafe.v60Price;
      _espressoPrice = updatedCafe.espressoPrice;
      _wifiTier = updatedCafe.wifiSpeedTier;
      _outletsAvailable = updatedCafe.hasPowerOutlets;
      _noiseLevel = updatedCafe.noiseLevel;
      _seats = updatedCafe.seatingCapacity;
    });
  }

  void _showPriceUpdateDialog(CafeBranch currentCafe) {
    final spanishCtrl = TextEditingController(text: currentCafe.spanishLattePrice.toStringAsFixed(3));
    final v60Ctrl = TextEditingController(text: currentCafe.v60Price.toStringAsFixed(3));
    final espressoCtrl = TextEditingController(text: currentCafe.espressoPrice.toStringAsFixed(3));

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Update Drink Prices (BHD)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: spanishCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Spanish Latte (BHD)'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: v60Ctrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Specialty V60 (BHD)'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: espressoCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Espresso (BHD)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final updated = currentCafe.copyWith(
                spanishLattePrice: double.tryParse(spanishCtrl.text) ?? currentCafe.spanishLattePrice,
                v60Price: double.tryParse(v60Ctrl.text) ?? currentCafe.v60Price,
                espressoPrice: double.tryParse(espressoCtrl.text) ?? currentCafe.espressoPrice,
              );
              _syncCafeUpdate(currentCafe, updated);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Menu prices updated successfully!'),
                  backgroundColor: AppTheme.primaryCaramel,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    final user = auth.currentUser ?? MockCoffeeData.sampleOwner;
    final theme = Theme.of(context);
    final cafeId = user.managedCafeId ?? 'cafe_seef_01';

    return StreamBuilder<CafeBranch?>(
      stream: CafeRepository().getCafeStream(cafeId),
      initialData: MockCoffeeData.getCafeById(cafeId),
      builder: (context, snapshot) {
        final liveCafe = snapshot.data ??
            CafeBranch(
              id: cafeId,
              name: user.managedCafeName ?? 'Roast Craft Coffee Roasters',
              neighborhood: user.managedNeighborhood ?? 'Seef',
              address: '${user.managedNeighborhood ?? 'Seef'} District, Bahrain',
              openingHours: '07:00 AM - 11:30 PM',
              seatingCapacity: _seats,
              spanishLattePrice: _spanishLattePrice,
              espressoPrice: _espressoPrice,
              v60Price: _v60Price,
              wifiSpeedTier: _wifiTier,
              hasPowerOutlets: _outletsAvailable,
              noiseLevel: _noiseLevel,
              hasOutdoorSeating: true,
              hasParking: true,
              rating: 4.8,
              imageUrls: const [],
              categoryTags: const ['Specialty Coffee'],
            );

        final cafeName = liveCafe.name;
        final neighborhood = liveCafe.neighborhood;
        final wifiValue = const ['Ultra (150+ Mbps)', 'Fast (80 Mbps)', 'Moderate (30 Mbps)']
                .contains(liveCafe.wifiSpeedTier)
            ? liveCafe.wifiSpeedTier
            : 'Fast (80 Mbps)';
        final noiseValue = const ['Quiet', 'Moderate', 'Lively'].contains(liveCafe.noiseLevel)
            ? liveCafe.noiseLevel
            : 'Moderate';

        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          children: [
            // Owner Branch Header Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.deepEspresso,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  UserAvatar(
                    imageUrl: user.profileImageUrl,
                    radius: 28,
                  ),
                  const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryCaramel,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'BRANCH MANAGER',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      cafeName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '$neighborhood • Managed by ${user.name}',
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

        const SizedBox(height: 18),

        // Daily Operational KPIs (100% Dynamic from Firestore Streams)
        Text('Today’s Branch Overview', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 10),
        StreamBuilder<List<TableBooking>>(
          stream: BookingService().streamBookingsForCafe(cafeId),
          initialData: BookingService().getBookingsForCafe(cafeId),
          builder: (context, bookingsSnap) {
            return StreamBuilder<List<CustomerPassSubscription>>(
              stream: PassLifecycleService().streamPassesForCafe(cafeId),
              initialData: PassLifecycleService().getPassesForCafe(cafeId),
              builder: (context, passesSnap) {
                return StreamBuilder<List<CoffeePassOffering>>(
                  stream: BookingService().streamPassOfferingsForCafe(cafeId),
                  initialData: BookingService().getPassOfferingsForCafe(cafeId),
                  builder: (context, offeringsSnap) {
                    final allBookings = bookingsSnap.data ?? const <TableBooking>[];
                    final activeBookingsCount = allBookings
                        .where((b) => b.status == BookingStatus.confirmed || b.status == BookingStatus.seated)
                        .length;
                    final allPasses = passesSnap.data ?? const <CustomerPassSubscription>[];
                    final activePassesCount = allPasses.where((p) => p.remainingCups > 0).length;
                    final offerings = offeringsSnap.data ?? const <CoffeePassOffering>[];

                    final stats = FinancialAndReviewService.computeBranchFinancials(
                      bookings: allBookings,
                      passes: allPasses,
                      offerings: offerings,
                      expenses: const [],
                    );

                    final bookingsLabel = activeBookingsCount == 1
                        ? '1 Table'
                        : '$activeBookingsCount Tables';

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildKpiCard(
                                icon: Icons.table_restaurant_rounded,
                                title: 'Bookings',
                                value: bookingsLabel,
                                color: AppTheme.primaryCaramel,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildKpiCard(
                                icon: Icons.card_membership_rounded,
                                title: 'Coffee Passes',
                                value: '$activePassesCount Active',
                                color: AppTheme.successGreen,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildKpiCard(
                                icon: Icons.payments_outlined,
                                title: 'Est. Revenue',
                                value: '${stats.totalGrossRevenue.toStringAsFixed(3)} BHD',
                                color: AppTheme.deepEspresso,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Financial & Revenue Hub Entry Card
                        Card(
                          elevation: 1.5,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: const BorderSide(color: AppTheme.warmBorder),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => FinancialAnalyticsScreen(
                                    cafeId: cafeId,
                                    cafeName: cafeName,
                                  ),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryCaramel.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(Icons.analytics_rounded, color: AppTheme.primaryCaramel, size: 24),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'FINANCIAL & REVENUE HUB',
                                          style: TextStyle(
                                            color: AppTheme.primaryCaramel,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${stats.totalGrossRevenue.toStringAsFixed(3)} BHD (${stats.growthLabel})',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: AppTheme.deepEspresso,
                                          ),
                                        ),
                                        const Text(
                                          'View 6-month chart & operational expenses',
                                          style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppTheme.textMuted),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            );
          },
        ),

        const SizedBox(height: 20),

        // Branch Specs & Work Environment
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text('Study & Workspace Metrics', style: theme.textTheme.titleMedium),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.accentFroth,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('Live Status', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const Divider(height: 20),
                _buildSpecRow(
                  icon: Icons.wifi,
                  title: 'Wi-Fi Speed Tier',
                  value: wifiValue,
                  trailing: DropdownButton<String>(
                    value: wifiValue,
                    isDense: true,
                    underline: const SizedBox(),
                    items: const [
                      DropdownMenuItem(value: 'Ultra (150+ Mbps)', child: Text('Ultra (150+ Mbps)')),
                      DropdownMenuItem(value: 'Fast (80 Mbps)', child: Text('Fast (80 Mbps)')),
                      DropdownMenuItem(value: 'Moderate (30 Mbps)', child: Text('Moderate (30 Mbps)')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        _syncCafeUpdate(liveCafe, liveCafe.copyWith(wifiSpeedTier: val));
                      }
                    },
                  ),
                ),
                const Divider(height: 16),
                _buildSpecRow(
                  icon: Icons.power,
                  title: 'Power Outlets Accessible',
                  value: liveCafe.hasPowerOutlets ? 'Available at all booths' : 'Limited outlets',
                  trailing: Switch(
                    value: liveCafe.hasPowerOutlets,
                    activeThumbColor: AppTheme.primaryCaramel,
                    onChanged: (val) {
                      _syncCafeUpdate(liveCafe, liveCafe.copyWith(hasPowerOutlets: val));
                    },
                  ),
                ),
                const Divider(height: 16),
                _buildSpecRow(
                  icon: Icons.volume_down_rounded,
                  title: 'Current Noise Level',
                  value: noiseValue,
                  trailing: DropdownButton<String>(
                    value: noiseValue,
                    isDense: true,
                    underline: const SizedBox(),
                    items: const [
                      DropdownMenuItem(value: 'Quiet', child: Text('Quiet')),
                      DropdownMenuItem(value: 'Moderate', child: Text('Moderate')),
                      DropdownMenuItem(value: 'Lively', child: Text('Lively')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        _syncCafeUpdate(liveCafe, liveCafe.copyWith(noiseLevel: val));
                      }
                    },
                  ),
                ),
                const Divider(height: 16),
                _buildSpecRow(
                  icon: Icons.event_seat_rounded,
                  title: 'Total Seating Capacity',
                  value: '${liveCafe.seatingCapacity} Seats total',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline, size: 20),
                        onPressed: () {
                          final next = liveCafe.seatingCapacity > 5 ? liveCafe.seatingCapacity - 5 : 5;
                          _syncCafeUpdate(liveCafe, liveCafe.copyWith(seatingCapacity: next));
                        },
                      ),
                      Text('${liveCafe.seatingCapacity}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline, size: 20),
                        onPressed: () {
                          _syncCafeUpdate(
                            liveCafe,
                            liveCafe.copyWith(seatingCapacity: liveCafe.seatingCapacity + 5),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 18),

        // Live Menu Pricing Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Drink Prices (BHD)', style: theme.textTheme.titleMedium),
                    TextButton.icon(
                      onPressed: () => _showPriceUpdateDialog(liveCafe),
                      icon: const Icon(Icons.edit, size: 16),
                      label: const Text('Edit Prices'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildPriceTile('Spanish Latte', liveCafe.formattedSpanishLatte),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildPriceTile('Specialty V60', liveCafe.formattedV60),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildPriceTile('Espresso', liveCafe.formattedEspresso),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
      },
    );
  }

  Widget _buildKpiCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.warmBorder),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10, color: AppTheme.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecRow({
    required IconData icon,
    required String title,
    required String value,
    required Widget trailing,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.primaryCaramel),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              Text(value, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
            ],
          ),
        ),
        trailing,
      ],
    );
  }

  Widget _buildPriceTile(String name, String price) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: AppTheme.creamOatMilk,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(name, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
          const SizedBox(height: 4),
          Text(
            price,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.deepEspresso),
          ),
        ],
      ),
    );
  }
}
