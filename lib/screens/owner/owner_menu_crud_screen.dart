import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/cafe_branch.dart';
import '../../models/cafe_menu_item.dart';
import '../../services/auth_service.dart';
import '../../services/cafe_repository.dart';

class OwnerMenuCrudScreen extends StatefulWidget {
  final String cafeId;
  final String cafeName;

  const OwnerMenuCrudScreen({
    super.key,
    required this.cafeId,
    required this.cafeName,
  });

  @override
  State<OwnerMenuCrudScreen> createState() => _OwnerMenuCrudScreenState();
}

class _OwnerMenuCrudScreenState extends State<OwnerMenuCrudScreen> {
  static const List<String> _categories = [
    'Pour-Over (V60)',
    'Espresso Bar',
    'Signature Drinks',
    'Pastries',
  ];

  static const String _defaultImageUrl =
      'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?w=600';

  final CafeRepository _cafeRepo = CafeRepository();

  String get _effectiveCafeId {
    if (widget.cafeId.isNotEmpty) return widget.cafeId;
    final managed = AuthService().currentUser?.managedCafeId;
    if (managed != null && managed.isNotEmpty) return managed;
    return 'cafe_seef_01';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Roastery Menu Manager', style: TextStyle(fontSize: 17)),
            Text(
              widget.cafeName,
              style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primaryCaramel,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Menu Item'),
        onPressed: () => _openMenuItemDialog(context),
      ),
      body: StreamBuilder<CafeBranch?>(
        stream: _cafeRepo.getCafeStream(_effectiveCafeId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final menu = snapshot.data?.menu ?? const <CafeMenuItem>[];

          if (menu.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.restaurant_menu_rounded,
                      size: 64,
                      color: AppTheme.textMuted.withValues(alpha: 0.45),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No Menu Items Yet',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Tap "Add Menu Item" below to publish your first specialty drink or pastry.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                    ),
                  ],
                ),
              ),
            );
          }

          final grouped = <String, List<CafeMenuItem>>{};
          for (final cat in _categories) {
            final items = menu.where((i) => i.category == cat).toList();
            if (items.isNotEmpty) grouped[cat] = items;
          }
          final extra = menu.where((i) => !_categories.contains(i.category)).toList();
          if (extra.isNotEmpty) grouped['Other'] = extra;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              for (final entry in grouped.entries) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 8, top: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        entry.key,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${entry.value.length} items',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.primaryCaramel,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                for (final item in entry.value)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _buildMenuItemCard(context, item, isDark),
                  ),
                const SizedBox(height: 10),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildMenuItemCard(
    BuildContext context,
    CafeMenuItem item,
    bool isDark,
  ) {
    return Card(
      elevation: 1.2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: isDark ? Colors.white12 : AppTheme.warmBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.beanOrigin,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.primaryCaramel,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  item.formattedPrice,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppTheme.primaryCaramel,
                  ),
                ),
              ],
            ),
            if (item.tastingNotes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: item.tastingNotes
                    .map(
                      (note) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF261B14)
                              : AppTheme.creamOatMilk,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          note,
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Edit'),
                  onPressed: () => _openMenuItemDialog(context, existing: item),
                ),
                const SizedBox(width: 6),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.alertRed,
                  ),
                  icon: const Icon(Icons.delete_outline_rounded, size: 16),
                  label: const Text('Delete'),
                  onPressed: () => _confirmDelete(context, item),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openMenuItemDialog(
    BuildContext context, {
    CafeMenuItem? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final priceCtrl = TextEditingController(
      text: existing != null ? existing.priceBHD.toStringAsFixed(3) : '',
    );
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final originCtrl = TextEditingController(text: existing?.beanOrigin ?? '');
    final notesCtrl = TextEditingController(
      text: existing != null ? existing.tastingNotes.join(', ') : '',
    );
    final imageCtrl = TextEditingController(
      text: existing?.imageUrl ?? _defaultImageUrl,
    );
    String selectedCategory = _categories.contains(existing?.category)
        ? existing!.category
        : _categories.first;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                existing == null ? 'Add Menu Item' : 'Edit Menu Item',
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Item Name',
                          hintText: 'e.g., Costa Rica Honey Process',
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        initialValue: selectedCategory,
                        decoration: const InputDecoration(labelText: 'Category'),
                        items: _categories
                            .map(
                              (c) => DropdownMenuItem(value: c, child: Text(c)),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() => selectedCategory = val);
                          }
                        },
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: priceCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Price (BHD)',
                          hintText: '2.400',
                        ),
                        validator: (v) {
                          final parsed = double.tryParse(v?.trim() ?? '');
                          if (parsed == null || parsed <= 0) {
                            return 'Enter a valid BHD price';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: descCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: originCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Bean Origin',
                          hintText: 'e.g., Costa Rica Tarrazu',
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: notesCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Tasting Notes (comma-separated)',
                          hintText: 'Honey, Red Apple, Jasmine',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: imageCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Image URL',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState?.validate() ?? false) {
                      Navigator.pop(dialogContext, true);
                    }
                  },
                  child: const Text('Save Item'),
                ),
              ],
            );
          },
        );
      },
    );

    if (saved != true || !mounted) return;

    final notes = notesCtrl.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final item = CafeMenuItem(
      id: existing?.id ?? 'menu_${DateTime.now().millisecondsSinceEpoch}',
      name: nameCtrl.text.trim(),
      category: selectedCategory,
      priceBHD: double.parse(priceCtrl.text.trim()),
      description: descCtrl.text.trim(),
      beanOrigin: originCtrl.text.trim(),
      tastingNotes: notes,
      imageUrl: imageCtrl.text.trim().isEmpty
          ? _defaultImageUrl
          : imageCtrl.text.trim(),
    );

    try {
      if (existing == null) {
        await _cafeRepo.addMenuItem(_effectiveCafeId, item);
      } else {
        await _cafeRepo.updateMenuItem(_effectiveCafeId, item);
      }

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existing == null
                ? 'Added ${item.name} to menu!'
                : 'Updated ${item.name}!',
          ),
          backgroundColor: AppTheme.successGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save menu item: $e'),
          backgroundColor: AppTheme.alertRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _confirmDelete(BuildContext context, CafeMenuItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Menu Item'),
          content: Text('Remove "${item.name}" from your roastery menu?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: AppTheme.alertRed),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;
    await _cafeRepo.deleteMenuItem(_effectiveCafeId, item.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Removed ${item.name} from menu.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
