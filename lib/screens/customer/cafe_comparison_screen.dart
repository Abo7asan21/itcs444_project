import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/mock_coffee_data.dart';
import '../../models/cafe_branch.dart';
import '../../services/cafe_repository.dart';
import '../../services/comparison_service.dart';

/// Interactive Side-by-Side Cafe Comparison Screen supporting 2 or 3 cafes,
/// lowest-price highlighting, preset switching, and saved comparison lists.
class CafeComparisonScreen extends StatefulWidget {
  const CafeComparisonScreen({super.key});

  @override
  State<CafeComparisonScreen> createState() => _CafeComparisonScreenState();
}

class _CafeComparisonScreenState extends State<CafeComparisonScreen> {
  final ComparisonService _service = ComparisonService();

  List<CafeBranch> _liveCafes = MockCoffeeData.mockCafes;

  /// Ranks a Wi-Fi tier label: 3 = Ultra, 2 = Fast, 1 = Moderate, 0 = unknown.
  int _wifiSpeedRank(CafeBranch cafe) {
    final tier = cafe.wifiSpeedTier.toLowerCase();
    if (tier.contains('ultra')) return 3;
    if (tier.contains('fast')) return 2;
    if (tier.contains('moderate')) return 1;
    return 0;
  }

  void _showAddCafePicker() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final allCafes = _liveCafes;
    final selectedIds = _service.selectedCafeIds;
    final availableCafes = allCafes
        .where((c) => !selectedIds.contains(c.id))
        .toList();

