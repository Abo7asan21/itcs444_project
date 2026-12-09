import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/booking_and_pass_models.dart';
import '../../models/financial_and_review_models.dart';
import '../../models/order_model.dart';
import '../../services/booking_service.dart';
import '../../services/financial_and_review_service.dart';
import '../../services/order_service.dart';
import '../../services/pass_lifecycle_service.dart';
import '../../widgets/animated_counter_text.dart';

class FinancialAnalyticsScreen extends StatefulWidget {
  final String cafeId;
  final String cafeName;

  const FinancialAnalyticsScreen({
    super.key,
    this.cafeId = 'cafe_seef_01',
    this.cafeName = 'Roast Craft Coffee Roasters',
  });

  @override
  State<FinancialAnalyticsScreen> createState() => _FinancialAnalyticsScreenState();
}

class _FinancialAnalyticsScreenState extends State<FinancialAnalyticsScreen> {
  final FinancialAndReviewService _service = FinancialAndReviewService();
  String _selectedStatusFilter = 'All';
  int _selectedBarIndex = 5; // Default to the latest month

  /// Short month label for the current calendar month (e.g. 'DEC 2026').
  String get _currentMonthLabel {
    final now = DateTime.now();
    const months = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
    ];
    return '${months[now.month - 1]} ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Financial & Revenue Hub'),
        actions: [
          IconButton(
            tooltip: 'Log New Expense',
            icon: const Icon(Icons.add_chart_rounded, color: AppTheme.primaryCaramel),
            onPressed: () => _showLogExpenseDialog(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primaryCaramel,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.receipt_long_rounded),
        label: const Text('Log Expense'),
        onPressed: () => _showLogExpenseDialog(context),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          _service,
          BookingService(),
          PassLifecycleService(),
          OrderService(),
        ]),
        builder: (context, _) {
          return StreamBuilder<List<ExpenseTransaction>>(
            stream: _service.streamExpensesForCafe(widget.cafeId),
            initialData: _service.allExpenses.where((e) => e.cafeId == widget.cafeId).toList(),
            builder: (context, expensesSnap) {
              return StreamBuilder<List<TableBooking>>(
                stream: BookingService().streamBookingsForCafe(widget.cafeId),
                initialData: BookingService().getBookingsForCafe(widget.cafeId),
                builder: (context, bookingsSnap) {
                  return StreamBuilder<List<CustomerPassSubscription>>(
                    stream: PassLifecycleService().streamPassesForCafe(widget.cafeId),
                    initialData: PassLifecycleService().getPassesForCafe(widget.cafeId),
                    builder: (context, passesSnap) {
                      return StreamBuilder<List<CoffeePassOffering>>(
                        stream: BookingService().streamPassOfferingsForCafe(widget.cafeId),
                        initialData: BookingService().getPassOfferingsForCafe(widget.cafeId),
                        builder: (context, offeringsSnap) {
                          return StreamBuilder<List<CafeOrder>>(
                            stream: OrderService().getOrdersForCafe(widget.cafeId),
                            initialData: OrderService().getLocalOrdersForCafe(widget.cafeId),
                            builder: (context, ordersSnap) {
                              final allCafeExpenses = expensesSnap.data ?? const <ExpenseTransaction>[];
                              final allBookings = bookingsSnap.data ?? const <TableBooking>[];
                              final allPasses = passesSnap.data ?? const <CustomerPassSubscription>[];
                              final allOfferings = offeringsSnap.data ?? const <CoffeePassOffering>[];
                              final allOrders = ordersSnap.data ?? const <CafeOrder>[];

                              final stats = FinancialAndReviewService.computeBranchFinancials(
                                bookings: allBookings,
                                passes: allPasses,
                                offerings: allOfferings,
                                expenses: allCafeExpenses,
                                orders: allOrders,
                              );

                          final filteredExpenses = _selectedStatusFilter == 'All'
                              ? allCafeExpenses
                              : allCafeExpenses
                                  .where((e) => e.status.displayName.toLowerCase() == _selectedStatusFilter.toLowerCase())
                                  .toList();
                          final monthlyPoints = stats.monthlyPoints;

          return SingleChildScrollView(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 96),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Revenue Summary Header
                _buildRevenueSummaryHeader(context, stats),
                const SizedBox(height: 14),

                // 3 Breakdown Cards
                Row(
                  children: [
                    Expanded(
                      child: _buildBreakdownCard(
                        icon: Icons.card_membership_rounded,
                        label: 'Passes',
                        amount: _formatBHD(stats.passesRevenue),
                        color: AppTheme.primaryCaramel,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildBreakdownCard(
                        icon: Icons.table_restaurant_rounded,
                        label: 'Bookings',
                        amount: _formatBHD(stats.bookingsRevenue),
                        color: AppTheme.deepEspresso,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildBreakdownCard(
                        icon: Icons.local_cafe_rounded,
                        label: 'Walk-ins',
                        amount: _formatBHD(stats.walkInsRevenue),
                        color: AppTheme.successGreen,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // 2. Visual 6-Month Revenue Bar Chart
                _buildRevenueBarChart(theme, monthlyPoints),
                const SizedBox(height: 22),

                // 3. Operational Expenses & Inflow Tracker
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Operational Expenses',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.deepEspresso,
                        ),
                      ),
                    ),
                    Text(
                      'Total: ${_formatBHD(stats.totalExpenses)}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.alertRed,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['All', 'Paid', 'Pending', 'Overdue'].map((status) {
                      final isSelected = _selectedStatusFilter == status;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(status),
                          selected: isSelected,
                          selectedColor: AppTheme.primaryCaramel,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : AppTheme.deepEspresso,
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
                const SizedBox(height: 12),

                if (filteredExpenses.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppTheme.darkMocha
                          : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.warmBorder),
                    ),
                    child: Center(
                      child: Text(
                        _selectedStatusFilter == 'All'
                            ? 'No expenses logged yet'
                            : 'No $_selectedStatusFilter expenses recorded.',
                        style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
                      ),
                    ),
                  )
                else
                  for (final expense in filteredExpenses) ...[
                    _buildExpenseCard(expense),
                    const SizedBox(height: 10),
                  ],
              ],
            ),
          );
                            },
                          );
                        },
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  String _formatBHD(double amount) {
    final fixed = amount.toStringAsFixed(3);
    final parts = fixed.split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return '$intPart.${parts[1]} BHD';
  }

  Widget _buildRevenueSummaryHeader(BuildContext context, BranchFinancialStats stats) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.deepEspresso,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppTheme.deepEspresso.withValues(alpha: 0.18),
            blurRadius: 12,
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
              Expanded(
                child: Text(
                  '${widget.cafeName.toUpperCase()} • $_currentMonthLabel',
                  style: const TextStyle(
                    color: AppTheme.primaryCaramel,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.6,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.successGreen.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.successGreen.withValues(alpha: 0.6)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.trending_up_rounded, color: Color(0xFF81C784), size: 14),
                    const SizedBox(width: 4),
                    Text(
                      stats.growthLabel,
                      style: const TextStyle(
                        color: Color(0xFF81C784),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Total Gross Revenue',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 2),
          AnimatedCounterText(
            targetValue: stats.totalGrossRevenue,
            decimalPlaces: 3,
            formatWithCommas: true,
            suffix: ' BHD',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Est. Net Profit: ${_formatBHD(stats.netProfit)}',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownCard({
    required IconData icon,
    required String label,
    required String amount,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppTheme.darkMocha
            : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.warmBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amount,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueBarChart(ThemeData theme, List<MonthlyRevenuePoint> points) {
    final maxRevenue = points.fold<double>(1.0, (m, p) => p.revenueBHD > m ? p.revenueBHD : m);
    final selectedPoint = points[_selectedBarIndex.clamp(0, points.length - 1)];

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.warmBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '6-Month Revenue Trend',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.deepEspresso,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.creamOatMilk,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.warmBorder),
                  ),
                  child: Text(
                    '${selectedPoint.month}: ${selectedPoint.revenueBHD.toStringAsFixed(0)} BHD',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryCaramel,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Tap any month bar to inspect gross revenue in BHD',
              style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 18),

            // Custom Bar Chart
            SizedBox(
              height: 170,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(points.length, (index) {
                  final point = points[index];
                  final ratio = (point.revenueBHD / maxRevenue).clamp(0.15, 1.0);
                  final isSelected = index == _selectedBarIndex;

                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedBarIndex = index),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              point.revenueBHD.toStringAsFixed(0),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                color: isSelected ? AppTheme.primaryCaramel : AppTheme.textMuted,
                              ),
                            ),
                            const SizedBox(height: 4),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              height: 118 * ratio,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppTheme.primaryCaramel
                                    : AppTheme.deepEspresso.withValues(alpha: 0.78),
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: AppTheme.primaryCaramel.withValues(alpha: 0.35),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              point.month,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                color: isSelected ? AppTheme.deepEspresso : AppTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpenseCard(ExpenseTransaction expense) {
    final badgeColor = expense.status.badgeColor;

    return Card(
      elevation: 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppTheme.warmBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.creamOatMilk,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(_categoryIcon(expense.category), color: AppTheme.primaryCaramel, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    expense.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: AppTheme.deepEspresso,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${expense.category} • ${expense.invoiceNumber} • ${expense.formattedDate}',
                    style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        expense.formattedAmount,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: AppTheme.darkRoast,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: badgeColor.withValues(alpha: 0.5)),
                        ),
                        child: Text(
                          expense.status.displayName,
                          style: TextStyle(
                            color: badgeColor,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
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
    );
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Coffee Beans':
        return Icons.coffee_rounded;
      case 'Dairy & Milk':
        return Icons.local_drink_rounded;
      case 'Packaging':
        return Icons.inventory_2_outlined;
      case 'Equipment':
        return Icons.coffee_maker_outlined;
      default:
        return Icons.receipt_long_rounded;
    }
  }

  void _showLogExpenseDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    String selectedCategory = FinancialAndReviewService.expenseCategories.first;
    ExpenseStatus selectedStatus = ExpenseStatus.pending;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              title: const Text(
                'Log Operational Expense',
                style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.deepEspresso),
              ),
              content: SizedBox(
                width: 320,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: titleController,
                          decoration: const InputDecoration(
                            labelText: 'Expense / Invoice Title',
                            hintText: 'e.g., Espresso Grinder Burrs',
                          ),
                          validator: (val) =>
                              val == null || val.trim().isEmpty ? 'Title is required' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: amountController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Amount (BHD)',
                            hintText: '75.000',
                          ),
                          validator: (val) {
                            final parsed = double.tryParse(val ?? '');
                            if (parsed == null || parsed <= 0) return 'Enter a valid BHD amount';
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: selectedCategory,
                          decoration: const InputDecoration(labelText: 'Category'),
                          items: FinancialAndReviewService.expenseCategories.map((cat) {
                            return DropdownMenuItem(value: cat, child: Text(cat));
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setDialogState(() => selectedCategory = val);
                          },
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<ExpenseStatus>(
                          initialValue: selectedStatus,
                          decoration: const InputDecoration(labelText: 'Payment Status'),
                          items: ExpenseStatus.values.map((status) {
                            return DropdownMenuItem(
                              value: status,
                              child: Text(status.displayName),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setDialogState(() => selectedStatus = val);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState?.validate() ?? false) {
                      final newExpense = ExpenseTransaction(
                        id: 'exp_${DateTime.now().millisecondsSinceEpoch}',
                        cafeId: widget.cafeId,
                        title: titleController.text.trim(),
                        amountBHD: double.parse(amountController.text.trim()),
                        category: selectedCategory,
                        status: selectedStatus,
                        date: DateTime.now(),
                        invoiceNumber: 'INV-${DateTime.now().year}-${100 + _service.allExpenses.where((e) => e.cafeId == widget.cafeId).length + 1}',
                      );
                      _service.addExpense(newExpense);
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Logged "${newExpense.title}" (${newExpense.formattedAmount})'),
                          backgroundColor: AppTheme.successGreen,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                  child: const Text('Save Expense'),
                ),
              ],
            );
          },
        );
      },
    ).whenComplete(() {
      titleController.dispose();
      amountController.dispose();
    });
  }
}
