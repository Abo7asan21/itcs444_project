import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/mock_coffee_data.dart';
import '../../models/cafe_branch.dart';
import '../../services/auth_service.dart';
import '../../services/cafe_repository.dart';
import '../../widgets/image_picker_bottom_sheet.dart';
import '../../widgets/user_avatar.dart';
import 'owner_menu_crud_screen.dart';

class BranchManagementScreen extends StatefulWidget {
  final String? cafeId;
  final String? cafeName;

  const BranchManagementScreen({super.key, this.cafeId, this.cafeName});

  @override
  State<BranchManagementScreen> createState() => _BranchManagementScreenState();
}

class _BranchManagementScreenState extends State<BranchManagementScreen> {
  final _formKey = GlobalKey<FormState>();

  late CafeBranch _currentCafe;
  StreamSubscription<CafeBranch?>? _cafeSub;

  // Basic Info Controllers
  late TextEditingController _nameController;
  late TextEditingController _addressController;
  late TextEditingController _hoursController;
  late TextEditingController _seatingController;

  // Pricing Controllers
  late TextEditingController _spanishPriceController;
  late TextEditingController _v60PriceController;
  late TextEditingController _espressoPriceController;

  // Dropdown & Toggle States
  late String _selectedNeighborhood;
  late String _selectedWifiTier;
  late String _selectedNoiseLevel;
  late String _selectedSeatingComfort;
  late bool _hasPowerOutlets;
  late bool _hasOutdoorSeating;
  late bool _hasParking;

  final List<String> _neighborhoods = ['Seef', 'Adliya', 'Saar', 'Zallaq'];
  final List<String> _wifiTiers = [
    'Ultra (150+ Mbps)',
    'Fast (80 Mbps)',
    'Moderate (30 Mbps)',
  ];
  final List<String> _noiseLevels = ['Quiet', 'Moderate', 'Lively'];
  final List<String> _seatingComfortLevels = [
    'Plush Armchairs & Sofas',
    'Ergonomic Study Benches',
    'Cozy Leather Booths',
    'Outdoor Lounge Seating',
    'Very Comfortable',
    'Comfortable',
    'Basic',
    'Not rated',
  ];

  @override
  void initState() {
    super.initState();
    final user = AuthService().currentUser;
    final resolvedCafeId =
        (widget.cafeId?.isNotEmpty == true ? widget.cafeId! : null) ??
        (user?.managedCafeId?.isNotEmpty == true
            ? user!.managedCafeId!
            : 'cafe_seef_01');
    final resolvedCafeName =
        (widget.cafeName?.isNotEmpty == true ? widget.cafeName! : null) ??
        (user?.managedCafeName?.isNotEmpty == true
            ? user!.managedCafeName!
            : 'My Roastery Branch');

    _currentCafe =
        MockCoffeeData.getCafeById(resolvedCafeId) ??
        MockCoffeeData.mockCafes.first.copyWith(
          id: resolvedCafeId,
          name: resolvedCafeName,
          menu: const [],
        );

    _nameController = TextEditingController();
    _addressController = TextEditingController();
    _hoursController = TextEditingController();
    _seatingController = TextEditingController();
    _spanishPriceController = TextEditingController();
    _v60PriceController = TextEditingController();
    _espressoPriceController = TextEditingController();

    _applyCafeToControllers(_currentCafe);

    _cafeSub = CafeRepository().getCafeStream(resolvedCafeId).listen((
      liveCafe,
    ) {
      if (!mounted || liveCafe == null) return;
      // Only refresh the text fields when the user is not mid-edit:
      // a remote update arriving while the owner is typing would clobber
      // their unsaved changes.
      final editing = _nameController.text.isNotEmpty ||
          _addressController.text != _currentCafe.address ||
          _hoursController.text != _currentCafe.openingHours;
      setState(() {
        _currentCafe = liveCafe;
        if (!editing) {
          _applyCafeToControllers(liveCafe);
        }
      });
    });
  }