    if (availableCafes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'All curated cafes are already in the comparison matrix!',
          ),
          backgroundColor: AppTheme.primaryCaramel,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppTheme.darkMocha : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Add Cafe to Compare',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppTheme.creamOatMilk
                            : AppTheme.deepEspresso,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.close,
                        color: isDark ? Colors.white70 : Colors.black54,
                      ),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                Divider(
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
                for (final cafe in availableCafes)
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.primaryCaramel,
                      backgroundImage: cafe.primaryImageUrl.isNotEmpty
                          ? NetworkImage(cafe.primaryImageUrl)
                          : null,
                      child: cafe.primaryImageUrl.isEmpty
                          ? const Icon(Icons.coffee, color: Colors.white, size: 18)
                          : null,
                    ),
                    title: Text(
                      cafe.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: isDark
                            ? AppTheme.creamOatMilk
                            : AppTheme.deepEspresso,
                      ),
                    ),
                    subtitle: Text(
                      '${cafe.neighborhood} • ★ ${cafe.rating}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.white60 : AppTheme.textMuted,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.add_circle_outline,
                      color: AppTheme.primaryCaramel,
                    ),
                    onTap: () {
                      _service.addCafeToCompare(cafe.id);
                      Navigator.pop(ctx);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSaveComparisonDialog() {
    if (_service.selectedCafeIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add at least 1 cafe before saving a comparison list.'),
          backgroundColor: AppTheme.primaryCaramel,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final titleController = TextEditingController();
    final suggestions = [
      'Exam Study Spots',
      'Weekend V60 Hangouts',
      'Quiet Client Meeting Spots',
      'Late Night Chill Spots',
    ];

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Row(
                children: [
                  Icon(
                    Icons.bookmark_add_rounded,
                    color: AppTheme.primaryCaramel,
                  ),
                  SizedBox(width: 8),
                  Text('Save Comparison List'),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Give this comparison a memorable name to reopen it anytime:',
                    style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleController,
                    autofocus: true,
                    maxLength: 40,
                    decoration: const InputDecoration(
                      labelText: 'List Title',
                      hintText: 'e.g. Top Focus Spots in Seef',
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Quick Suggestions:',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: suggestions.map((s) {
                      return InkWell(
                        onTap: () {
                          titleController.text = s;
                          setDialogState(() {});
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.accentFroth,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppTheme.warmBorder),
                          ),
                          child: Text(
                            s,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.deepEspresso,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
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
                    final title = titleController.text.trim().isEmpty
                        ? 'My Saved Comparison'
                        : titleController.text.trim();
                    _service.saveCurrentComparison(title);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Saved "$title" to your comparison lists!',
                        ),
                        backgroundColor: AppTheme.successGreen,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  child: const Text('Save List'),
                ),
              ],
            );
          },
        );
      },
    ).whenComplete(titleController.dispose);
  }

  void _showSavedListsSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppTheme.darkMocha : Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return AnimatedBuilder(
          animation: _service,
          builder: (context, _) {
            final saved = _service.savedLists;
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.bookmarks_rounded,
                              color: AppTheme.primaryCaramel,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'My Saved Lists (${saved.length})',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? AppTheme.creamOatMilk
                                    : AppTheme.deepEspresso,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.close,
                            color: isDark ? Colors.white70 : Colors.black54,
                          ),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    Divider(
                      color: isDark ? Colors.white70 : Colors.black54,
                    ),
                    if (saved.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text(
                            'No saved comparison lists yet.\nTap "Save Comparison" to bookmark your favorite pairs!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: isDark
                                  ? Colors.white60
                                  : AppTheme.textMuted,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      )
                    else
                      for (final list in saved)
                        Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        list.title,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: isDark
                                              ? AppTheme.creamOatMilk
                                              : AppTheme.deepEspresso,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        size: 18,
                                        color: AppTheme.alertRed,
                                      ),
                                      onPressed: () =>
                                          _service.deleteSavedList(list.id),
                                    ),
                                  ],
                                ),
                                if (list.description != null) ...[
                                  Text(
                                    list.description!,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isDark
                                          ? Colors.white60
                                          : AppTheme.textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                ],
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${list.cafeIds.length} Cafes Compared',
                                      style: const TextStyle(
                                        color: AppTheme.primaryCaramel,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      onPressed: () {
                                        _service.loadSavedList(list);
                                        Navigator.pop(ctx);
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Loaded comparison: "${list.title}"',
                                            ),
                                            backgroundColor:
                                                AppTheme.primaryCaramel,
                                            behavior: SnackBarBehavior.floating,
                                          ),
                                        );
                                      },
                                      child: const Text(
                                        'Load Comparison',
                                        style: TextStyle(fontSize: 11),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _service,
      builder: (context, _) {
        return StreamBuilder<List<CafeBranch>>(
          stream: CafeRepository().getCafesStream(),
          initialData: MockCoffeeData.mockCafes,
          builder: (context, snapshot) {
            final allCafes = snapshot.data ?? MockCoffeeData.mockCafes;
            _liveCafes = allCafes;
            final cafes = _service.resolveSelectedCafes(allCafes);

            return SingleChildScrollView(
              padding: const EdgeInsets.only(
                left: 16,
                right: 16,
                top: 14,
                bottom: 80,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header Card
                  _buildTopHeaderCard(context),
                  const SizedBox(height: 14),

                  // Presets and Saved Lists bar
                  _buildPresetsRow(context),
                  const SizedBox(height: 14),

                  // Active Cafe Selection Chips
                  _buildActiveCafeSelectorChips(context, cafes),
                  const SizedBox(height: 16),

                  // Side-by-Side Comparison Matrix (always rendered for 0, 1, 2, or 3 cafes)
                  _buildComparisonMatrix(context, cafes),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTopHeaderCard(BuildContext context) {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryCaramel,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.compare_arrows_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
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
              Row(
                children: [
                  IconButton(
                    tooltip: 'Save This Comparison',
                    icon: const Icon(
                      Icons.bookmark_add_outlined,
                      color: Colors.white,
                    ),
                    onPressed: _showSaveComparisonDialog,
                  ),
                  IconButton(
                    tooltip: 'My Saved Lists',
                    icon: const Icon(
                      Icons.bookmarks_outlined,
                      color: AppTheme.primaryCaramel,
                    ),
                    onPressed: _showSavedListsSheet,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Side-by-Side Specialty Cafe Comparison Tool',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Compare Wi-Fi tiers, power outlets, study noise levels, and drink prices in BHD.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPresetsRow(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          const Text(
            'Presets: ',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(width: 6),
          ActionChip(
            label: const Text('Seef vs. Adliya'),
            onPressed: () =>
                _service.setComparisonPair(['cafe_seef_01', 'cafe_adliya_02']),
          ),
          const SizedBox(width: 6),
          ActionChip(
            label: const Text('Study Spots'),
            onPressed: () =>
                _service.setComparisonPair(['cafe_seef_01', 'cafe_saar_03']),
          ),
          const SizedBox(width: 6),
          ActionChip(
            label: const Text('All 3 Roasters'),
            onPressed: () => _service.setComparisonPair([
              'cafe_seef_01',
              'cafe_adliya_02',
              'cafe_saar_03',
            ]),
          ),
          const SizedBox(width: 6),
          OutlinedButton.icon(
            icon: const Icon(Icons.folder_special_outlined, size: 14),
            label: const Text('My Saved Lists', style: TextStyle(fontSize: 11)),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
            ),
            onPressed: _showSavedListsSheet,
          ),
        ],
      ),
    );
  }

  Widget _buildActiveCafeSelectorChips(
    BuildContext context,
    List<CafeBranch> cafes,
  ) {
    return Row(
      children: [
        Expanded(
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final cafe in cafes)
                Chip(
                  avatar: CircleAvatar(
                    backgroundColor: AppTheme.primaryCaramel,
                    backgroundImage: cafe.primaryImageUrl.isNotEmpty
                        ? NetworkImage(cafe.primaryImageUrl)
                        : null,
                    child: cafe.primaryImageUrl.isEmpty
                        ? const Icon(Icons.coffee, color: Colors.white, size: 14)
                        : null,
                  ),
                  label: Text(
                    cafe.name.split(' ').first,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  deleteIcon: const Icon(Icons.close, size: 14),
                  onDeleted: () => _service.removeCafeFromCompare(cafe.id),
                ),
              if (cafes.length < 3)
                ActionChip(
                  avatar: const Icon(
                    Icons.add,
                    size: 16,
                    color: AppTheme.primaryCaramel,
                  ),
                  label: const Text(
                    'Add Cafe',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.primaryCaramel,
                    ),
                  ),
                  onPressed: _showAddCafePicker,
                ),
              if (cafes.isNotEmpty)
                TextButton.icon(
                  icon: const Icon(Icons.clear_all_rounded, size: 16),
                  label: const Text(
                    'Clear All',
                    style: TextStyle(fontSize: 12),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.alertRed,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: _service.clearComparison,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildComparisonMatrix(BuildContext context, List<CafeBranch> cafes) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bool hasMultiple = cafes.length >= 2;

    // Calculate minimum prices across compared cafes for highlighting best value
    final double? minSpanishPrice = hasMultiple
        ? cafes.map((c) => c.spanishLattePrice).reduce((a, b) => a < b ? a : b)
        : null;
    final double? minV60Price = hasMultiple
        ? cafes.map((c) => c.v60Price).reduce((a, b) => a < b ? a : b)
        : null;
    final double? minEspressoPrice = hasMultiple
        ? cafes.map((c) => c.espressoPrice).reduce((a, b) => a < b ? a : b)
        : null;
    final int? maxSeatingCapacity = hasMultiple
        ? cafes.map((c) => c.seatingCapacity).reduce((a, b) => a > b ? a : b)
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (cafes.isEmpty) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.darkMocha : AppTheme.accentFroth,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark ? AppTheme.mochaBorder : AppTheme.warmBorder,
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.compare_arrows_rounded,
                  color: AppTheme.primaryCaramel,
                  size: 26,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Build Your Side-by-Side Comparison',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: isDark
                              ? AppTheme.creamOatMilk
                              : AppTheme.deepEspresso,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tap "+ Add Cafe" or any empty column slot below to compare up to 3 roasteries.',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? Colors.white60 : AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],

        // ---------------------------------------------------------------------
        // Category 1: Drink Pricing in BHD
        // ---------------------------------------------------------------------
        _buildCategoryCard(
          theme: theme,
          title: 'Drink Pricing in BHD',
          icon: Icons.payments_outlined,
          cafes: cafes,
          rows: [
            _MatrixRow(
              label: 'Spanish Latte',
              values: cafes.map((c) {
                final isLowest = hasMultiple &&
                    (c.spanishLattePrice - minSpanishPrice!).abs() < 0.001;
                return _CellData(
                  text: c.formattedSpanishLatte,
                  isBest: isLowest,
                  badge: isLowest ? 'Best Value' : null,
                );
              }).toList(),
            ),
            _MatrixRow(
              label: 'Specialty V60',
              values: cafes.map((c) {
                final isLowest =
                    hasMultiple && (c.v60Price - minV60Price!).abs() < 0.001;
                return _CellData(
                  text: c.formattedV60,
                  isBest: isLowest,
                  badge: isLowest ? 'Best Value' : null,
                );
              }).toList(),
            ),
            _MatrixRow(
              label: 'Espresso',
              values: cafes.map((c) {
                final isLowest = hasMultiple &&
                    (c.espressoPrice - minEspressoPrice!).abs() < 0.001;
                return _CellData(
                  text: c.formattedEspresso,
                  isBest: isLowest,
                  badge: isLowest ? 'Best Value' : null,
                );
              }).toList(),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // ---------------------------------------------------------------------
        // Category 2: Work & Study Environment
        // ---------------------------------------------------------------------
        _buildCategoryCard(
          theme: theme,
          title: 'Work & Study Environment',
          icon: Icons.laptop_chromebook_rounded,
          cafes: cafes,
          rows: [
            _MatrixRow(
              label: 'Wi-Fi Speed',
              values: cafes.map((c) {
                final isFastest = hasMultiple && cafes.every((other) =>
                    _wifiSpeedRank(c) >= _wifiSpeedRank(other));
                return _CellData(
                  text: c.wifiSpeedTier.split(' ').first,
                  isBest: isFastest,
                  badge: isFastest && _wifiSpeedRank(c) >= 2 ? 'Fastest' : null,
                );
              }).toList(),
            ),
            _MatrixRow(
              label: 'Power Outlets',
              values: cafes.map((c) {
                return _CellData(
                  text: c.hasPowerOutlets ? 'Available' : 'Limited',
                  isBest: hasMultiple && c.hasPowerOutlets,
                );
              }).toList(),
            ),
            _MatrixRow(
              label: 'Noise Level',
              values: cafes.map((c) {
                return _CellData(
                  text: c.noiseLevel,
                  isBest: hasMultiple && c.noiseLevel == 'Quiet',
                );
              }).toList(),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // ---------------------------------------------------------------------
        // Category 3: Seating & Comfort
        // ---------------------------------------------------------------------
        _buildCategoryCard(
          theme: theme,
          title: 'Seating & Comfort',
          icon: Icons.event_seat_rounded,
          cafes: cafes,
          rows: [
            _MatrixRow(
              label: 'Comfort Style',
              values: cafes.map((c) {
                return _CellData(
                  text: c.seatingComfort,
                  isBest: hasMultiple &&
                      c.seatingComfort.toLowerCase().contains('plush'),
                );
              }).toList(),
            ),
            _MatrixRow(
              label: 'Available Zones',
              values: cafes.map((c) {
                return _CellData(
                  text: c.availableSeatingZones.isNotEmpty
                      ? c.availableSeatingZones.join(', ')
                      : 'Main Lounge',
                );
              }).toList(),
            ),
            _MatrixRow(
              label: 'Total Capacity',
              values: cafes.map((c) {
                final isLargest =
                    hasMultiple && c.seatingCapacity == maxSeatingCapacity;
                return _CellData(
                  text: '${c.seatingCapacity} seats',
                  isBest: isLargest,
                  badge: isLargest ? 'Most Spacious' : null,
                );
              }).toList(),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // ---------------------------------------------------------------------
        // Category 4: Convenience & Facilities
        // ---------------------------------------------------------------------
        _buildCategoryCard(
          theme: theme,
          title: 'Convenience & Facilities',
          icon: Icons.store_mall_directory_outlined,
          cafes: cafes,
          rows: [
            _MatrixRow(
              label: 'Neighborhood',
              values: cafes
                  .map((c) => _CellData(text: c.neighborhood))
                  .toList(),
            ),
            _MatrixRow(
              label: 'Operating Hours',
              values: cafes
                  .map((c) => _CellData(text: c.openingHours))
                  .toList(),
            ),
            _MatrixRow(
              label: 'Parking',
              values: cafes.map((c) {
                return _CellData(
                  text: c.hasParking ? 'Dedicated' : 'Street only',
                  isBest: hasMultiple && c.hasParking,
                );
              }).toList(),
            ),
            _MatrixRow(
              label: 'Outdoor Seating',
              values: cafes.map((c) {
                return _CellData(
                  text: c.hasOutdoorSeating ? 'Yes' : 'Indoor only',
                  isBest: hasMultiple && c.hasOutdoorSeating,
                );
              }).toList(),
            ),
            _MatrixRow(
              label: 'Overall Rating',
              values: cafes.map((c) {
                return _CellData(
                  text: '★ ${c.rating.toStringAsFixed(1)}',
                  isBest: hasMultiple && c.rating >= 4.8,
                );
              }).toList(),
            ),
          ],
        ),

        if (cafes.isNotEmpty) ...[
          const SizedBox(height: 20),

          // Save Comparison CTA Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.darkMocha : AppTheme.accentFroth,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? AppTheme.mochaBorder : AppTheme.warmBorder,
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.bookmark_added_rounded,
                  color: AppTheme.primaryCaramel,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Love this comparison set?',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: isDark
                              ? AppTheme.creamOatMilk
                              : AppTheme.deepEspresso,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Save it to your profile to review later or share with study partners.',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? Colors.white60 : AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: _showSaveComparisonDialog,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    minimumSize: Size.zero,
                  ),
                  child: const Text('Save', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCategoryCard({
    required ThemeData theme,
    required String title,
    required IconData icon,
    required List<CafeBranch> cafes,
    required List<_MatrixRow> rows,
  }) {
    final int columnCount = cafes.length >= 2 ? cafes.length : 2;
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category Title
            Row(
              children: [
                Icon(icon, size: 18, color: AppTheme.primaryCaramel),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppTheme.amberCaramel
                        : AppTheme.deepEspresso,
                  ),
                ),
              ],
            ),
            const Divider(height: 16),

            // Cafe Header Names + Empty Select Cafe Placeholders
            Row(
              children: [
                const SizedBox(width: 100), // Metric label spacer
                for (int i = 0; i < columnCount; i++)
                  if (i < cafes.length)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          cafes[i].name,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? AppTheme.creamOatMilk
                                : AppTheme.deepEspresso,
                          ),
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: _showAddCafePicker,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.accentFroth,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppTheme.primaryCaramel.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Text(
                              cafes.length == 1
                                  ? '+ Select Cafe 2 to Compare'
                                  : '+ Select Cafe ${i + 1}',
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryCaramel,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
              ],
            ),
            const SizedBox(height: 10),

            // Rows
            for (final row in rows) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    SizedBox(
                      width: 100,
                      child: Text(
                        row.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white60 : AppTheme.textMuted,
                        ),
                      ),
                    ),
                    for (int i = 0; i < columnCount; i++)
                      if (i < row.values.length)
                        Expanded(child: _buildCellWidget(row.values[i]))
                      else
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: _showAddCafePicker,
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF261B14)
                                    : AppTheme.creamOatMilk.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                '—',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ),
                          ),
                        ),
                  ],
                ),
              ),
              Divider(
                height: 8,
                color: isDark ? AppTheme.mochaBorder : const Color(0xFFF0EAE1),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCellWidget(_CellData cell) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          cell.text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: cell.isBest ? FontWeight.bold : FontWeight.w500,
            color: cell.isBest
                ? (isDark ? AppTheme.amberCaramel : AppTheme.primaryCaramel)
                : (isDark ? AppTheme.creamOatMilk : AppTheme.darkRoast),
          ),
        ),
        if (cell.badge != null) ...[
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: AppTheme.successGreen.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: AppTheme.successGreen.withValues(alpha: 0.4),
                width: 0.8,
              ),
            ),
            child: Text(
              cell.badge!,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: AppTheme.successGreen,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _MatrixRow {
  final String label;
  final List<_CellData> values;
  const _MatrixRow({required this.label, required this.values});
}

class _CellData {
  final String text;
  final bool isBest;
  final String? badge;
  const _CellData({required this.text, this.isBest = false, this.badge});
}
