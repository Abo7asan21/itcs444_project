import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/mock_coffee_data.dart';
import '../../models/booking_and_pass_models.dart';
import '../../models/user_profile.dart';
import '../../services/auth_service.dart';
import '../../services/booking_service.dart';
import '../../services/pass_lifecycle_service.dart';
import '../../widgets/animated_counter_text.dart';
import '../../widgets/animated_success_dialog.dart';

class CustomerPassesScreen extends StatefulWidget {
  const CustomerPassesScreen({super.key});

  @override
  State<CustomerPassesScreen> createState() => _CustomerPassesScreenState();
}

class _CustomerPassesScreenState extends State<CustomerPassesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final PassLifecycleService _passService = PassLifecycleService();
  final BookingService _bookingService = BookingService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = AuthService().currentUser;
    final customerName = user?.name ?? 'Salem Al-Haddad';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Specialty Coffee Passes'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryCaramel,
          labelColor: AppTheme.primaryCaramel,
          unselectedLabelColor: AppTheme.textMuted,
          tabs: const [
            Tab(icon: Icon(Icons.confirmation_number_rounded), text: 'My Active Passes'),
            Tab(icon: Icon(Icons.storefront_rounded), text: 'Browse Pass Bundles'),
          ],
        ),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([_passService, _bookingService]),
        builder: (context, _) {
          return StreamBuilder<List<CustomerPassSubscription>>(
            stream: _passService.streamPassesForCustomer(
              userId: user?.id,
              customerName: customerName,
            ),
            initialData: _passService.getPassesForCustomer(customerName),
            builder: (context, passesSnap) {
              return StreamBuilder<List<CoffeePassOffering>>(
                stream: _bookingService.streamAllPassOfferings(),
                initialData: _bookingService.allPassOfferings,
                builder: (context, offeringsSnap) {
                  final myPasses = passesSnap.data ?? const <CustomerPassSubscription>[];
                  final availableOfferings = offeringsSnap.data ?? const <CoffeePassOffering>[];

                  return TabBarView(
                    controller: _tabController,
                    children: [
                      _buildMyPassesTab(context, theme, myPasses),
                      _buildBrowseBundlesTab(context, theme, availableOfferings, user),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Tab 1: My Active Passes & Visual Cup Counter
  // ---------------------------------------------------------------------------

  Widget _buildMyPassesTab(
    BuildContext context,
    ThemeData theme,
    List<CustomerPassSubscription> passes,
  ) {
    if (passes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.coffee_outlined, size: 56, color: AppTheme.textMuted),
              const SizedBox(height: 12),
              const Text(
                'No Active Coffee Passes',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.deepEspresso),
              ),
              const SizedBox(height: 6),
              const Text(
                'Browse curated pass bundles from Bahrain roasteries to save up to 30% per cup.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                icon: const Icon(Icons.search_rounded),
                label: const Text('Browse Bundles'),
                onPressed: () => _tabController.animateTo(1),
              ),
            ],
          ),
        ),
      );
    }

    final totalCupsAvailable = passes.fold<int>(0, (sum, p) => sum + p.remainingCups);

    return SingleChildScrollView(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Summary Card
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
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryCaramel,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.local_cafe_rounded, color: Colors.white, size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'MONTHLY COFFEE PASS WALLET',
                        style: TextStyle(
                          color: AppTheme.primaryCaramel,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      AnimatedCounterText(
                        targetValue: totalCupsAvailable.toDouble(),
                        suffix: ' Cups Available to Redeem',
                        duration: const Duration(milliseconds: 900),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        '${passes.length} Active Subscription Pass${passes.length > 1 ? 'es' : ''}',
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

          Text(
            'Your Subscriptions & Live Cup Counter',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.deepEspresso,
            ),
          ),
          const SizedBox(height: 10),

          for (final pass in passes) ...[
            _buildPassVisualCounterCard(context, pass),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }

  Widget _buildPassVisualCounterCard(BuildContext context, CustomerPassSubscription pass) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.warmBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Pass Title & Pass Code
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pass.passTitle,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.deepEspresso,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.storefront_rounded, size: 13, color: AppTheme.primaryCaramel),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              pass.cafeName,
                              style: const TextStyle(fontSize: 12, color: AppTheme.darkRoast),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.creamOatMilk,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.warmBorder),
                  ),
                  child: Text(
                    pass.passCode,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.deepEspresso,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Progress bar and remaining count
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '${pass.remainingCups} / ${pass.totalCups} Cups Remaining',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryCaramel,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Expires ${pass.formattedExpiry}',
                  style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Smooth linear progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: pass.progress,
                minHeight: 8,
                backgroundColor: AppTheme.warmBorder,
                valueColor: AlwaysStoppedAnimation<Color>(
                  pass.remainingCups > 2 ? AppTheme.primaryCaramel : AppTheme.alertRed,
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Interactive Visual Cup Grid (Filled for remaining, outlined for redeemed)
            _buildVisualCupGrid(pass),

            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 12),

            // Customer Action: Redeem a Cup
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(Icons.qr_code_rounded, size: 16, color: AppTheme.textMuted),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Code: ${pass.redemptionCode}',
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: AppTheme.deepEspresso,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(Icons.coffee_rounded, size: 16),
                  label: Text(
                    pass.isActive ? 'Redeem a Cup' : 'Pass Expired',
                    style: const TextStyle(fontSize: 12),
                  ),
                  onPressed: pass.isActive
                      ? () => _showRedemptionDialog(context, pass)
                      : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the visual cup counter grid where redeemed cups are shaded/amber
  /// and remaining cups are active caramel, with a friendly legend.
  Widget _buildVisualCupGrid(CustomerPassSubscription pass) {
    // Show up to 30 cups (or clamped to totalCups)
    final total = pass.totalCups;
    final remaining = pass.remainingCups;
    final redeemed = pass.redeemedCups;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.creamOatMilk,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.warmBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Live Cup Counter Matrix',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.deepEspresso),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppTheme.primaryCaramel,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text('Available', style: TextStyle(fontSize: 10, color: AppTheme.textMuted)),
                  const SizedBox(width: 8),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text('Redeemed', style: TextStyle(fontSize: 10, color: AppTheme.textMuted)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(total, (index) {
              final isAvailable = index < remaining;

              return Tooltip(
                message: isAvailable
                    ? 'Cup #${index + 1}: Ready to redeem'
                    : 'Cup #${index + 1}: Already enjoyed',
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isAvailable ? AppTheme.primaryCaramel : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isAvailable ? AppTheme.primaryCaramel : Colors.grey.shade300,
                      width: 1.5,
                    ),
                    boxShadow: isAvailable
                        ? [
                            BoxShadow(
                              color: AppTheme.primaryCaramel.withValues(alpha: 0.25),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(
                    Icons.coffee,
                    size: 16,
                    color: isAvailable ? Colors.white : Colors.grey.shade400,
                  ),
                ),
              );
            }),
          ),

          if (redeemed > 0) ...[
            const SizedBox(height: 8),
            Text(
              '$redeemed cup${redeemed > 1 ? 's' : ''} redeemed this month',
              style: const TextStyle(fontSize: 10, color: AppTheme.textMuted, fontStyle: FontStyle.italic),
            ),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Customer Redemption Dialog (QR / 4-Digit Code)
  // ---------------------------------------------------------------------------

  void _showRedemptionDialog(BuildContext context, CustomerPassSubscription pass) {
    final drinkChoices = [
      'Ethiopian Yirgacheffe V60 Pour-over',
      'Colombian Supremo Spanish Latte',
      'Double Espresso Reserve',
      'Cold Brew Nitro',
    ];
    String selectedDrink = drinkChoices.first;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryCaramel.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.qr_code_scanner_rounded, color: AppTheme.primaryCaramel, size: 24),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Redeem Cup',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: AppTheme.deepEspresso),
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Show this code to the barista at ${pass.cafeName}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                    ),
                    const SizedBox(height: 16),

                    // QR / Code Display Card
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                      decoration: BoxDecoration(
                        color: AppTheme.creamOatMilk,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.warmBorder),
                      ),
                      child: Column(
                        children: [
                          // QR Pattern simulation
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppTheme.warmBorder),
                            ),
                            child: const Icon(Icons.qr_code_2_rounded, size: 100, color: AppTheme.deepEspresso),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'REDEMPTION CODE',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0,
                              color: AppTheme.textMuted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            pass.redemptionCode,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryCaramel,
                              letterSpacing: 2.0,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Select beverage choice
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Select Beverage to Brew',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.deepEspresso),
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: selectedDrink,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      items: drinkChoices.map((drink) {
                        return DropdownMenuItem(
                          value: drink,
                          child: Text(drink, style: const TextStyle(fontSize: 12)),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() => selectedDrink = val);
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.send_rounded, size: 16),
                  label: const Text('Send to Barista'),
                  onPressed: () {
                    final code = _passService.requestCupRedemption(
                      subscription: pass,
                      drinkChoice: selectedDrink,
                      customerPhone: AuthService().currentUser?.phone ?? '',
                    );
                    Navigator.pop(ctx);
                    if (code == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('This pass is expired or fully redeemed.'),
                          backgroundColor: AppTheme.alertRed,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      return;
                    }
                    showAnimatedSuccessDialog(
                      context,
                      title: 'Cup Request Sent!',
                      message: 'Show code $code to the barista for your $selectedDrink.',
                      autoDismiss: true,
                    );
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Tab 2: Browse Pass Bundles & Subscribe
  // ---------------------------------------------------------------------------

  Widget _buildBrowseBundlesTab(
    BuildContext context,
    ThemeData theme,
    List<CoffeePassOffering> offerings,
    UserProfile? user,
  ) {
    if (offerings.isEmpty) {
      return const Center(
        child: Text('No pass bundles configured yet.'),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.creamOatMilk,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.warmBorder),
            ),
            child: const Row(
              children: [
                Icon(Icons.card_giftcard_rounded, color: AppTheme.primaryCaramel, size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bahrain Specialty Coffee Passes',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.deepEspresso),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Prepay for monthly cups and enjoy priority seating and exclusive roastery savings.',
                        style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          Text(
            'Available Roastery Pass Plans (${offerings.length})',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.deepEspresso,
            ),
          ),
          const SizedBox(height: 10),

          for (final offering in offerings) ...[
            _buildBundleCard(context, offering, user),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  Widget _buildBundleCard(BuildContext context, CoffeePassOffering offering, UserProfile? user) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppTheme.warmBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    offering.passTitle,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.deepEspresso,
                    ),
                  ),
                ),
                Text(
                  offering.formattedPrice,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryCaramel,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              offering.description,
              style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.coffee_rounded, size: 14, color: AppTheme.primaryCaramel),
                const SizedBox(width: 4),
                Text(
                  '${offering.totalCups} Cups',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.darkRoast),
                ),
                const SizedBox(width: 14),
                const Icon(Icons.calendar_today_rounded, size: 14, color: AppTheme.textMuted),
                const SizedBox(width: 4),
                Text(
                  'Valid ${offering.validityDays} Days',
                  style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.shopping_bag_outlined, size: 16),
                label: const Text('Subscribe & Activate Pass'),
                onPressed: () {
                  final customerName = user?.name ?? 'Guest Explorer';
                  final customerEmail = user?.email ?? 'guest@roastradar.bh';
                  final cafeName = MockCoffeeData.getCafeById(offering.cafeId)?.name ??
                      offering.cafeId;

                  _passService.purchasePass(
                    customerId: user?.id ?? 'guest_user',
                    customerName: customerName,
                    customerEmail: customerEmail,
                    cafeId: offering.cafeId,
                    cafeName: cafeName,
                    passTitle: offering.passTitle,
                    totalCups: offering.totalCups,
                    validityDays: offering.validityDays,
                  );

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Activated "${offering.passTitle}" with ${offering.totalCups} cups!'),
                      backgroundColor: AppTheme.successGreen,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );

                  _tabController.animateTo(0);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
