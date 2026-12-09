import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../services/auth_service.dart';
import '../../services/comparison_service.dart';
import '../../services/order_service.dart';
import '../../widgets/theme_toggle_button.dart';
import 'cafe_comparison_screen.dart';
import 'cart_screen.dart';
import 'customer_dashboard.dart';
import 'customer_passes_screen.dart';
import 'customer_profile_screen.dart';

class CustomerMainShell extends StatefulWidget {
  final int initialIndex;

  const CustomerMainShell({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<CustomerMainShell> createState() => _CustomerMainShellState();
}

class _CustomerMainShellState extends State<CustomerMainShell> {
  late int _currentIndex;
  final ComparisonService _comparisonService = ComparisonService();

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _comparisonService.addListener(_handleComparisonServiceUpdate);
  }

  @override
  void dispose() {
    _comparisonService.removeListener(_handleComparisonServiceUpdate);
    super.dispose();
  }

  void _handleComparisonServiceUpdate() {
    final requested = _comparisonService.requestedTabIndex;
    if (requested != null && requested != _currentIndex && mounted) {
      _comparisonService.consumeRequestedTabIndex();
      setState(() => _currentIndex = requested);
    }
  }

  final List<String> _tabTitles = [
    'Coffee Explorer Portal',
    'Cafe Comparison Matrix',
    'Explorer Profile',
  ];

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();

    final List<Widget> pages = [
      const CustomerExploreView(),
      const CafeComparisonScreen(),
      const CustomerProfileScreen(),
    ];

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
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'RoastRadar',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    _tabTitles[_currentIndex],
                    style: const TextStyle(fontSize: 11, color: AppTheme.textMuted, fontWeight: FontWeight.w500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          const ThemeToggleButton(),
          ListenableBuilder(
            listenable: OrderService(),
            builder: (context, _) {
              final count = OrderService().cartCount;
              return IconButton(
                tooltip: 'Coffee Cart',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CartScreen()),
                  );
                },
                icon: Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count', style: const TextStyle(fontSize: 10)),
                  backgroundColor: AppTheme.primaryCaramel,
                  child: const Icon(Icons.shopping_bag_outlined, color: AppTheme.primaryCaramel),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'My Coffee Passes & Cup Counter',
            icon: const Icon(Icons.confirmation_number_outlined, color: AppTheme.primaryCaramel),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CustomerPassesScreen()),
              );
            },
          ),
          if (AuthService().isDemoAccount)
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
      // IndexedStack keeps each tab's state (compare selection, profile edits)
      // alive while switching between them.
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: AppTheme.primaryCaramel,
        unselectedItemColor: AppTheme.textMuted,
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            activeIcon: Icon(Icons.explore_rounded),
            label: 'Explore',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.compare_arrows_outlined),
            activeIcon: Icon(Icons.compare_arrows_rounded),
            label: 'Compare',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
