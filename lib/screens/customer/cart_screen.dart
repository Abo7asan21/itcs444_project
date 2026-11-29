import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/order_model.dart';
import '../../services/auth_service.dart';
import '../../services/order_service.dart';
import '../../widgets/animated_success_dialog.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final OrderService _orderService = OrderService();
  String _paymentMethod = 'Online Payment';
  bool _isPlacingOrder = false;

  Future<void> _placeOrder() async {
    if (_orderService.cartItems.isEmpty || _orderService.cartCafeId == null) {
      return;
    }

    setState(() => _isPlacingOrder = true);
    final user = AuthService().currentUser;

    final order = CafeOrder(
      id: 'ord_${DateTime.now().millisecondsSinceEpoch}',
      cafeId: _orderService.cartCafeId!,
      cafeName: _orderService.cartCafeName ?? 'Roast Craft Coffee Roasters',
      customerName: user?.name ?? 'Salem Al-Haddad',
      customerPhone: user?.phone ?? '39123456',
      items: List<OrderItem>.from(_orderService.cartItems),
      totalAmountBHD: _orderService.cartTotalBHD,
      paymentMethod: _paymentMethod,
      status: 'Received',
      createdAt: DateTime.now(),
    );

    try {
      await _orderService.placeOrder(order);
      if (!mounted) return;
      setState(() => _isPlacingOrder = false);

      showAnimatedSuccessDialog(
        context,
        title: 'Order Placed!',
        message: 'Your order at ${order.cafeName} has been sent to the barista.',
        buttonText: 'Awesome!',
        details: [
          _buildSummaryRow('Order ID', order.id.substring(0, 12)),
          _buildSummaryRow('Payment', order.paymentMethod),
          _buildSummaryRow('Total', order.formattedTotal),
        ],
        onConfirmed: () {
          if (mounted) Navigator.pop(context);
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isPlacingOrder = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not place order: $e'),
          backgroundColor: AppTheme.alertRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isBold ? 14 : 12,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isBold ? null : AppTheme.textMuted,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isBold ? 15 : 12,
              fontWeight: FontWeight.bold,
              color: isBold ? AppTheme.primaryCaramel : null,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Coffee Cart'),
        actions: [
          ListenableBuilder(
            listenable: _orderService,
            builder: (context, _) {
              if (_orderService.cartItems.isEmpty) return const SizedBox.shrink();
              return TextButton(
                onPressed: _orderService.clearCart,
                child: const Text('Clear', style: TextStyle(color: AppTheme.alertRed)),
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _orderService,
        builder: (context, _) {
          final items = _orderService.cartItems;

          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.shopping_bag_outlined, size: 60, color: AppTheme.textMuted),
                    const SizedBox(height: 14),
                    Text(
                      'Your Cart is Empty',
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Explore a specialty roastery and tap any drink or pastry to customize your order.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Cafe Order Banner
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.deepEspresso,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.storefront_rounded, color: AppTheme.primaryCaramel),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'PREPARING AT',
                              style: TextStyle(
                                color: AppTheme.primaryCaramel,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              _orderService.cartCafeName ?? 'Specialty Roastery',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Cart Items
                Text(
                  'Order Items (${_orderService.cartCount})',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                for (int i = 0; i < items.length; i++) ...[
                  _buildCartItemCard(items[i], i, isDark),
                  const SizedBox(height: 10),
                ],

                const SizedBox(height: 16),

                // Payment Method Selector
                Text(
                  'Payment Method',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      _buildPaymentOption(
                        title: 'Pay Online',
                        subtitle: 'Debit / Credit Card or Apple Pay',
                        icon: Icons.credit_card_rounded,
                        value: 'Online Payment',
                      ),
                      const Divider(height: 1),
                      _buildPaymentOption(
                        title: 'Pay in Branch upon Receipt',
                        subtitle: 'Cash or Card at the barista counter',
                        icon: Icons.point_of_sale_rounded,
                        value: 'Pay in Branch upon Receipt',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Checkout Summary
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Checkout Summary',
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        _buildSummaryRow(
                          'Subtotal',
                          '${_orderService.cartSubtotalBHD.toStringAsFixed(3)} BHD',
                        ),
                        _buildSummaryRow(
                          'VAT (10% Bahrain)',
                          '${_orderService.cartVatBHD.toStringAsFixed(3)} BHD',
                        ),
                        const Divider(height: 18),
                        _buildSummaryRow(
                          'Total Amount',
                          '${_orderService.cartTotalBHD.toStringAsFixed(3)} BHD',
                          isBold: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: _orderService,
        builder: (context, _) {
          if (_orderService.cartItems.isEmpty) return const SizedBox.shrink();
          return Container(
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
                icon: _isPlacingOrder
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.check_circle_outline, size: 18),
                label: Text(
                  _isPlacingOrder
                      ? 'Placing Order...'
                      : 'Place Order • ${_orderService.cartTotalBHD.toStringAsFixed(3)} BHD',
                ),
                onPressed: _isPlacingOrder ? null : _placeOrder,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPaymentOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required String value,
  }) {
    final isSelected = _paymentMethod == value;
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? AppTheme.primaryCaramel : AppTheme.textMuted,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        ),
      ),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11)),
      trailing: Icon(
        isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
        color: isSelected ? AppTheme.primaryCaramel : AppTheme.textMuted,
      ),
      onTap: () => setState(() => _paymentMethod = value),
    );
  }

  Widget _buildCartItemCard(OrderItem item, int index, bool isDark) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: item.imageUrl.isNotEmpty
                  ? Image.network(
                      item.imageUrl,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      errorBuilder: (_, error, stack) => Container(
                        width: 56,
                        height: 56,
                        color: AppTheme.accentFroth,
                        child: const Icon(Icons.coffee, color: AppTheme.primaryCaramel),
                      ),
                    )
                  : Container(
                      width: 56,
                      height: 56,
                      color: AppTheme.accentFroth,
                      child: const Icon(Icons.coffee, color: AppTheme.primaryCaramel),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.itemName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  Text(
                    'Size: ${item.size} • ${item.formattedUnitPrice}',
                    style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.formattedLineTotal,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: AppTheme.primaryCaramel,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline, size: 20),
                  onPressed: () => _orderService.updateCartItemQuantity(index, -1),
                ),
                Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, size: 20),
                  onPressed: () => _orderService.updateCartItemQuantity(index, 1),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
