import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/cafe_branch.dart';
import '../../models/cafe_menu_item.dart';
import '../../services/favorites_service.dart';
import '../../services/order_service.dart';
import 'cart_screen.dart';

class ItemDetailsScreen extends StatefulWidget {
  final CafeBranch cafe;
  final CafeMenuItem item;

  const ItemDetailsScreen({
    super.key,
    required this.cafe,
    required this.item,
  });

  @override
  State<ItemDetailsScreen> createState() => _ItemDetailsScreenState();
}

class _ItemDetailsScreenState extends State<ItemDetailsScreen> {
  final OrderService _orderService = OrderService();
  final FavoritesService _favoritesService = FavoritesService();
  String _selectedSize = 'Small';
  int _quantity = 1;

  static const List<Map<String, String>> _sizes = [
    {'label': 'Small', 'note': 'Base'},
    {'label': 'Medium', 'note': '+ 0.400 BHD'},
    {'label': 'Large', 'note': '+ 0.800 BHD'},
  ];

  double get _unitPrice =>
      widget.item.priceBHD + OrderService.sizeUpcharge(_selectedSize);

  double get _totalPrice => _unitPrice * _quantity;

  /// Toggles the heart icon and shows feedback; the profile gallery
  /// updates reactively through [FavoritesService].
  void _toggleFavorite() {
    final wasAdded = _favoritesService.toggleFavorite(
      cafe: widget.cafe,
      item: widget.item,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          wasAdded
              ? 'Added "${widget.item.name}" to your favorite drinks!'
              : 'Removed "${widget.item.name}" from favorites.',
        ),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final item = widget.item;

    return Scaffold(
      appBar: AppBar(
        title: Text(item.name),
        actions: [
          // Favorite toggle: adds/removes this drink from the customer's
          // "Favorite Specialty Drinks" gallery on the profile screen.
          ListenableBuilder(
            listenable: _favoritesService,
            builder: (context, _) {
              final isFav = _favoritesService.isFavorite(
                item.id,
                cafeId: widget.cafe.id,
              );
              return IconButton(
                tooltip: isFav ? 'Remove from Favorites' : 'Add to Favorites',
                onPressed: _toggleFavorite,
                icon: Icon(
                  isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: isFav ? AppTheme.alertRed : null,
                ),
              );
            },
          ),
          ListenableBuilder(
            listenable: _orderService,
            builder: (context, _) {
              final count = _orderService.cartCount;
              return IconButton(
                tooltip: 'View Cart',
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
                  child: const Icon(Icons.shopping_bag_outlined),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Item Image Banner
            AspectRatio(
              aspectRatio: 16 / 10,
              child: Image.network(
                item.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, error, stack) => Container(
                  color: AppTheme.accentFroth,
                  child: const Center(
                    child: Icon(Icons.coffee, size: 48, color: AppTheme.primaryCaramel),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category & Cafe Subtitle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryCaramel.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          item.category,
                          style: const TextStyle(
                            color: AppTheme.primaryCaramel,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        '${_unitPrice.toStringAsFixed(3)} BHD',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryCaramel,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  Text(
                    item.name,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Prepared at ${widget.cafe.name} • Origin: ${item.beanOrigin}',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),

                  Text(
                    item.description,
                    style: theme.textTheme.bodyMedium,
                  ),

                  if (item.tastingNotes.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      'Tasting Notes',
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: item.tastingNotes.map((note) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF261B14) : AppTheme.creamOatMilk,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isDark ? Colors.white24 : AppTheme.warmBorder,
                            ),
                          ),
                          child: Text(
                            note,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isDark ? AppTheme.creamOatMilk : AppTheme.deepEspresso,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],

                  const SizedBox(height: 22),
                  const Divider(),
                  const SizedBox(height: 12),

                  // Size Selector
                  Text(
                    'Select Cup Size',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: _sizes.map((sizeOption) {
                      final label = sizeOption['label']!;
                      final note = sizeOption['note']!;
                      final isSelected = _selectedSize == label;

                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ChoiceChip(
                            label: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(label, style: const TextStyle(fontSize: 12)),
                                Text(
                                  note,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: isSelected
                                        ? Colors.white.withValues(alpha: 0.9)
                                        : (isDark ? Colors.white60 : AppTheme.textMuted),
                                  ),
                                ),
                              ],
                            ),
                            selected: isSelected,
                            selectedColor: AppTheme.primaryCaramel,
                            backgroundColor: isDark ? const Color(0xFF261B14) : const Color(0xFFF5EFEA),
                            side: BorderSide(
                              color: isSelected
                                  ? AppTheme.primaryCaramel
                                  : (isDark ? Colors.white24 : Colors.black12),
                            ),
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : (isDark ? AppTheme.creamOatMilk : AppTheme.deepEspresso),
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            ),
                            onSelected: (selected) {
                              if (selected) setState(() => _selectedSize = label);
                            },
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 22),

                  // Quantity Selector
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Quantity',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: isDark ? AppTheme.darkMocha : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark ? AppTheme.mochaBorder : AppTheme.warmBorder,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_rounded, size: 18),
                              onPressed: _quantity > 1
                                  ? () => setState(() => _quantity--)
                                  : null,
                            ),
                            Text(
                              '$_quantity',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_rounded, size: 18),
                              onPressed: _quantity < 20
                                  ? () => setState(() => _quantity++)
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkMocha : Colors.white,
          border: Border(
            top: BorderSide(color: isDark ? AppTheme.mochaBorder : AppTheme.warmBorder),
          ),
        ),
        child: SafeArea(
          top: false,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
            label: Text('Add to Cart • ${_totalPrice.toStringAsFixed(3)} BHD'),
            onPressed: () {
              final switchingCafe = _orderService.cartCafeId != null &&
                  _orderService.cartCafeId != widget.cafe.id &&
                  _orderService.cartItems.isNotEmpty;
              void doAdd() {
                _orderService.addToCart(
                  cafe: widget.cafe,
                  item: widget.item,
                  size: _selectedSize,
                  quantity: _quantity,
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Added $_quantity × ${item.name} ($_selectedSize) to cart!'),
                    backgroundColor: AppTheme.successGreen,
                    behavior: SnackBarBehavior.floating,
                    action: SnackBarAction(
                      label: 'View Cart',
                      textColor: Colors.white,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const CartScreen()),
                        );
                      },
                    ),
                  ),
                );
              }
              if (switchingCafe) {
                showDialog(
                  context: context,
                  builder: (dialogCtx) => AlertDialog(
                    title: const Text('Start a New Cart?'),
                    content: Text(
                      'Your cart has items from ${_orderService.cartCafeName}. '
                      'Adding ${item.name} will clear it — orders are per cafe.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogCtx),
                        child: const Text('Keep Old Cart'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(dialogCtx);
                          doAdd();
                        },
                        child: const Text('New Cart'),
                      ),
                    ],
                  ),
                );
                return;
              }
              doAdd();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Added $_quantity × ${item.name} ($_selectedSize) to cart!'),
                  backgroundColor: AppTheme.successGreen,
                  behavior: SnackBarBehavior.floating,
                  action: SnackBarAction(
                    label: 'View Cart',
                    textColor: Colors.white,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CartScreen()),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
