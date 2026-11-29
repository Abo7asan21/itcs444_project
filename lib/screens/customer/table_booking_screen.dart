import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/booking_and_pass_models.dart';
import '../../models/cafe_branch.dart';
import '../../services/auth_service.dart';
import '../../services/booking_service.dart';
import '../../widgets/animated_success_dialog.dart';

/// Interactive Table Booking Screen for customers to reserve study booths or tables.
class TableBookingScreen extends StatefulWidget {
  final CafeBranch cafe;

  const TableBookingScreen({
    super.key,
    required this.cafe,
  });

  @override
  State<TableBookingScreen> createState() => _TableBookingScreenState();
}

class _TableBookingScreenState extends State<TableBookingScreen> {
  final BookingService _bookingService = BookingService();

  late DateTime _selectedDate;
  String? _selectedTimeSlot;
  String _selectedZone = BookingService.seatingZones.first;
  int _guestCount = 2;

  // Calendar dates: Today + next 6 days
  late List<DateTime> _selectableDates;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);

    _selectableDates = List.generate(7, (i) {
      return _selectedDate.add(Duration(days: i));
    });

    // Auto-select first available slot
    for (final slot in BookingService.standardTimeSlots) {
      if (_bookingService.isSlotAvailable(widget.cafe.id, _selectedDate, slot)) {
        _selectedTimeSlot = slot;
        break;
      }
    }
  }

  void _onDateSelected(DateTime date) {
    setState(() {
      _selectedDate = date;
      // Re-evaluate time slot availability for the newly chosen date
      if (_selectedTimeSlot != null &&
          !_bookingService.isSlotAvailable(widget.cafe.id, date, _selectedTimeSlot!)) {
        _selectedTimeSlot = null;
        for (final slot in BookingService.standardTimeSlots) {
          if (_bookingService.isSlotAvailable(widget.cafe.id, date, slot)) {
            _selectedTimeSlot = slot;
            break;
          }
        }
      }
    });
  }

  void _confirmBooking() {
    if (_selectedTimeSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an available time slot!'),
          backgroundColor: AppTheme.alertRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (!_bookingService.isSlotAvailable(widget.cafe.id, _selectedDate, _selectedTimeSlot!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This time slot is already booked or blocked. Please choose another.'),
          backgroundColor: AppTheme.alertRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final user = AuthService().currentUser;
    final customerName = user?.name ?? 'Salem Al-Haddad';
    final customerPhone = user?.phone ?? '39123456';

    final booking = _bookingService.createBooking(
      cafeId: widget.cafe.id,
      cafeName: widget.cafe.name,
      customerName: customerName,
      customerPhone: customerPhone,
      bookingDate: _selectedDate,
      timeSlot: _selectedTimeSlot!,
      guestCount: _guestCount,
      seatingZone: _selectedZone,
    );

    showAnimatedSuccessDialog(
      context,
      title: 'Table Reserved!',
      message: 'Your reservation at ${widget.cafe.name} has been confirmed.',
      buttonText: 'Done',
      details: [
        _buildConfirmationRow('Date', booking.formattedDate),
        _buildConfirmationRow('Time', booking.timeSlot),
        _buildConfirmationRow('Zone', booking.seatingZone),
        _buildConfirmationRow('Party', '$_guestCount Guests'),
      ],
      onConfirmed: () => Navigator.pop(context),
    );
  }

  Widget _buildConfirmationRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.deepEspresso)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book a Table'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Cafe summary banner
              _buildCafeBanner(theme),
              const SizedBox(height: 20),

              // 1. Date Selection Strip
              Text(
                '1. Select Date',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.deepEspresso,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 72,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _selectableDates.length,
                  separatorBuilder: (_, index) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final date = _selectableDates[index];
                    final isSelected = date.year == _selectedDate.year &&
                        date.month == _selectedDate.month &&
                        date.day == _selectedDate.day;

                    final weekday = index == 0
                        ? 'Today'
                        : index == 1
                            ? 'Tmrw'
                            : _getWeekdayName(date.weekday);

                    return GestureDetector(
                      onTap: () => _onDateSelected(date),
                      child: Container(
                        width: 64,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? AppTheme.primaryCaramel : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected ? AppTheme.primaryCaramel : AppTheme.warmBorder,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              weekday,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isSelected ? Colors.white.withValues(alpha: 0.9) : AppTheme.textMuted,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${date.day}',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? Colors.white : AppTheme.deepEspresso,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 22),

              // 2. Time Slot Grid
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '2. Select Time Slot',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.deepEspresso,
                    ),
                  ),
                  const Text(
                    'Grey = Unavailable',
                    style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              StreamBuilder<List<TableBooking>>(
                stream: _bookingService.streamBookingsForCafe(widget.cafe.id),
                initialData: _bookingService.getBookingsForCafe(widget.cafe.id),
                builder: (context, bookingsSnap) {
                  return StreamBuilder<List<BlockedSlot>>(
                    stream: _bookingService.streamBlockedSlotsForCafe(widget.cafe.id),
                    initialData: _bookingService.allBlockedSlots
                        .where((s) => s.cafeId == widget.cafe.id)
                        .toList(),
                    builder: (context, blockedSnap) {
                      final liveBookings = bookingsSnap.data ?? const <TableBooking>[];
                      final liveBlocked = blockedSnap.data ?? const <BlockedSlot>[];

                      return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: BookingService.standardTimeSlots.map((slot) {
                          final isBooked = liveBookings.any((b) =>
                              b.bookingDate.year == _selectedDate.year &&
                              b.bookingDate.month == _selectedDate.month &&
                              b.bookingDate.day == _selectedDate.day &&
                              b.timeSlot == slot &&
                              b.isActive);
                          final isBlocked = liveBlocked.any((s) =>
                              s.date.year == _selectedDate.year &&
                              s.date.month == _selectedDate.month &&
                              s.date.day == _selectedDate.day &&
                              s.timeSlot == slot);
                          final isAvailable = !isBooked && !isBlocked;
                          final isSelected = _selectedTimeSlot == slot;

                          return ChoiceChip(
                            label: Text(slot),
                            selected: isSelected,
                            selectedColor: AppTheme.primaryCaramel,
                            disabledColor: const Color(0xFFE8E5E0),
                            labelStyle: TextStyle(
                              color: !isAvailable
                                  ? const Color(0xFF9E9E9E)
                                  : isSelected
                                      ? Colors.white
                                      : AppTheme.deepEspresso,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                              fontSize: 12,
                            ),
                            onSelected: isAvailable
                                ? (selected) {
                                    if (selected) setState(() => _selectedTimeSlot = slot);
                                  }
                                : null,
                          );
                        }).toList(),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 22),

              // 3. Seating Zone
              Text(
                '3. Preferred Seating Zone',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.deepEspresso,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: BookingService.seatingZones.map((zone) {
                  final isSelected = _selectedZone == zone;
                  return ChoiceChip(
                    label: Text(zone),
                    selected: isSelected,
                    selectedColor: AppTheme.primaryCaramel,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppTheme.deepEspresso,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      fontSize: 12,
                    ),
                    onSelected: (selected) {
                      if (selected) setState(() => _selectedZone = zone);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 22),

              // 4. Guest Count Selector
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '4. Number of Guests',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.deepEspresso,
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.warmBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_rounded, size: 18),
                          onPressed: _guestCount > 1
                              ? () => setState(() => _guestCount--)
                              : null,
                        ),
                        Text(
                          '$_guestCount',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_rounded, size: 18),
                          onPressed: _guestCount < 10
                              ? () => setState(() => _guestCount++)
                              : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Confirm Button
              ElevatedButton.icon(
                icon: const Icon(Icons.calendar_today_rounded, size: 18),
                label: const Text('Confirm Reservation'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: _confirmBooking,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCafeBanner(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.deepEspresso,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 56,
              height: 56,
              child: Image.network(
                widget.cafe.primaryImageUrl,
                fit: BoxFit.cover,
                errorBuilder: (ctx, err, stack) => Container(
                  color: AppTheme.accentFroth,
                  child: const Icon(Icons.coffee, color: AppTheme.primaryCaramel),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.cafe.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${widget.cafe.neighborhood} • ${widget.cafe.wifiSpeedTier.split(' ').first} Wi-Fi',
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
    );
  }

  String _getWeekdayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[(weekday - 1) % 7];
  }
}

/// Reusable modal sheet allowing both customers and owners to reschedule a table reservation.
void showRescheduleModal(BuildContext context, TableBooking booking) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return _RescheduleSheetContent(booking: booking);
    },
  );
}

class _RescheduleSheetContent extends StatefulWidget {
  final TableBooking booking;

  const _RescheduleSheetContent({required this.booking});

  @override
  State<_RescheduleSheetContent> createState() => _RescheduleSheetContentState();
}

class _RescheduleSheetContentState extends State<_RescheduleSheetContent> {
  late DateTime _selectedDate;
  late String _selectedTimeSlot;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.booking.bookingDate;
    _selectedTimeSlot = widget.booking.timeSlot;
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selectableDates = List.generate(7, (i) => today.add(Duration(days: i)));

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.edit_calendar_rounded, color: AppTheme.primaryCaramel),
                    SizedBox(width: 8),
                    Text(
                      'Reschedule Reservation',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.deepEspresso),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Divider(),
            Text('Cafe: ${widget.booking.cafeName}', style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
            const SizedBox(height: 12),

            // Select Date Chips
            const Text('Pick New Date', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: selectableDates.map((date) {
                  final isSelected = date.year == _selectedDate.year &&
                      date.month == _selectedDate.month &&
                      date.day == _selectedDate.day;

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
                      ),
                      onSelected: (selected) {
                        if (selected) setState(() => _selectedDate = date);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),

            // Select Time Slot
            const Text('Pick New Time Slot', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: BookingService.standardTimeSlots.map((slot) {
                final isSelected = _selectedTimeSlot == slot;
                return ChoiceChip(
                  label: Text(slot),
                  selected: isSelected,
                  selectedColor: AppTheme.primaryCaramel,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppTheme.deepEspresso,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    fontSize: 11,
                  ),
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedTimeSlot = slot);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Confirm Reschedule Button
            ElevatedButton(
              onPressed: () {
                BookingService().rescheduleBooking(
                  widget.booking.id,
                  _selectedDate,
                  _selectedTimeSlot,
                );
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Reservation rescheduled to ${_selectedDate.day}/${_selectedDate.month} at $_selectedTimeSlot'),
                    backgroundColor: AppTheme.successGreen,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text('Update Reservation'),
            ),
          ],
        ),
      ),
    );
  }
}