  void _applyCafeToControllers(CafeBranch cafe) {
    _nameController.text = cafe.name;
    _addressController.text = cafe.address;
    _hoursController.text = cafe.openingHours;
    _seatingController.text = cafe.seatingCapacity.toString();

    _spanishPriceController.text = cafe.spanishLattePrice.toStringAsFixed(3);
    _v60PriceController.text = cafe.v60Price.toStringAsFixed(3);
    _espressoPriceController.text = cafe.espressoPrice.toStringAsFixed(3);

    _selectedNeighborhood = _neighborhoods.firstWhere(
      (n) => n.toLowerCase() == cafe.neighborhood.toLowerCase(),
      orElse: () => 'Seef',
    );
    _selectedWifiTier = _wifiTiers.firstWhere(
      (w) => w.startsWith(cafe.wifiSpeedTier.split(' ').first),
      orElse: () => _wifiTiers.first,
    );
    _selectedNoiseLevel = _noiseLevels.firstWhere(
      (n) => n.toLowerCase() == cafe.noiseLevel.toLowerCase(),
      orElse: () => 'Quiet',
    );
    if (cafe.seatingComfort.isNotEmpty &&
        !_seatingComfortLevels.contains(cafe.seatingComfort)) {
      _seatingComfortLevels.insert(0, cafe.seatingComfort);
    }
    _selectedSeatingComfort = _seatingComfortLevels.firstWhere(
      (level) => level == cafe.seatingComfort,
      orElse: () => 'Plush Armchairs & Sofas',
    );
    _hasPowerOutlets = cafe.hasPowerOutlets;
    _hasOutdoorSeating = cafe.hasOutdoorSeating;
    _hasParking = cafe.hasParking;
  }

  @override
  void dispose() {
    _cafeSub?.cancel();
    _nameController.dispose();
    _addressController.dispose();
    _hoursController.dispose();
    _seatingController.dispose();
    _spanishPriceController.dispose();
    _v60PriceController.dispose();
    _espressoPriceController.dispose();
    super.dispose();
  }

  void _saveBranchSpecs() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final seating =
        int.tryParse(_seatingController.text.trim()) ??
        _currentCafe.seatingCapacity;
    final spanish =
        double.tryParse(_spanishPriceController.text.trim()) ??
        _currentCafe.spanishLattePrice;
    final v60 =
        double.tryParse(_v60PriceController.text.trim()) ??
        _currentCafe.v60Price;
    final espresso =
        double.tryParse(_espressoPriceController.text.trim()) ??
        _currentCafe.espressoPrice;

    final updatedCafe = _currentCafe.copyWith(
      name: _nameController.text.trim(),
      neighborhood: _selectedNeighborhood,
      address: _addressController.text.trim(),
      openingHours: _hoursController.text.trim(),
      seatingCapacity: seating,
      wifiSpeedTier: _selectedWifiTier,
      hasPowerOutlets: _hasPowerOutlets,
      noiseLevel: _selectedNoiseLevel,
      seatingComfort: _selectedSeatingComfort,
      hasOutdoorSeating: _hasOutdoorSeating,
      hasParking: _hasParking,
      spanishLattePrice: spanish,
      v60Price: v60,
      espressoPrice: espresso,
    );

    CafeRepository().updateCafe(updatedCafe);
    setState(() => _currentCafe = updatedCafe);

    // Also update owner profile record
    final currentUser = AuthService().currentUser;
    if (currentUser != null) {
      AuthService().updateProfile(
        currentUser.copyWith(
          managedCafeName: updatedCafe.name,
          managedNeighborhood: updatedCafe.neighborhood,
        ),
      );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white),
            SizedBox(width: 8),
            Text('Branch specifications updated successfully!'),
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

    return SingleChildScrollView(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 80),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Overview Card
            _buildBranchBanner(context),
            const SizedBox(height: 14),

