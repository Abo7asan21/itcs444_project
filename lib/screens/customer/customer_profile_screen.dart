import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/booking_and_pass_models.dart';
import '../../models/order_model.dart';
import '../../services/auth_service.dart';
import '../../services/booking_service.dart';
import '../../services/favorites_service.dart';
import '../../services/order_service.dart';
import '../../services/pass_lifecycle_service.dart';
import '../../widgets/image_picker_bottom_sheet.dart';
import '../../widgets/user_avatar.dart';
import 'customer_orders_screen.dart';
import 'customer_passes_screen.dart';
import 'table_booking_screen.dart';

class CustomerProfileScreen extends StatefulWidget {
  const CustomerProfileScreen({super.key});

  @override
  State<CustomerProfileScreen> createState() => _CustomerProfileScreenState();
}

class _CustomerProfileScreenState extends State<CustomerProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;

  late String _preferredRoast;
  late String _preferredBrew;
  late String _profileImageUrl;

  final List<String> _roastOptions = ['Light Roast', 'Medium Roast', 'Dark Roast'];
  final List<String> _brewOptions = [
    'V60 Pour-over',
    'Espresso',
    'Spanish Latte',
    'Aeropress',
    'Cold Brew',
  ];

  // Favorite drinks live in FavoritesService so the gallery stays in sync
  // with the heart icon on the item details screen.
  final FavoritesService _favoritesService = FavoritesService();

  @override
  void initState() {
    super.initState();
    final user = AuthService().currentUser;
    _nameController = TextEditingController(text: user?.name ?? 'Salem Al-Haddad');
    _emailController = TextEditingController(text: user?.email ?? 'salem@roastradar.bh');
    _phoneController = TextEditingController(text: user?.phone ?? '39123456');

    // Normalize roast if saved without 'Roast' suffix
    final currentRoast = user?.preferredRoast ?? 'Light';
    _preferredRoast = _roastOptions.firstWhere(
      (r) => r.toLowerCase().startsWith(currentRoast.toLowerCase()),
      orElse: () => 'Light Roast',
    );

    _preferredBrew = user?.preferredBrew ?? 'V60 Pour-over';
    if (!_brewOptions.contains(_preferredBrew)) {
      _preferredBrew = _brewOptions.first;
    }
    _profileImageUrl = user?.profileImageUrl ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  /// Strips a duplicate "Roast" suffix (e.g. 'Light Roast' -> 'Light').
  String _roastLabel(String roast) {
    return roast.toLowerCase().endsWith('roast')
        ? roast.substring(0, roast.length - 5).trim()
        : roast;
  }

  void _saveProfile() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final currentUser = AuthService().currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sign in to save profile changes.'),
          backgroundColor: AppTheme.alertRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Extract bare roast word (e.g. "Light" from "Light Roast")
    final bareRoast = _preferredRoast.split(' ').first;

    final updated = currentUser.copyWith(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      preferredRoast: bareRoast,
      preferredBrew: _preferredBrew,
      profileImageUrl: _profileImageUrl,
    );

    AuthService().updateProfile(updated);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white),
            SizedBox(width: 8),
            Expanded(child: Text('Profile picture and details updated!')),
          ],
        ),
        backgroundColor: AppTheme.successGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final user = AuthService().currentUser;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Card with Live Reflection
          _buildLiveHeaderCard(context, user),
          const SizedBox(height: 18),

          // Coffee Pass Wallet & Cup Counter Banner
          _buildPassWalletBanner(context, user),
          const SizedBox(height: 12),

          // Live Cafe Orders Tracker Banner
          _buildOrdersBanner(context, user),
          const SizedBox(height: 18),

          // Favorite Drink / Cafe Photo Gallery
          _buildPhotoGallery(context),
          const SizedBox(height: 20),

          // Customer Table Reservations Section
          _buildReservationsSection(context, user),
          const SizedBox(height: 20),

          // Editable Profile Details Form
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Personal Information',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppTheme.creamOatMilk
                            : AppTheme.deepEspresso,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Full Name
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Full Name',
                        prefixIcon: Icon(Icons.person_outline, color: AppTheme.primaryCaramel),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Full name cannot be empty';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // Email Address
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email Address',
                        prefixIcon: Icon(Icons.email_outlined, color: AppTheme.primaryCaramel),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Email is required';
                        }
                        final regex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                        if (!regex.hasMatch(val.trim())) {
                          return 'Enter a valid email address';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // Bahrain Phone Number
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Bahrain Mobile Number',
                        hintText: '8 digits, e.g. 39123456',
                        prefixIcon: Icon(Icons.phone_outlined, color: AppTheme.primaryCaramel),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Phone number is required';
                        }
                        final regex = RegExp(r'^\d{8}$');
                        if (!regex.hasMatch(val.trim())) {
                          return 'Phone must be exactly 8 digits';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 22),
                    const Divider(),
                    const SizedBox(height: 12),

                    // Coffee Taster Preferences Section
                    Text(
                      'Coffee Taster Preferences',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppTheme.creamOatMilk
                            : AppTheme.deepEspresso,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Used to calculate taste match scores with Bahrain roasteries.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isDark ? Colors.white60 : AppTheme.textMuted,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Preferred Roast
                    Text(
                      'Preferred Roast Level',
                      style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _roastOptions.map((roast) {
                        final isSelected = _preferredRoast == roast;
                        return ChoiceChip(
                          label: Text(roast),
                          selected: isSelected,
                          selectedColor: AppTheme.primaryCaramel,
                          backgroundColor: isDark
                              ? const Color(0xFF261B14)
                              : const Color(0xFFF5EFEA),
                          side: BorderSide(
                            color: isSelected
                                ? AppTheme.primaryCaramel
                                : (isDark ? Colors.white24 : Colors.black12),
                          ),
                          labelStyle: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : (isDark
                                    ? const Color(0xFFF9F6F0)
                                    : const Color(0xFF2B1704)),
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          ),
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _preferredRoast = roast);
                            }
                          },
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 16),

                    // Preferred Brew Style
                    Text(
                      'Signature Brew Method',
                      style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _preferredBrew,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.local_cafe_outlined, color: AppTheme.primaryCaramel),
                      ),
                      items: _brewOptions.map((brew) {
                        return DropdownMenuItem(
                          value: brew,
                          child: Text(brew),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _preferredBrew = val);
                        }
                      },
                    ),

                    const SizedBox(height: 24),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.save_rounded),
                        label: const Text('Save Profile Changes'),
                        onPressed: _saveProfile,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveHeaderCard(BuildContext context, dynamic user) {
    return Container(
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
          UserAvatar(
            imageUrl: _profileImageUrl,
            radius: 30,
            isEditable: true,
            onEditTap: () {
              showImagePickerSheet(context, (pickedPath) {
                setState(() => _profileImageUrl = pickedPath);
              });
            },
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryCaramel,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'COFFEE EXPLORER • BAHRAIN',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  user?.name ?? 'Salem Al-Haddad',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${user?.preferredBrew ?? _preferredBrew} • ${_roastLabel(user?.preferredRoast ?? _preferredRoast)} Roast',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPassWalletBanner(BuildContext context, dynamic user) {
    final lifecycleService = PassLifecycleService();
    final customerName = user?.name ?? 'Salem Al-Haddad';

    return ListenableBuilder(
      listenable: lifecycleService,
      builder: (context, _) {
        return StreamBuilder<List<CustomerPassSubscription>>(
          stream: lifecycleService.streamPassesForCustomer(
            userId: user?.id,
            customerName: customerName,
          ),
          initialData: lifecycleService.getPassesForCustomer(customerName),
          builder: (context, snapshot) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            final passes = snapshot.data ?? const <CustomerPassSubscription>[];
            final totalRemaining = passes.fold<int>(0, (sum, p) => sum + p.remainingCups);

        return Card(
          color: isDark ? AppTheme.darkMocha : Colors.white,
          elevation: 1.5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: isDark ? AppTheme.mochaBorder : AppTheme.warmBorder,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CustomerPassesScreen()),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryCaramel.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.confirmation_number_rounded, color: AppTheme.primaryCaramel, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'MY COFFEE PASSES & WALLET',
                          style: TextStyle(
                            color: isDark
                                ? AppTheme.creamOatMilk
                                : AppTheme.deepEspresso,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$totalRemaining Cups Available',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: isDark
                                ? AppTheme.creamOatMilk
                                : AppTheme.deepEspresso,
                          ),
                        ),
                        Text(
                          passes.isNotEmpty
                              ? '${passes.first.passTitle} • ${passes.first.remainingCups}/${passes.first.totalCups} left'
                              : 'Tap to browse roastery pass bundles',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.white60 : AppTheme.textMuted,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppTheme.textMuted),
                ],
              ),
            ),
          ),
        );
          },
        );
      },
    );
  }

  Widget _buildOrdersBanner(BuildContext context, dynamic user) {
    final orderService = OrderService();
    final customerName = (user?.name as String?) ?? 'Salem Al-Haddad';

    return ListenableBuilder(
      listenable: orderService,
      builder: (context, _) {
        return StreamBuilder<List<CafeOrder>>(
          stream: orderService.getOrdersForCustomer(customerName),
          initialData: orderService.getLocalOrdersForCustomer(customerName),
          builder: (context, snapshot) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            final orders = snapshot.data ?? [];
            final activeCount =
                orders.where((o) => o.status != 'Completed').length;

            return Card(
              color: isDark ? AppTheme.darkMocha : Colors.white,
              elevation: 1.5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isDark ? AppTheme.mochaBorder : AppTheme.warmBorder,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CustomerOrdersScreen(),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryCaramel.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.receipt_long_rounded,
                          color: AppTheme.primaryCaramel,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'MY ORDERS & LIVE TRACKER',
                              style: TextStyle(
                                color: isDark
                                    ? AppTheme.creamOatMilk
                                    : AppTheme.deepEspresso,
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              orders.isEmpty
                                  ? 'No Active Orders'
                                  : '$activeCount Active • ${orders.length} Total',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: isDark
                                    ? AppTheme.creamOatMilk
                                    : AppTheme.deepEspresso,
                              ),
                            ),
                            Text(
                              orders.isNotEmpty
                                  ? 'Latest: ${orders.first.cafeName} (${orders.first.status})'
                                  : 'Tap to view your order history',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? Colors.white60 : AppTheme.textMuted,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: AppTheme.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// Removes a drink from the favorites gallery (heart tap on a card).
  void _removeFavorite(FavoriteDrink drink) {
    _favoritesService.removeByItemId(drink.itemId);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Removed "${drink.name}" from favorites.'),
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildPhotoGallery(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ListenableBuilder(
      listenable: _favoritesService,
      builder: (context, _) {
        final favorites = _favoritesService.allFavorites;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Favorite Specialty Drinks',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppTheme.creamOatMilk
                          : AppTheme.deepEspresso,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${favorites.length} Saved',
                  style: const TextStyle(
                    color: AppTheme.primaryCaramel,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (favorites.isEmpty)
              Container(
                height: 110,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.darkMocha : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? AppTheme.mochaBorder : AppTheme.warmBorder,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.favorite_border_rounded,
                      size: 30,
                      color: AppTheme.textMuted,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No favorite drinks yet.',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: isDark ? AppTheme.creamOatMilk : AppTheme.darkRoast,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap the heart on any drink to save it here.',
                      style: TextStyle(
                        fontSize: 10,
                        color: isDark ? Colors.white60 : AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              )
            else
              SizedBox(
                height: 140,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: favorites.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final drink = favorites[index];
                    return Container(
                      width: 160,
                      decoration: BoxDecoration(
                        color: isDark ? AppTheme.darkMocha : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark ? AppTheme.mochaBorder : AppTheme.warmBorder,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.network(
                                  drink.imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (ctx, err, stack) => Container(
                                    color: AppTheme.accentFroth,
                                    child: const Icon(Icons.coffee, color: AppTheme.primaryCaramel),
                                  ),
                                ),
                                Positioned(
                                  top: 6,
                                  right: 6,
                                  child: GestureDetector(
                                    onTap: () => _removeFavorite(drink),
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.6),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.favorite,
                                        size: 12,
                                        color: Colors.redAccent,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  drink.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: isDark
                                        ? AppTheme.creamOatMilk
                                        : AppTheme.darkRoast,
                                  ),
                                ),
                                Text(
                                  drink.cafeLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: isDark ? Colors.white60 : AppTheme.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildReservationsSection(BuildContext context, dynamic user) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bookingService = BookingService();

    return ListenableBuilder(
      listenable: bookingService,
      builder: (context, _) {
        final customerName = user?.name ?? 'Salem Al-Haddad';
        return StreamBuilder<List<TableBooking>>(
          stream: bookingService.streamBookingsForCustomer(customerName),
          initialData: bookingService.getBookingsForCustomer(customerName),
          builder: (context, snapshot) {
            final bookings = snapshot.data ?? const <TableBooking>[];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'My Table Reservations',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppTheme.creamOatMilk
                        : AppTheme.deepEspresso,
                  ),
                ),
                Text(
                  '${bookings.length} Bookings',
                  style: const TextStyle(
                    color: AppTheme.primaryCaramel,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (bookings.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.darkMocha : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? AppTheme.mochaBorder : AppTheme.warmBorder,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.event_seat_outlined,
                      color: isDark ? Colors.white60 : AppTheme.textMuted,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'No table reservations yet. Book a table from the Explore tab!',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white60 : AppTheme.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              for (final booking in bookings) ...[
                _buildCustomerBookingCard(context, bookingService, booking),
                const SizedBox(height: 10),
              ],
          ],
        );
          },
        );
      },
    );
  }

  Widget _buildCustomerBookingCard(
    BuildContext context,
    BookingService bookingService,
    TableBooking booking,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusColor = booking.status.badgeColor;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isDark ? AppTheme.mochaBorder : AppTheme.warmBorder,
        ),
      ),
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
                    booking.cafeName,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: isDark
                          ? AppTheme.creamOatMilk
                          : AppTheme.deepEspresso,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: statusColor.withValues(alpha: 0.5)),
                  ),
                  child: Text(
                    booking.status.displayName,
                    style: TextStyle(
                      color: statusColor,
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
                const Icon(Icons.calendar_today_outlined, size: 14, color: AppTheme.primaryCaramel),
                const SizedBox(width: 4),
                Text(
                  '${booking.formattedDate} • ${booking.timeSlot}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppTheme.creamOatMilk : AppTheme.darkRoast,
                  ),
                ),
                const SizedBox(width: 14),
                Icon(
                  Icons.people_outline,
                  size: 14,
                  color: isDark ? Colors.white60 : AppTheme.textMuted,
                ),
                const SizedBox(width: 4),
                Text(
                  '${booking.guestCount} Guests',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.white60 : AppTheme.darkRoast,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF261B14)
                    : AppTheme.primaryCaramel.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.event_seat_rounded,
                    size: 14,
                    color: isDark
                        ? AppTheme.amberCaramel
                        : AppTheme.primaryCaramel,
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      booking.seatingZone,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppTheme.amberCaramel
                            : AppTheme.deepEspresso,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (booking.isActive) ...[
              const SizedBox(height: 10),
              const Divider(height: 1),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.edit_calendar_rounded, size: 14),
                    label: const Text('Reschedule', style: TextStyle(fontSize: 11)),
                    onPressed: () => showRescheduleModal(context, booking),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      foregroundColor: AppTheme.alertRed,
                    ),
                    icon: const Icon(Icons.close_rounded, size: 14),
                    label: const Text('Cancel', style: TextStyle(fontSize: 11)),
                    onPressed: () => _confirmCancelBooking(context, bookingService, booking),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Asks for confirmation before cancelling a table reservation.
  void _confirmCancelBooking(
    BuildContext context,
    BookingService bookingService,
    TableBooking booking,
  ) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Cancel Reservation?'),
          content: Text(
            'Cancel your table at ${booking.cafeName} on ${booking.formattedDate} at ${booking.timeSlot}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Keep'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.alertRed),
              onPressed: () {
                bookingService.cancelBooking(booking.id);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Reservation cancelled successfully.'),
                    backgroundColor: AppTheme.alertRed,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text('Cancel Reservation', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
