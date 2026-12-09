import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/booking_and_pass_models.dart';
import '../../services/booking_service.dart';
import '../../services/pass_lifecycle_service.dart';
import '../customer/table_booking_screen.dart';
import 'barista_session_workflow.dart';
import 'coffee_pass_crud_screen.dart';
import 'owner_booking_calendar_screen.dart';

class OwnerPassesBookingsScreen extends StatefulWidget {
  final String cafeId;
  final String cafeName;

  const OwnerPassesBookingsScreen({
    super.key,
    this.cafeId = 'cafe_seef_01',
    this.cafeName = 'Roast Craft Coffee Roasters',
  });

  @override
  State<OwnerPassesBookingsScreen> createState() => _OwnerPassesBookingsScreenState();
}

class _OwnerPassesBookingsScreenState extends State<OwnerPassesBookingsScreen> {
  final BookingService _bookingService = BookingService();
  final PassLifecycleService _passLifecycleService = PassLifecycleService();
  String _selectedStatusFilter = 'All'; // 'All', 'Confirmed', 'Seated', 'Cancelled'

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: _bookingService,
      builder: (context, _) {
        return StreamBuilder<List<TableBooking>>(
          stream: _bookingService.streamBookingsForCafe(widget.cafeId),
          initialData: _bookingService.getBookingsForCafe(widget.cafeId),
          builder: (context, bookingsSnap) {
            return StreamBuilder<List<BlockedSlot>>(
              stream: _bookingService.streamBlockedSlotsForCafe(widget.cafeId),
              initialData: _bookingService.allBlockedSlots
                  .where((s) => s.cafeId == widget.cafeId)
                  .toList(),
              builder: (context, blockedSnap) {
                return StreamBuilder<List<CoffeePassOffering>>(
                  stream: _bookingService.streamPassOfferingsForCafe(widget.cafeId),
                  initialData: _bookingService.getPassOfferingsForCafe(widget.cafeId),
                  builder: (context, offeringsSnap) {
                    final allBookings = bookingsSnap.data ?? const <TableBooking>[];
                    final blockedSlots = blockedSnap.data ?? const <BlockedSlot>[];
                    final passOfferings = offeringsSnap.data ?? const <CoffeePassOffering>[];

        // Filter bookings: "Today's" list shows only reservations for today.
        final today = DateTime.now();
        final isToday = (TableBooking b) =>
            b.bookingDate.year == today.year &&
            b.bookingDate.month == today.month &&
            b.bookingDate.day == today.day;

        final todaysBookings = allBookings.where(isToday).toList();
        final filteredBookings = todaysBookings.where((b) {
          if (_selectedStatusFilter == 'All') return true;
          if (_selectedStatusFilter == 'Confirmed') return b.status == BookingStatus.confirmed;
          if (_selectedStatusFilter == 'Seated') return b.status == BookingStatus.seated;
          if (_selectedStatusFilter == 'Cancelled') return b.status == BookingStatus.cancelled;
          return true;
        }).toList();

        final confirmedCount = allBookings
            .where((b) => isToday(b) && b.status == BookingStatus.confirmed)
            .length;
        final seatedCount = allBookings
            .where((b) => isToday(b) && b.status == BookingStatus.seated)
            .length;

        return SingleChildScrollView(
          padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 80),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header summary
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
                      child: const Icon(Icons.confirmation_number_outlined, color: Colors.white, size: 26),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'PASSES & RESERVATIONS',
                            style: TextStyle(
                              color: AppTheme.primaryCaramel,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Live Branch Activity',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),
                          Text(
                            '$confirmedCount Confirmed • $seatedCount Currently Seated • ${passOfferings.length} Pass Plans',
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

              // Daily, weekly and monthly calendar, owner bookings and working hours.
              ElevatedButton.icon(
                icon: const Icon(Icons.calendar_month_outlined),
                label: const Text('Booking Calendar & Working Hours'),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => OwnerBookingCalendarScreen(
                    cafeId: widget.cafeId,
                    cafeName: widget.cafeName,
                  )),
                ),
              ),
              const SizedBox(height: 16),

              // Barista Live Workflow & Session Pipeline (Milestone 3 Core Requirement)
              BaristaSessionWorkflowView(
                cafeId: widget.cafeId,
                cafeName: widget.cafeName,
              ),

              const SizedBox(height: 20),

              // Filter Chips for Reservations
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Today’s Table Reservations',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.deepEspresso,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${filteredBookings.length} Total',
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
                  children: ['All', 'Confirmed', 'Seated', 'Cancelled'].map((status) {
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
                          if (selected) {
                            setState(() => _selectedStatusFilter = status);
                          }
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 12),

              // Booking Cards
              if (filteredBookings.isEmpty)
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
                          ? 'No bookings yet for this branch'
                          : 'No $_selectedStatusFilter reservations found.',
                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
                    ),
                  ),
                )
              else
                for (final booking in filteredBookings) ...[
                  _buildLiveBookingCard(context, booking),
                  const SizedBox(height: 10),
                ],

              const SizedBox(height: 24),

              // Barista Slot Blocking Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Barista Slot Blocking',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.deepEspresso,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.block_rounded, size: 14, color: AppTheme.alertRed),
                    label: const Text('Block Slot', style: TextStyle(fontSize: 11, color: AppTheme.alertRed)),
                    onPressed: () => _showBlockSlotDialog(context),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Hold time slots for barista training, private cupping workshops, or maintenance.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 10),

              if (blockedSlots.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppTheme.darkMocha
                        : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.warmBorder),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.check_circle_outline, color: AppTheme.successGreen, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'All regular table time slots are currently open for booking.',
                          style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                        ),
                      ),
                    ],
                  ),
                )
              else
                for (final block in blockedSlots) ...[
                  _buildBlockedSlotCard(context, block),
                  const SizedBox(height: 8),
                ],

              const SizedBox(height: 24),

              // Coffee Pass Offerings Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Active Member Coffee Passes',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.deepEspresso,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.settings_outlined, size: 14),
                    label: const Text('Manage Offerings', style: TextStyle(fontSize: 11)),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (ctx) => CoffeePassCrudScreen(
                            cafeId: widget.cafeId,
                            cafeName: widget.cafeName,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),

              for (final offering in passOfferings) ...[
                _buildPassOfferingCard(offering),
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
  }

  Widget _buildLiveBookingCard(BuildContext context, TableBooking booking) {
    final statusColor = booking.status.badgeColor;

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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.person, size: 18, color: AppTheme.primaryCaramel),
                    const SizedBox(width: 6),
                    Text(
                      booking.customerName,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: statusColor.withValues(alpha: 0.5)),
                  ),
                  child: Text(
                    booking.status.displayName,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.calendar_today_outlined, size: 14, color: AppTheme.textMuted),
                const SizedBox(width: 4),
                Text(
                  '${booking.formattedDate} • ${booking.timeSlot}',
                  style: const TextStyle(fontSize: 12, color: AppTheme.darkRoast, fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 14),
                const Icon(Icons.people_outline, size: 14, color: AppTheme.textMuted),
                const SizedBox(width: 4),
                Text(
                  '${booking.guestCount} Guests',
                  style: const TextStyle(fontSize: 12, color: AppTheme.darkRoast),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.phone_outlined, size: 14, color: AppTheme.textMuted),
                const SizedBox(width: 4),
                Text(
                  booking.customerPhone,
                  style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryCaramel.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.event_seat_rounded, size: 13, color: AppTheme.primaryCaramel),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            booking.seatingZone,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.deepEspresso,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 8),

            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (booking.status == BookingStatus.confirmed) ...[
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.edit_calendar_rounded, size: 14),
                    label: const Text('Reschedule', style: TextStyle(fontSize: 11)),
                    onPressed: () => showRescheduleModal(context, booking),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.chair_alt_rounded, size: 14),
                    label: const Text('Seat Guest', style: TextStyle(fontSize: 11)),
                    onPressed: () {
                      _bookingService.updateBookingStatus(booking.id, BookingStatus.seated);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Seated ${booking.customerName}'),
                          backgroundColor: AppTheme.primaryCaramel,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.cancel_outlined, size: 18, color: AppTheme.alertRed),
                    tooltip: 'Cancel Booking',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _confirmCancelBooking(context, booking),
                  ),
                ] else if (booking.status == BookingStatus.seated) ...[
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.successGreen,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.check_circle_outline, size: 14),
                    label: const Text('Complete Session', style: TextStyle(fontSize: 11)),
                    onPressed: () {
                      // Route through the barista workflow so the completed-session
                      // counter increments and the linked booking status syncs.
                      final matching = _passLifecycleService.allSessions
                          .where((s) => s.bookingId == booking.id)
                          .toList();
                      final session = matching.isNotEmpty ? matching.first : null;
                      final completed = session == null ||
                          _passLifecycleService.advanceSessionStatus(
                            session.id,
                            BaristaWorkStatus.completed,
                            bookingIdOverride: booking.id,
                            detailsOverride:
                                '${booking.seatingZone} • ${booking.guestCount} Guests • ${booking.timeSlot}',
                          );
                      if (!completed && session != null) {
                        // Session already completed; just sync the booking status.
                        _bookingService.updateBookingStatus(booking.id, BookingStatus.completed);
                      }
                    },
                  ),
                ] else if (booking.status == BookingStatus.cancelled) ...[
                  const Text('Reservation Cancelled', style: TextStyle(fontSize: 11, color: AppTheme.alertRed)),
                ] else ...[
                  const Text('Booking Completed', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBlockedSlotCard(BuildContext context, BlockedSlot block) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppTheme.darkMocha
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.warmBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppTheme.alertRed.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.block, color: AppTheme.alertRed, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${block.formattedDate} at ${block.timeSlot}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.deepEspresso),
                ),
                Text(
                  block.reason,
                  style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              _bookingService.unblockSlot(block.id);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Time slot unblocked and opened for booking.'),
                  backgroundColor: AppTheme.successGreen,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('Unblock', style: TextStyle(fontSize: 12, color: AppTheme.primaryCaramel)),
          ),
        ],
      ),
    );
  }

  Widget _buildPassOfferingCard(CoffeePassOffering offering) {
    return Card(
      elevation: 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppTheme.warmBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.creamOatMilk,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.card_membership_rounded, color: AppTheme.primaryCaramel, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    offering.passTitle,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${offering.totalCups} Cups • Valid ${offering.validityDays} Days',
                    style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                  ),
                ],
              ),
            ),
            Text(
              offering.formattedPrice,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: AppTheme.deepEspresso,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showBlockSlotDialog(BuildContext context) {
    DateTime selectedDate = DateTime.now();
    String selectedSlot = BookingService.standardTimeSlots.first;
    final reasonController = TextEditingController(text: 'Barista Training Workshop');

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selectableDates = List.generate(7, (i) => today.add(Duration(days: i)));

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Block Time Slot', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.deepEspresso)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Select Date', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: selectableDates.map((date) {
                          final isSelected = date.year == selectedDate.year &&
                              date.month == selectedDate.month &&
                              date.day == selectedDate.day;
                          final label = date.day == today.day ? 'Today' : '${date.day}/${date.month}';

                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(label),
                              selected: isSelected,
                              selectedColor: AppTheme.primaryCaramel,
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : AppTheme.deepEspresso,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                fontSize: 11,
                              ),
                              onSelected: (selected) {
                                if (selected) setDialogState(() => selectedDate = date);
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('Select Time Slot', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: selectedSlot,
                      items: BookingService.standardTimeSlots.map((slot) {
                        return DropdownMenuItem(value: slot, child: Text(slot));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setDialogState(() => selectedSlot = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    const Text('Blocking Reason', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: reasonController,
                      decoration: const InputDecoration(
                        hintText: 'e.g., Deep Machine Cleaning, Cupping Class',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final reason = reasonController.text.trim().isEmpty
                        ? 'Cafe Maintenance'
                        : reasonController.text.trim();
                    Navigator.pop(ctx);
                    final error = _bookingService.blockSlot(
                      widget.cafeId,
                      selectedDate,
                      selectedSlot,
                      reason,
                    );
                    if (error != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(error),
                          backgroundColor: AppTheme.alertRed,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      return;
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Slot blocked on ${selectedDate.day}/${selectedDate.month} at $selectedSlot'),
                        backgroundColor: AppTheme.alertRed,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  child: const Text('Confirm Block'),
                ),
              ],
            );
          },
        );
      },
    ).whenComplete(reasonController.dispose);
  }

  void _confirmCancelBooking(BuildContext context, TableBooking booking) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Cancel Reservation?'),
          content: Text('Are you sure you want to cancel the reservation for ${booking.customerName}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Keep'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.alertRed),
              onPressed: () {
                _bookingService.cancelBooking(booking.id);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Cancelled reservation for ${booking.customerName}'),
                    backgroundColor: AppTheme.alertRed,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text('Cancel Reservation', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
