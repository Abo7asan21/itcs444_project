import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/booking_and_pass_models.dart';
import '../../services/booking_service.dart';

class CoffeePassCrudScreen extends StatefulWidget {
  final String cafeId;
  final String cafeName;

  const CoffeePassCrudScreen({
    super.key,
    this.cafeId = 'cafe_seef_01',
    this.cafeName = 'Roast Craft Coffee Roasters',
  });

  @override
  State<CoffeePassCrudScreen> createState() => _CoffeePassCrudScreenState();
}

class _CoffeePassCrudScreenState extends State<CoffeePassCrudScreen> {
  final BookingService _bookingService = BookingService();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Pass Offerings'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Create Pass Offering',
            onPressed: () => _showPassDialog(context),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _bookingService,
        builder: (context, _) {
          final offerings = _bookingService.getPassOfferingsForCafe(widget.cafeId);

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
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryCaramel,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.card_membership_rounded, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'SUBSCRIPTION MANAGER',
                              style: TextStyle(
                                color: AppTheme.primaryCaramel,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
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
                            const SizedBox(height: 2),
                            Text(
                              'Configure prepaid coffee passes and bundles for your regular visitors in Bahrain.',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Section Title + Add Button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Pass Offerings (${offerings.length})',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.deepEspresso,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('New Pass', style: TextStyle(fontSize: 12)),
                      onPressed: () => _showPassDialog(context),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (offerings.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.warmBorder),
                    ),
                    child: const Column(
                      children: [
                        Icon(Icons.card_giftcard_outlined, size: 48, color: AppTheme.textMuted),
                        SizedBox(height: 10),
                        Text(
                          'No coffee passes configured yet',
                          style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.deepEspresso),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Tap "New Pass" to launch a prepaid bundle for your cafe branch.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                        ),
                      ],
                    ),
                  )
                else
                  for (final offering in offerings) ...[
                    _buildOfferingCard(context, offering),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOfferingCard(BuildContext context, CoffeePassOffering offering) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppTheme.warmBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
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
                        offering.passTitle,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.deepEspresso,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        offering.description,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryCaramel.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.primaryCaramel.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    offering.formattedPrice,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryCaramel,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.local_cafe_rounded, size: 16, color: AppTheme.deepEspresso),
                    const SizedBox(width: 6),
                    Text(
                      '${offering.totalCups} Cups Total',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkRoast,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Icon(Icons.calendar_today_rounded, size: 14, color: AppTheme.textMuted),
                    const SizedBox(width: 4),
                    Text(
                      'Valid ${offering.validityDays} Days',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 18, color: AppTheme.primaryCaramel),
                      tooltip: 'Edit Pass',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _showPassDialog(context, existing: offering),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 18, color: AppTheme.alertRed),
                      tooltip: 'Delete Pass',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _confirmDelete(context, offering),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showPassDialog(BuildContext context, {CoffeePassOffering? existing}) {
    final titleController = TextEditingController(text: existing?.passTitle ?? '');
    final cupsController = TextEditingController(text: existing != null ? '${existing.totalCups}' : '10');
    final priceController = TextEditingController(text: existing != null ? existing.priceBHD.toStringAsFixed(3) : '20.000');
    final validityController = TextEditingController(text: existing != null ? '${existing.validityDays}' : '30');
    final descController = TextEditingController(text: existing?.description ?? '');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            existing == null ? 'Create Coffee Pass' : 'Edit Coffee Pass',
            style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.deepEspresso),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Pass Title',
                      hintText: 'e.g., Specialty V60 Explorer Pass',
                    ),
                    validator: (val) => val == null || val.trim().isEmpty ? 'Title is required' : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: cupsController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Total Cups',
                            hintText: '10',
                          ),
                          validator: (val) {
                            final parsed = int.tryParse(val ?? '');
                            if (parsed == null || parsed <= 0) return 'Invalid';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: priceController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Price (BHD)',
                            hintText: '20.000',
                          ),
                          validator: (val) {
                            final parsed = double.tryParse(val ?? '');
                            if (parsed == null || parsed <= 0) return 'Invalid';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: validityController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Validity (Days)',
                      hintText: '30',
                    ),
                    validator: (val) {
                      final parsed = int.tryParse(val ?? '');
                      if (parsed == null || parsed <= 0) return 'Invalid days';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: descController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      hintText: 'e.g., 10 single origin V60 pour-overs with choice of beans.',
                    ),
                    validator: (val) => val == null || val.trim().isEmpty ? 'Description is required' : null,
                  ),
                ],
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
                  final title = titleController.text.trim();
                  final cups = int.parse(cupsController.text.trim());
                  final price = double.parse(priceController.text.trim());
                  final validity = int.parse(validityController.text.trim());
                  final desc = descController.text.trim();

                  if (existing == null) {
                    final newOffering = CoffeePassOffering(
                      id: 'pass_offering_${DateTime.now().millisecondsSinceEpoch}',
                      cafeId: widget.cafeId,
                      passTitle: title,
                      totalCups: cups,
                      priceBHD: price,
                      validityDays: validity,
                      description: desc,
                    );
                    _bookingService.createPassOffering(newOffering);
                  } else {
                    final updated = existing.copyWith(
                      passTitle: title,
                      totalCups: cups,
                      priceBHD: price,
                      validityDays: validity,
                      description: desc,
                    );
                    _bookingService.updatePassOffering(updated);
                  }

                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(existing == null ? 'Pass created successfully!' : 'Pass updated successfully!'),
                      backgroundColor: AppTheme.successGreen,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              child: Text(existing == null ? 'Create' : 'Save'),
            ),
          ],
        );
      },
    ).whenComplete(() {
      titleController.dispose();
      cupsController.dispose();
      priceController.dispose();
      validityController.dispose();
      descController.dispose();
    });
  }

  void _confirmDelete(BuildContext context, CoffeePassOffering offering) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Delete Pass Offering?'),
          content: Text('Are you sure you want to delete "${offering.passTitle}"? This cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.alertRed),
              onPressed: () {
                _bookingService.deletePassOffering(offering.id);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Deleted "${offering.passTitle}"'),
                    backgroundColor: AppTheme.alertRed,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text('Delete', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
