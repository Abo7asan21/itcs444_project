import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../services/auth_service.dart';
import '../../widgets/theme_toggle_button.dart';
import 'branch_management_screen.dart';
import 'financial_analytics_screen.dart';
import 'owner_dashboard.dart';
import 'owner_orders_screen.dart';
import 'owner_passes_bookings_screen.dart';

class OwnerMainShell extends StatefulWidget {
  final int initialIndex;

  const OwnerMainShell({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<OwnerMainShell> createState() => _OwnerMainShellState();
}

class _OwnerMainShellState extends State<OwnerMainShell> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  final List<String> _tabTitles = [
    'Cafe Owner & Barista Console',
    'Branch Specifications Setup',
    'Passes & Reservations',
    'Kitchen & Orders',
  ];

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    final user = auth.currentUser;
    final cafeId = (user?.managedCafeId?.isNotEmpty == true)
        ? user!.managedCafeId!
        : 'cafe_seef_01';
    final cafeName = (user?.managedCafeName?.isNotEmpty == true)
        ? user!.managedCafeName!
        : 'Roast Craft Coffee Roasters';

    final List<Widget> pages = [
      const OwnerOverviewView(),
      BranchManagementScreen(cafeId: cafeId, cafeName: cafeName),
      OwnerPassesBookingsScreen(cafeId: cafeId, cafeName: cafeName),
      OwnerOrdersScreen(cafeId: cafeId, cafeName: cafeName),
    ];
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
          IconButton(
            tooltip: 'Financial & Revenue Hub',
            icon: const Icon(Icons.analytics_outlined, color: AppTheme.primaryCaramel),
            onPressed: () {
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
          ),
          if (AuthService().isDemoAccount)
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
      // IndexedStack keeps each tab's state (form edits, scroll position)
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
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard_rounded),
            label: 'Overview',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.storefront_outlined),
            activeIcon: Icon(Icons.storefront_rounded),
            label: 'Branch Setup',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.confirmation_number_outlined),
            activeIcon: Icon(Icons.confirmation_number_rounded),
            label: 'Passes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long_rounded),
            label: 'Kitchen',
          ),
        ],
      ),
    );
  }
}
