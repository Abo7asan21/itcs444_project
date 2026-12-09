import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/order_model.dart';
import '../../services/auth_service.dart';
import '../../services/order_service.dart';

class CustomerOrdersScreen extends StatelessWidget {
  const CustomerOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final user = AuthService().currentUser;
    final customerName = user?.name ?? 'Salem Al-Haddad';
    final orderService = OrderService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
      ),
      body: ListenableBuilder(
        listenable: orderService,
        builder: (context, _) {
          return StreamBuilder<List<CafeOrder>>(
            stream: orderService.getOrdersForCustomer(customerName),
            initialData: orderService.getLocalOrdersForCustomer(customerName),
            builder: (context, snapshot) {
              final orders = snapshot.data ?? [];

              if (snapshot.connectionState == ConnectionState.waiting &&
                  orders.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (orders.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 64,
                          color: AppTheme.textMuted.withValues(alpha: 0.45),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No Orders Yet',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Explore a specialty cafe menu to place your first coffee order.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: orders.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return _buildOrderCard(context, orders[index], isDark);
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, CafeOrder order, bool isDark) {
    final statusColor = CafeOrder.statusBadgeColor(order.status);
    final isOnline = order.paymentMethod.toLowerCase().contains('online');
    final payColor = isOnline ? AppTheme.successGreen : const Color(0xFFF57C00);
    const steps = ['Received', 'Preparing', 'Ready', 'Completed'];
    // Unknown statuses (e.g. 'Cancelled') must not light up the progress bar.
    final rawStep = steps.indexOf(order.status);
    final currentStep = rawStep < 0 ? -1 : rawStep.clamp(0, steps.length - 1);

    return Card(
      elevation: 1.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: isDark ? Colors.white12 : AppTheme.warmBorder),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.cafeName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${order.formattedTime} • ${order.id.substring(0, order.id.length > 10 ? 10 : order.id.length)}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: statusColor.withValues(alpha: 0.5)),
                  ),
                  child: Text(
                    order.status,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Live 4-Step Preparation Progress Bar
            Row(
              children: List.generate(steps.length, (i) {
                final reached = currentStep >= 0 && i <= currentStep;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: i < steps.length - 1 ? 6 : 0),
                    child: Column(
                      children: [
                        Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: reached
                                ? statusColor
                                : (isDark ? Colors.white12 : AppTheme.warmBorder),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          steps[i],
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: reached ? FontWeight.bold : FontWeight.normal,
                            color: reached ? statusColor : AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 12),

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

            const Divider(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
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
          ],
        ),
      ),
    );
  }
}
