import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../services/pass_lifecycle_service.dart';

class BaristaSessionWorkflowView extends StatefulWidget {
  final String cafeId;
  final String cafeName;

  const BaristaSessionWorkflowView({
    super.key,
    this.cafeId = 'cafe_seef_01',
    this.cafeName = 'Roast Craft Coffee Roasters',
  });

  @override
  State<BaristaSessionWorkflowView> createState() => _BaristaSessionWorkflowViewState();
}

class _BaristaSessionWorkflowViewState extends State<BaristaSessionWorkflowView> {
  final PassLifecycleService _lifecycleService = PassLifecycleService();
  String _selectedFilter = 'All'; // 'All', 'Scheduled', 'In Progress', 'Completed'

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: _lifecycleService,
      builder: (context, _) {
        return StreamBuilder<List<BaristaServiceSession>>(
          stream: _lifecycleService.streamSessionsForCafe(widget.cafeId),
          initialData: _lifecycleService.getSessionsForCafe(widget.cafeId),
          builder: (context, snapshot) {
            final allSessions = snapshot.data ?? const <BaristaServiceSession>[];
            final completedToday = _lifecycleService.getCompletedSessionsCountForCafe(widget.cafeId);

        final filteredSessions = allSessions.where((s) {
          if (_selectedFilter == 'All') return true;
          if (_selectedFilter == 'Scheduled') return s.status == BaristaWorkStatus.scheduled;
          if (_selectedFilter == 'In Progress') return s.status == BaristaWorkStatus.inProgress;
          if (_selectedFilter == 'Completed') return s.status == BaristaWorkStatus.completed;
          return true;
        }).toList();

        final scheduledCount = allSessions.where((s) => s.status == BaristaWorkStatus.scheduled).length;
        final inProgressCount = allSessions.where((s) => s.status == BaristaWorkStatus.inProgress).length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Barista Live Pipeline Header Card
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
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryCaramel,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.coffee_maker_rounded, color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'BARISTA WORKFLOW & STATUS PIPELINE',
                          style: TextStyle(
                            color: AppTheme.primaryCaramel,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Live Brewing & Serving Queue',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          '$scheduledCount Scheduled • $inProgressCount Brewing • $completedToday Served Today',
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

            // Pipeline Filter Chips
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Barista Work Queue',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.deepEspresso,
                    ),
                  ),
                ),
                Text(
                  '${filteredSessions.length} Active',
                  style: const TextStyle(
                    color: AppTheme.primaryCaramel,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['All', 'Scheduled', 'In Progress', 'Completed'].map((filter) {
                  final isSelected = _selectedFilter == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(filter),
                      selected: isSelected,
                      selectedColor: AppTheme.primaryCaramel,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : AppTheme.deepEspresso,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        fontSize: 12,
                      ),
                      onSelected: (selected) {
                        if (selected) setState(() => _selectedFilter = filter);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),

            if (filteredSessions.isEmpty)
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
                    'No $_selectedFilter sessions in the barista queue.',
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
                  ),
                ),
              )
            else
              for (final session in filteredSessions) ...[
                _buildSessionCard(context, session),
                const SizedBox(height: 12),
              ],
          ],
        );
          },
        );
      },
    );
  }

  Widget _buildSessionCard(BuildContext context, BaristaServiceSession session) {
    final status = session.status;
    final isPassRedemption = session.serviceType == 'Pass Cup Redemption';

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppTheme.warmBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Bar: Customer name + Service Type Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(Icons.person, size: 16, color: AppTheme.primaryCaramel),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          session.customerName,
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
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isPassRedemption
                        ? AppTheme.primaryCaramel.withValues(alpha: 0.15)
                        : AppTheme.deepEspresso.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isPassRedemption
                          ? AppTheme.primaryCaramel.withValues(alpha: 0.4)
                          : AppTheme.deepEspresso.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    session.serviceType,
                    style: TextStyle(
                      color: isPassRedemption ? AppTheme.primaryCaramel : AppTheme.deepEspresso,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // Beverage / Details row
            Row(
              children: [
                Icon(
                  isPassRedemption ? Icons.local_cafe_rounded : Icons.table_restaurant_rounded,
                  size: 14,
                  color: AppTheme.textMuted,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    session.details,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.darkRoast),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // 3-Stage Pipeline Stepper Display
            _buildInteractiveStepper(session),

            // If proof photo is attached, display preview
            if (session.proofPhotoUrl != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.creamOatMilk,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.warmBorder),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        session.proofPhotoUrl!,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        errorBuilder: (ctx, err, stack) => Container(
                          width: 50,
                          height: 50,
                          color: Colors.grey.shade300,
                          child: const Icon(Icons.coffee, color: AppTheme.primaryCaramel),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.verified_rounded, size: 14, color: AppTheme.successGreen),
                              SizedBox(width: 4),
                              Text(
                                'Proof Photo Attached',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.successGreen),
                              ),
                            ],
                          ),
                          SizedBox(height: 2),
                          Text(
                            '1 Cup automatically deducted from customer pass',
                            style: TextStyle(fontSize: 10, color: AppTheme.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 8),

            // Barista Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (status == BaristaWorkStatus.scheduled) ...[
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF57C00), // Amber
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.play_arrow_rounded, size: 16),
                    label: const Text('Start Brewing / Seating', style: TextStyle(fontSize: 11)),
                    onPressed: () {
                      _lifecycleService.advanceSessionStatus(
                        session.id,
                        BaristaWorkStatus.inProgress,
                        bookingIdOverride: session.bookingId,
                        passSubscriptionIdOverride: session.passSubscriptionId,
                        detailsOverride: session.details,
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Order for ${session.customerName} is now In Progress!'),
                          backgroundColor: const Color(0xFFF57C00),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                ] else if (status == BaristaWorkStatus.inProgress) ...[
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.successGreen,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.add_a_photo_rounded, size: 16),
                    label: const Text('Complete & Proof Photo', style: TextStyle(fontSize: 11)),
                    onPressed: () => _showCompletionProofDialog(context, session),
                  ),
                ] else ...[
                  const Row(
                    children: [
                      Icon(Icons.check_circle_rounded, size: 16, color: AppTheme.successGreen),
                      SizedBox(width: 4),
                      Text(
                        'Completed & Served',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.successGreen),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInteractiveStepper(BaristaServiceSession session) {
    final currentStatusIndex = session.status.index;

    return Row(
      children: [
        _buildStepNode(0, 'Scheduled', currentStatusIndex),
        Expanded(
          child: Container(
            height: 2,
            color: currentStatusIndex >= 1 ? AppTheme.primaryCaramel : Colors.grey.shade300,
          ),
        ),
        _buildStepNode(1, 'In Progress', currentStatusIndex),
        Expanded(
          child: Container(
            height: 2,
            color: currentStatusIndex >= 2 ? AppTheme.successGreen : Colors.grey.shade300,
          ),
        ),
        _buildStepNode(2, 'Completed', currentStatusIndex),
      ],
    );
  }

  Widget _buildStepNode(int stepIndex, String title, int currentStatusIndex) {
    final isDone = currentStatusIndex >= stepIndex;
    final isCurrent = currentStatusIndex == stepIndex;

    final color = stepIndex == 2 && isDone
        ? AppTheme.successGreen
        : isDone
            ? AppTheme.primaryCaramel
            : Colors.grey.shade400;

    return Column(
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: isDone ? color : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Center(
            child: isDone
                ? const Icon(Icons.check, size: 12, color: Colors.white)
                : Text(
                    '${stepIndex + 1}',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: TextStyle(
            fontSize: 10,
            fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
            color: isDone ? AppTheme.deepEspresso : AppTheme.textMuted,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Proof Photo & Completion Modal
  // ---------------------------------------------------------------------------

  void _showCompletionProofDialog(BuildContext context, BaristaServiceSession session) {
    String selectedPhoto = PassLifecycleService.proofPhotoPresets.first['url']!;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              icon: const Icon(Icons.add_a_photo_rounded, color: AppTheme.primaryCaramel, size: 28),
              title: const Text(
                'Proof of Serving Photo',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.deepEspresso),
              ),
              content: SizedBox(
                width: 320,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Attach a photo of the completed beverage for ${session.customerName} to verify serving quality and deduct pass credit.',
                        style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                      ),
                      const SizedBox(height: 14),

                      // Preset Photo Selector
                      const Text('Select Proof Photo Preset', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: PassLifecycleService.proofPhotoPresets.map((preset) {
                          final isSelected = selectedPhoto == preset['url'];
                          return GestureDetector(
                            onTap: () => setDialogState(() => selectedPhoto = preset['url']!),
                            child: Container(
                              width: 70,
                              height: 70,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected ? AppTheme.primaryCaramel : AppTheme.warmBorder,
                                  width: isSelected ? 2.5 : 1,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.network(preset['url']!, fit: BoxFit.cover),
                                  if (isSelected)
                                    Container(
                                      color: AppTheme.primaryCaramel.withValues(alpha: 0.3),
                                      child: const Center(
                                        child: Icon(Icons.check_circle, color: Colors.white, size: 22),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),

                      // Selected Preview
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          selectedPhoto,
                          height: 120,
                          width: 320,
                          fit: BoxFit.cover,
                        ),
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
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.successGreen),
                  icon: const Icon(Icons.check, size: 16),
                  label: const Text('Complete & Deduct Cup'),
                  onPressed: () {
                    _lifecycleService.advanceSessionStatus(
                      session.id,
                      BaristaWorkStatus.completed,
                      proofPhotoUrl: selectedPhoto,
                      bookingIdOverride: session.bookingId,
                      passSubscriptionIdOverride: session.passSubscriptionId,
                      detailsOverride: session.details,
                    );
                    Navigator.pop(ctx);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          session.passSubscriptionId != null
                              ? 'Session Completed & 1 Cup Deducted from Pass!'
                              : 'Table Session Completed!',
                        ),
                        backgroundColor: AppTheme.successGreen,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }
}