            // Manage Roastery Menu Card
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
                      builder: (_) => OwnerMenuCrudScreen(
                        cafeId: _currentCafe.id,
                        cafeName: _currentCafe.name,
                      ),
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
                          color: AppTheme.primaryCaramel.withValues(
                            alpha: 0.15,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.restaurant_menu_rounded,
                          color: AppTheme.primaryCaramel,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Manage Roastery Menu',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${_currentCafe.menu.length} items • Add, edit prices & remove drinks',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.textMuted,
                              ),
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
            ),
            const SizedBox(height: 18),

            // Photos Preview Gallery
            _buildPhotosPreview(context),
            const SizedBox(height: 20),

            // Basic Info Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Branch Details',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.deepEspresso,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Branch Name
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Cafe Branch Name',
                        prefixIcon: Icon(
                          Icons.storefront_outlined,
                          color: AppTheme.primaryCaramel,
                        ),
                      ),
                      validator: (val) => (val == null || val.trim().isEmpty)
                          ? 'Branch name cannot be empty'
                          : null,
                    ),
                    const SizedBox(height: 14),

                    // Neighborhood Dropdown
                    DropdownButtonFormField<String>(
                      initialValue: _selectedNeighborhood,
                      decoration: const InputDecoration(
                        labelText: 'Neighborhood',
                        prefixIcon: Icon(
                          Icons.location_on_outlined,
                          color: AppTheme.primaryCaramel,
                        ),
                      ),
                      items: _neighborhoods.map((n) {
                        return DropdownMenuItem(value: n, child: Text(n));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedNeighborhood = val);
                        }
                      },
                    ),
                    const SizedBox(height: 14),

                    // Address
                    TextFormField(
                      controller: _addressController,
                      decoration: const InputDecoration(
                        labelText: 'Full Address',
                        prefixIcon: Icon(
                          Icons.map_outlined,
                          color: AppTheme.primaryCaramel,
                        ),
                      ),
                      validator: (val) => (val == null || val.trim().isEmpty)
                          ? 'Address is required'
                          : null,
                    ),
                    const SizedBox(height: 14),

                    // Opening Hours & Seating
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            controller: _hoursController,
                            decoration: const InputDecoration(
                              labelText: 'Opening Hours',
                              prefixIcon: Icon(
                                Icons.access_time,
                                color: AppTheme.primaryCaramel,
                              ),
                            ),
                            validator: (val) =>
                                (val == null || val.trim().isEmpty)
                                ? 'Hours required'
                                : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: _seatingController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Capacity',
                              prefixIcon: Icon(
                                Icons.event_seat_outlined,
                                color: AppTheme.primaryCaramel,
                              ),
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Required';
                              }
                              if (int.tryParse(val.trim()) == null) {
                                return 'Invalid';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Work & Study Amenities
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Work & Study Amenities',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.deepEspresso,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Broadcast live study environment metrics to prospective explorers.',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 14),

                    // Wi-Fi Speed Tier
                    DropdownButtonFormField<String>(
                      initialValue: _selectedWifiTier,
                      decoration: const InputDecoration(
                        labelText: 'Wi-Fi Speed Tier',
                        prefixIcon: Icon(
                          Icons.wifi,
                          color: AppTheme.primaryCaramel,
                        ),
                      ),
                      items: _wifiTiers.map((tier) {
                        return DropdownMenuItem(value: tier, child: Text(tier));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedWifiTier = val);
                        }
                      },
                    ),
                    const SizedBox(height: 14),

                    // Noise Level
                    DropdownButtonFormField<String>(
                      initialValue: _selectedNoiseLevel,
                      decoration: const InputDecoration(
                        labelText: 'Noise Level',
                        prefixIcon: Icon(
                          Icons.volume_down_outlined,
                          color: AppTheme.primaryCaramel,
                        ),
                      ),
                      items: _noiseLevels.map((lvl) {
                        return DropdownMenuItem(value: lvl, child: Text(lvl));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedNoiseLevel = val);
                        }
                      },
                    ),
                    const SizedBox(height: 10),

                    // Seating Comfort
                    DropdownButtonFormField<String>(
                      key: ValueKey(_selectedSeatingComfort),
                      initialValue: _selectedSeatingComfort,
                      decoration: const InputDecoration(
                        labelText: 'Seating Comfort',
                        prefixIcon: Icon(
                          Icons.chair_outlined,
                          color: AppTheme.primaryCaramel,
                        ),
                      ),
                      items: _seatingComfortLevels.map((level) {
                        return DropdownMenuItem<String>(
                          value: level,
                          child: Text(level),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedSeatingComfort = val);
                        }
                      },
                    ),

                    const SizedBox(height: 14),

                    // Power Outlets Toggle
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Power Outlets at Tables',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Accessible at study benches and booths',
                        style: TextStyle(fontSize: 12),
                      ),
                      value: _hasPowerOutlets,
                      activeThumbColor: AppTheme.primaryCaramel,
                      onChanged: (val) =>
                          setState(() => _hasPowerOutlets = val),
                    ),

                    // Outdoor Seating Toggle
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Outdoor Patio Seating',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Open-air tables available',
                        style: TextStyle(fontSize: 12),
                      ),
                      value: _hasOutdoorSeating,
                      activeThumbColor: AppTheme.primaryCaramel,
                      onChanged: (val) =>
                          setState(() => _hasOutdoorSeating = val),
                    ),

                    // Dedicated Parking Toggle
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Dedicated Customer Parking',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Direct storefront parking lot or valet',
                        style: TextStyle(fontSize: 12),
                      ),
                      value: _hasParking,
                      activeThumbColor: AppTheme.primaryCaramel,
                      onChanged: (val) => setState(() => _hasParking = val),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Live Drink Prices in BHD
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Live Menu Prices (BHD)',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.deepEspresso,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Prices shown to customers on the RoastRadar comparison matrix.',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 14),

                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _spanishPriceController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Spanish Latte',
                              hintText: '2.300',
                            ),
                            validator: (val) => _validatePrice(val),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: _v60PriceController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Specialty V60',
                              hintText: '2.600',
                            ),
                            validator: (val) => _validatePrice(val),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: _espressoPriceController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Espresso',
                              hintText: '1.400',
                            ),
                            validator: (val) => _validatePrice(val),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Save Button
            ElevatedButton.icon(
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Save Branch Specifications'),
              onPressed: _saveBranchSpecs,
            ),
          ],
        ),
      ),
    );
  }

  String? _validatePrice(String? val) {
    if (val == null || val.trim().isEmpty) return 'Required';
    final parsed = double.tryParse(val.trim());
    if (parsed == null || parsed <= 0) return 'Invalid';
    return null;
  }

  Widget _buildBranchBanner(BuildContext context) {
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
            imageUrl: AuthService().currentUser?.profileImageUrl,
            radius: 26,
            isEditable: true,
            onEditTap: () {
              showImagePickerSheet(context, (pickedPath) {
                final currentUser = AuthService().currentUser;
                if (currentUser != null) {
                  AuthService().updateProfile(
                    currentUser.copyWith(profileImageUrl: pickedPath),
                  );
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Owner profile picture updated!'),
                      backgroundColor: AppTheme.successGreen,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              });
            },
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'BRANCH SPECIFICATIONS',
                  style: TextStyle(
                    color: AppTheme.primaryCaramel,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _currentCafe.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                Text(
                  '${_currentCafe.neighborhood} • ${_currentCafe.rating} ★ Rating',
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
    );
  }

  Widget _buildPhotosPreview(BuildContext context) {
    final theme = Theme.of(context);
    final images = _currentCafe.imageUrls;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Branch Atmosphere Photos (${images.length})',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton.icon(
              icon: const Icon(Icons.add_a_photo_outlined, size: 16),
              label: const Text('Add Photo', style: TextStyle(fontSize: 12)),
              onPressed: () {
                showImagePickerSheet(context, (pickedPath) {
                  if (pickedPath.isNotEmpty) {
                    final updatedImages = List<String>.from(
                      _currentCafe.imageUrls,
                    )..insert(0, pickedPath);
                    final updatedCafe = _currentCafe.copyWith(
                      imageUrls: updatedImages,
                    );
                    CafeRepository().updateCafe(updatedCafe);
                    setState(() => _currentCafe = updatedCafe);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Added new photo to branch gallery!'),
                        backgroundColor: AppTheme.successGreen,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                }, showRemoveOption: false);
              },
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 110,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: images.length,
            separatorBuilder: (context, index) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final imgPath = images[index];
              final isNetworkOrWeb = imgPath.startsWith('http') || kIsWeb;

              return ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 160,
                  child: isNetworkOrWeb
                      ? Image.network(
                          imgPath,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, stack) => Container(
                            color: AppTheme.accentFroth,
                            child: const Center(
                              child: Icon(
                                Icons.coffee,
                                color: AppTheme.primaryCaramel,
                              ),
                            ),
                          ),
                        )
                      : Image.file(
                          File(imgPath),
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, stack) => Container(
                            color: AppTheme.accentFroth,
                            child: const Center(
                              child: Icon(
                                Icons.coffee,
                                color: AppTheme.primaryCaramel,
                              ),
                            ),
                          ),
                        ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
