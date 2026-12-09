import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/mock_coffee_data.dart';
import '../../services/comparison_service.dart';

/// Modal bottom sheet allowing multi-parameter filtering of Bahrain specialty cafes.
class SearchFilterSheet extends StatefulWidget {
  const SearchFilterSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const SearchFilterSheet(),
    );
  }

  @override
  State<SearchFilterSheet> createState() => _SearchFilterSheetState();
}

class _SearchFilterSheetState extends State<SearchFilterSheet> {
  late String _neighborhood;
  late double _maxPrice;
  late bool _mustHavePowerOutlets;
  late bool _ultraFastWifiOnly;
  late bool _quietOnly;

  /// Neighborhoods are derived from the live cafe catalog so new branches
  /// appear automatically (plus 'All' as the default).
  late final List<String> _neighborhoods = [
    'All',
    ...MockCoffeeData.mockCafes
        .map((c) => c.neighborhood)
        .toSet()
        .toList()..sort(),
  ];

  @override
  void initState() {
    super.initState();
    final current = ComparisonService().filterCriteria;
    _neighborhood = current.neighborhood;
    _maxPrice = current.maxPrice;
    _mustHavePowerOutlets = current.mustHavePowerOutlets;
    _ultraFastWifiOnly = current.ultraFastWifiOnly;
    _quietOnly = current.quietOnly;
  }

  void _apply() {
    final updated = ComparisonService().filterCriteria.copyWith(
      neighborhood: _neighborhood,
      maxPrice: _maxPrice,
      mustHavePowerOutlets: _mustHavePowerOutlets,
      ultraFastWifiOnly: _ultraFastWifiOnly,
      quietOnly: _quietOnly,
    );
    ComparisonService().updateFilterCriteria(updated);
    Navigator.of(context).pop();
  }

  void _reset() {
    ComparisonService().resetFilterCriteria();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: isDark ? AppTheme.darkMocha : Colors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.only(
          top: 16,
          left: 20,
          right: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.warmBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

            // Sheet Title & Reset
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryCaramel.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.tune_rounded, color: AppTheme.primaryCaramel, size: 20),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          'Filter Specialty Cafes',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: AppTheme.deepEspresso,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: _reset,
                  child: const Text('Reset All', style: TextStyle(color: AppTheme.textMuted)),
                ),
              ],
            ),
            const Divider(height: 20),

            // 1. Neighborhood Filter Chips
            Text(
              'Neighborhood / Area',
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _neighborhoods.map((area) {
                final isSelected = _neighborhood.toLowerCase() == area.toLowerCase();
                return ChoiceChip(
                  label: Text(area),
                  selected: isSelected,
                  selectedColor: AppTheme.primaryCaramel,
                  backgroundColor: isDark ? const Color(0xFF261B14) : const Color(0xFFF5EFEA),
                  side: BorderSide(
                    color: isSelected
                        ? AppTheme.primaryCaramel
                        : (isDark ? Colors.white24 : Colors.black12),
                    width: 1.0,
                  ),
                  labelStyle: TextStyle(
                    color: isSelected
                        ? Colors.white
                        : (isDark ? const Color(0xFFF9F6F0) : const Color(0xFF2B1704)),
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  ),
                  onSelected: (selected) {
                    if (selected) setState(() => _neighborhood = area);
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            // 2. Maximum Drink Price Slider
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Maximum Drink Price',
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.creamOatMilk,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.warmBorder),
                  ),
                  child: Text(
                    '${_maxPrice.toStringAsFixed(3)} BHD',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryCaramel,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Slider(
              value: _maxPrice,
              min: 1.000,
              max: 4.000,
              divisions: 12,
              activeColor: AppTheme.primaryCaramel,
              inactiveColor: AppTheme.warmBorder,
              onChanged: (val) => setState(() => _maxPrice = val),
            ),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('1.000 BHD', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                Text('4.000 BHD', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
              ],
            ),

            const SizedBox(height: 20),

            // 3. Study-Friendliness & Workspace Switches
            Text(
              'Study & Workspace Requirements',
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.power_rounded, color: AppTheme.primaryCaramel),
              title: const Text('Must Have Power Outlets', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              subtitle: const Text('At least 1 accessible outlet per study desk', style: TextStyle(fontSize: 11)),
              value: _mustHavePowerOutlets,
              activeThumbColor: AppTheme.primaryCaramel,
              onChanged: (val) => setState(() => _mustHavePowerOutlets = val),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.wifi_rounded, color: AppTheme.primaryCaramel),
              title: const Text('Ultra-Fast Wi-Fi Only', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              subtitle: const Text('Tested speeds of 150+ Mbps', style: TextStyle(fontSize: 11)),
              value: _ultraFastWifiOnly,
              activeThumbColor: AppTheme.primaryCaramel,
              onChanged: (val) => setState(() => _ultraFastWifiOnly = val),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.volume_down_rounded, color: AppTheme.deepEspresso),
              title: const Text('Quiet Environment Only', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              subtitle: const Text('Ideal for deep focus and reading', style: TextStyle(fontSize: 11)),
              value: _quietOnly,
              activeThumbColor: AppTheme.primaryCaramel,
              onChanged: (val) => setState(() => _quietOnly = val),
            ),

            const SizedBox(height: 22),

            // Apply Button
            ElevatedButton(
              onPressed: _apply,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Apply Filters', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    ),
  );
}
}
