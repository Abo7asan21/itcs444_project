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
  late String _selectedZone;
  late List<String> _availableZones;
  int _guestCount = 2;
  bool _savingBooking = false;
  late final Stream<Map<int, WorkingDayHours>> _workingHoursStream;
  late final Stream<List<TableBooking>> _bookingsStream;
  late final Stream<List<BlockedSlot>> _blockedStream;

  // Calendar dates: Today + next 6 days
  late List<DateTime> _selectableDates;

  @override
  void initState() {
    super.initState();
    _workingHoursStream = _bookingService.streamWorkingHours(widget.cafe.id);
    _bookingsStream = _bookingService.streamBookingsForCafe(widget.cafe.id);
    _blockedStream = _bookingService.streamBlockedSlotsForCafe(widget.cafe.id);
    _availableZones = widget.cafe.availableSeatingZones.isNotEmpty
        ? widget.cafe.availableSeatingZones
        : BookingService.seatingZones;
    _selectedZone = _availableZones.first;
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);

    _selectableDates = List.generate(7, (i) {
      return _selectedDate.add(Duration(days: i));
    });
  }

  void _onDateSelected(DateTime date) {
    setState(() {
      _selectedDate = date;
      _selectedTimeSlot = null;
    });
  }

  Future<void> _confirmBooking() async {
    if (_savingBooking) return;
    if (_selectedTimeSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an available time slot!')),
      );
      return;
    }
    setState(() => _savingBooking = true);
    try {
      final user = AuthService().currentUser;
      if (user == null) {
        throw StateError('Please sign in to reserve a table.');
      }
      final booking = await _bookingService.createCheckedBooking(
        cafeId: widget.cafe.id,
        cafeName: widget.cafe.name,
        customerName: user.name,
        customerPhone: user.phone,
        bookingDate: _selectedDate,
        timeSlot: _selectedTimeSlot!,
        guestCount: _guestCount,
        seatingZone: _selectedZone,
      );
      if (!mounted) return;
      showAnimatedSuccessDialog(
        context,
        title: 'Table Reserved!',
        message: 'Your reservation at ${widget.cafe.name} has been confirmed.',
        buttonText: 'Done',
        details: [
          _buildConfirmationRow('Date', booking.formattedDate),
          _buildConfirmationRow('Time', booking.timeSlot),
          _buildConfirmationRow('Zone', booking.seatingZone),
          _buildConfirmationRow('Party', '${booking.guestCount} Guests'),
        ],
        onConfirmed: () => Navigator.pop(context),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e is StateError ? e.message.toString() : 'Unable to save reservation. Try again.'),
        backgroundColor: AppTheme.alertRed,
      ));
    } finally {
      if (mounted) setState(() => _savingBooking = false);
    }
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
                stream: _bookingsStream,
                builder: (context, bookingsSnap) {
                  return StreamBuilder<List<BlockedSlot>>(
                    stream: _blockedStream,
                    builder: (context, blockedSnap) {
                      final liveBookings = bookingsSnap.data ?? const <TableBooking>[];
                      final liveBlocked = blockedSnap.data ?? const <BlockedSlot>[];

                      return StreamBuilder<Map<int, WorkingDayHours>>(
                        stream: _workingHoursStream,
                        builder: (context, hoursSnap) {
                          if (hoursSnap.hasError || bookingsSnap.hasError || blockedSnap.hasError) {
                            return const Text('Unable to load availability.');
                          }
                          if (!hoursSnap.hasData || !bookingsSnap.hasData || !blockedSnap.hasData) {
                            return const LinearProgressIndicator();
                          }
                          final hours = hoursSnap.data!;
                          return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: BookingService.standardTimeSlots.map((slot) {
                          // Zone-aware: a slot is only taken if THIS zone has
                          // an active booking at this time (each zone has its own tables).
                          final isBooked = liveBookings.any((b) =>
                              b.bookingDate.year == _selectedDate.year &&
                              b.bookingDate.month == _selectedDate.month &&
                              b.bookingDate.day == _selectedDate.day &&
                              b.timeSlot == slot &&
                              b.seatingZone == _selectedZone &&
                              b.isActive);
                          final isBlocked = liveBlocked.any((s) =>
                              s.date.year == _selectedDate.year &&
                              s.date.month == _selectedDate.month &&
                              s.date.day == _selectedDate.day &&
                              s.timeSlot == slot);
                          final isAvailable = !isBooked && !isBlocked &&
                              BookingService.isWithinWorkingHours(hours, _selectedDate, slot) &&
                              BookingService.isFutureSlot(_selectedDate, slot);
                          final isSelected = isAvailable && _selectedTimeSlot == slot;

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
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.chair_outlined, size: 14, color: AppTheme.primaryCaramel),
                  const SizedBox(width: 5),
                  Text(
                    'Comfort: ${widget.cafe.seatingComfort}',
                    style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _availableZones.map((zone) {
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
                onPressed: _savingBooking ? null : _confirmBooking,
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
  final isDark = Theme.of(context).brightness == Brightness.dark;
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: isDark ? AppTheme.darkMocha : Colors.white,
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
  bool _saving = false;
  late final Stream<List<TableBooking>> _bookingsStream;
  late final Stream<List<BlockedSlot>> _blockedStream;
  late final Stream<Map<int, WorkingDayHours>> _hoursStream;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.booking.bookingDate;
    _selectedTimeSlot = widget.booking.timeSlot;
    _bookingsStream = BookingService().streamBookingsForCafe(widget.booking.cafeId);
    _blockedStream = BookingService().streamBlockedSlotsForCafe(widget.booking.cafeId);
    _hoursStream = BookingService().streamWorkingHours(widget.booking.cafeId);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
                Row(
                  children: [
                    const Icon(Icons.edit_calendar_rounded, color: AppTheme.primaryCaramel),
                    const SizedBox(width: 8),
                    Text(
                      'Reschedule Reservation',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppTheme.creamOatMilk : AppTheme.deepEspresso,
                      ),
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

            // Select Time Slot — live availability, same zone, ignoring this booking
            const Text('Pick New Time Slot', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 8),
            StreamBuilder<List<TableBooking>>(
              stream: _bookingsStream,
              builder: (context, bookingsSnap) {
                return StreamBuilder<List<BlockedSlot>>(
                  stream: _blockedStream,
                  builder: (context, blockedSnap) {
                    return StreamBuilder<Map<int, WorkingDayHours>>(
                      stream: _hoursStream,
                      builder: (context, hoursSnap) {
                        final liveBookings = bookingsSnap.data ?? const <TableBooking>[];
                        final liveBlocked = blockedSnap.data ?? const <BlockedSlot>[];
                        final hours = hoursSnap.data;
                        if (hours == null) {
                          return const Padding(
                            padding: EdgeInsets.all(12),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        return Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: BookingService.standardTimeSlots.map((slot) {
                            final isCurrent = _selectedTimeSlot == slot &&
                                BookingService.sameDay(_selectedDate, widget.booking.bookingDate);
                            final isAvailable = isCurrent ||
                                BookingService.canReserveSlot(
                                  date: _selectedDate,
                                  slot: slot,
                                  hours: hours,
                                  bookings: liveBookings,
                                  blocked: liveBlocked,
                                  ignoreBookingId: widget.booking.id,
                                  seatingZone: widget.booking.seatingZone,
                                );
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
                                fontSize: 11,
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
                );
              },
            ),
            const SizedBox(height: 20),

            // Confirm Reschedule Button
            ElevatedButton(
              onPressed: _saving ? null : () async {
                final messenger = ScaffoldMessenger.of(context);
                final navigator = Navigator.of(context);
                setState(() => _saving = true);
                try {
                  await BookingService().rescheduleCheckedBooking(
                    widget.booking, _selectedDate, _selectedTimeSlot,
                  );
                  if (!mounted) return;
                  navigator.pop();
                  messenger.showSnackBar(const SnackBar(
                    content: Text('Reservation rescheduled'),
                    backgroundColor: AppTheme.successGreen,
                  ));
                } catch (e) {
                  if (!mounted) return;
                  messenger.showSnackBar(SnackBar(
                    content: Text(e is StateError ? e.message.toString() : 'Unable to reschedule.'),
                    backgroundColor: AppTheme.alertRed,
                  ));
                } finally {
                  if (mounted) setState(() => _saving = false);
                }
              },
              child: const Text('Update Reservation'),
            ),
          ],
        ),
      ),
    );
  }
}
