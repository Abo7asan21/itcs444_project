import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/order_model.dart';
import '../../services/order_service.dart';

class OwnerOrdersScreen extends StatefulWidget {
  final String cafeId;
  final String cafeName;

  const OwnerOrdersScreen({
    super.key,
    this.cafeId = 'cafe_seef_01',
    this.cafeName = 'Roast Craft Coffee Roasters',
  });

  @override
  State<OwnerOrdersScreen> createState() => _OwnerOrdersScreenState();
}

class _OwnerOrdersScreenState extends State<OwnerOrdersScreen> {
  final OrderService _orderService = OrderService();
  String _selectedStatusFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ListenableBuilder(
      listenable: _orderService,
      builder: (context, _) {
        return StreamBuilder<List<CafeOrder>>(
          stream: _orderService.getOrdersForCafe(widget.cafeId),
          initialData: _orderService.getLocalOrdersForCafe(widget.cafeId),
          builder: (context, snapshot) {
            final allOrders = snapshot.data ?? const <CafeOrder>[];
            final filteredOrders = _selectedStatusFilter == 'All'
                ? allOrders
                : allOrders.where((o) => o.status == _selectedStatusFilter).toList();

            final activeCount = allOrders.where((o) => o.status != 'Completed').length;

            return SingleChildScrollView(
              padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 80),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header Banner
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.deepEspresso,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryCaramel,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.receipt_long_rounded, color: Colors.white, size: 26),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'ORDERS & KITCHEN QUEUE',
                                style: TextStyle(
                                  color: AppTheme.primaryCaramel,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.cafeName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                '$activeCount Active Order${activeCount == 1 ? '' : 's'} • ${allOrders.length} Total',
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
                  const SizedBox(height: 16),

                  // Status Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['All', 'Received', 'Preparing', 'Ready', 'Completed'].map((status) {
                        final isSelected = _selectedStatusFilter == status;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(status),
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
                              fontSize: 12,
                            ),
                            onSelected: (selected) {
                              if (selected) setState(() => _selectedStatusFilter = status);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 14),

                  if (filteredOrders.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: isDark ? AppTheme.darkMocha : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: isDark ? AppTheme.mochaBorder : AppTheme.warmBorder),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.coffee_maker_outlined, size: 42, color: AppTheme.textMuted),
                          SizedBox(height: 8),
                          Text(
                            'No incoming orders yet',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Customer drink and pastry orders will appear here in real time.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                          ),
                        ],
                      ),
                    )
                  else
                    for (final order in filteredOrders) ...[
                      _buildOrderCard(context, order, isDark),
                      const SizedBox(height: 12),
                    ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildOrderCard(BuildContext context, CafeOrder order, bool isDark) {
    final badgeColor = CafeOrder.statusBadgeColor(order.status);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Customer & Status Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(Icons.person_rounded, size: 16, color: AppTheme.primaryCaramel),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${order.customerName} • ${order.formattedTime}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: badgeColor.withValues(alpha: 0.5)),
                  ),
                  child: Text(
                    order.status,
                    style: TextStyle(
                      color: badgeColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Payment Method Badge & Total
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Builder(
                  builder: (context) {
                    final isOnline = order.paymentMethod.toLowerCase().contains('online');
                    final payColor = isOnline ? AppTheme.successGreen : const Color(0xFFF57C00);
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: payColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: payColor.withValues(alpha: 0.45)),
                      ),
                      child: Text(
                        order.paymentMethod,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: payColor,
                        ),
                      ),
                    );
                  },
                ),
                Text(
                  order.formattedTotal,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppTheme.primaryCaramel,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Items List
            for (final item in order.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${item.quantity}× ${item.itemName} (${item.size})',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    Text(
                      item.formattedLineTotal,
                      style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 8),

            // Barista Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (order.status == 'Received')
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF57C00),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.coffee_maker_rounded, size: 15),
                    label: const Text('Start Preparing', style: TextStyle(fontSize: 12)),
                    onPressed: () => _orderService.updateOrderStatus(order.id, 'Preparing'),
                  )
                else if (order.status == 'Preparing')
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7B1FA2),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.notifications_active_rounded, size: 15),
                    label: const Text('Mark as Ready', style: TextStyle(fontSize: 12)),
                    onPressed: () => _orderService.updateOrderStatus(order.id, 'Ready'),
                  )
                else if (order.status == 'Ready')
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.successGreen,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.check_circle_outline, size: 15),
                    label: const Text('Complete Order', style: TextStyle(fontSize: 12)),
                    onPressed: () => _orderService.updateOrderStatus(order.id, 'Completed'),
                  )
                else
                  const Text(
                    'Order Completed',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.successGreen,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
