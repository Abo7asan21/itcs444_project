import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/booking_and_pass_models.dart';
import '../../services/booking_service.dart';

/// Calendar and reservation management for the signed-in owner's branch.
class OwnerBookingCalendarScreen extends StatefulWidget {
  final String cafeId;
  final String cafeName;

  const OwnerBookingCalendarScreen({
    super.key,
    required this.cafeId,
    required this.cafeName,
  });

  @override
  State<OwnerBookingCalendarScreen> createState() => _OwnerBookingCalendarScreenState();
}

class _OwnerBookingCalendarScreenState extends State<OwnerBookingCalendarScreen> {
  final BookingService _service = BookingService();
  final ScrollController _weekScrollController = ScrollController();
  late Stream<List<TableBooking>> _bookings;
  late final Stream<List<BlockedSlot>> _blocked;
  late Stream<Map<int, WorkingDayHours>> _hours;
  DateTime _date = DateUtils.dateOnly(DateTime.now());
  String _view = 'Weekly';

  static const _days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  static const _months = ['January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'];

  @override
  void initState() {
    super.initState();
    _bookings = _service.streamBookingsForCafe(widget.cafeId);
    _blocked = _service.streamBlockedSlotsForCafe(widget.cafeId);
    _hours = _service.streamWorkingHours(widget.cafeId);
  }

  @override
  void dispose() {
    _weekScrollController.dispose();
    super.dispose();
  }

  DateTime _addDays(DateTime date, int days) => DateTime(date.year, date.month, date.day + days);
  DateTime get _weekStart => _addDays(_date, -(_date.weekday % 7));
  String _shortDate(DateTime date) => '${date.day}/${date.month}';
  String _fullDate(DateTime date) => '${date.day} ${_months[date.month - 1]} ${date.year}';

  void _move(int direction) {
    setState(() {
      if (_view == 'Monthly') {
        _date = DateTime(_date.year, _date.month + direction, 1);
      } else {
        _date = _addDays(_date, direction * (_view == 'Weekly' ? 7 : 1));
      }
    });
  }

  String get _heading {
    if (_view == 'Monthly') return '${_months[_date.month - 1]} ${_date.year}';
    if (_view == 'Daily') return _fullDate(_date);
    return '${_shortDate(_weekStart)} – ${_shortDate(_addDays(_weekStart, 6))}/${_addDays(_weekStart, 6).year}';
  }

  Future<void> _pickDate() async {
    final result = await showDatePicker(
      context: context, initialDate: _date,
      firstDate: DateTime(2000), lastDate: DateTime(2100),
    );
    if (result != null && mounted) setState(() => _date = result);
  }

  Future<void> _editHours(Map<int, WorkingDayHours> hours) async {
    final saved = await Navigator.push<bool>(context, MaterialPageRoute(
      builder: (_) => _WorkingHoursScreen(cafeId: widget.cafeId, hours: hours),
    ));
    if (saved == true && mounted) {
      setState(() => _hours = _service.streamWorkingHours(widget.cafeId));
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Working hours saved')));
    }
  }

  Future<void> _createReservation() async {
    final now = DateUtils.dateOnly(DateTime.now());
    final result = await Navigator.push<DateTime>(context, MaterialPageRoute(
      builder: (_) => _OwnerReservationScreen(
        cafeId: widget.cafeId, cafeName: widget.cafeName,
        initialDate: _date.isBefore(now) ? now : _date,
      ),
    ));
    if (result != null && mounted) {
      setState(() {
        _date = result;
        _view = 'Daily';
        _bookings = _service.streamBookingsForCafe(widget.cafeId);
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reservation created')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Booking Calendar')),
      body: StreamBuilder<List<TableBooking>>(
        stream: _bookings,
        builder: (context, bookingSnap) => StreamBuilder<List<BlockedSlot>>(
          stream: _blocked,
          builder: (context, blockedSnap) => StreamBuilder<Map<int, WorkingDayHours>>(
            stream: _hours,
            builder: (context, hoursSnap) {
              if (bookingSnap.hasError || blockedSnap.hasError || hoursSnap.hasError) {
                return const Center(child: Text('Unable to load calendar. Check your connection.'));
              }
              if (!bookingSnap.hasData || !blockedSnap.hasData || !hoursSnap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final bookings = bookingSnap.data!;
              final blocked = blockedSnap.data!;
              final hours = hoursSnap.data!;
              return LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    constraints.maxWidth >= 700 ? 24 : 16, 16,
                    constraints.maxWidth >= 700 ? 24 : 16, 32,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1320),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _header(),
                          const SizedBox(height: 16),
                          _summary(bookings, blocked, hours),
                          const SizedBox(height: 16),
                          _controls(hours),
                          const SizedBox(height: 16),
                          if (_view == 'Weekly')
                            _weekly(bookings, blocked, hours),
                          if (_view == 'Monthly') ...[
                            _monthly(bookings, blocked, hours),
                            const SizedBox(height: 16),
                          ],
                          if (_view != 'Weekly')
                            _daily(bookings, blocked, hours),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  List<TableBooking> _dayBookings(List<TableBooking> bookings, DateTime date) =>
      bookings.where((b) => BookingService.sameDay(b.bookingDate, date)).toList();

  Color get _accent => Theme.of(context).colorScheme.primary;
  Color get _border => Theme.of(context).brightness == Brightness.dark
      ? AppTheme.mochaBorder : AppTheme.warmBorder;
  Color get _muted => Theme.of(context).textTheme.bodySmall?.color
      ?? AppTheme.textMuted;
  Color get _soft => Theme.of(context).brightness == Brightness.dark
      ? AppTheme.midnightRoast : AppTheme.creamOatMilk;

  Widget _header() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.deepEspresso,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(
          color: AppTheme.deepEspresso.withValues(alpha: .15),
          blurRadius: 12, offset: const Offset(0, 4),
        )],
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: AppTheme.primaryCaramel,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.calendar_month_outlined,
            color: Colors.white, size: 30),
        ),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('PASSES & RESERVATIONS', style: TextStyle(
              color: AppTheme.amberCaramel, fontSize: 11,
              fontWeight: FontWeight.w700, letterSpacing: 1.1)),
            const SizedBox(height: 5),
            const Text('Booking Calendar', style: TextStyle(
              color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(widget.cafeName, style: TextStyle(
              color: Colors.white.withValues(alpha: .82), fontSize: 13)),
          ],
        )),
      ]),
    );
  }

  List<DateTime> get _periodDates {
    if (_view == 'Daily') return [_date];
    if (_view == 'Weekly') return List.generate(7, (i) => _addDays(_weekStart, i));
    final count = DateTime(_date.year, _date.month + 1, 0).day;
    return List.generate(count, (i) => DateTime(_date.year, _date.month, i + 1));
  }

  Widget _summary(List<TableBooking> bookings, List<BlockedSlot> blocked,
      Map<int, WorkingDayHours> hours) {
    final dates = _periodDates;
    final reservations = bookings.where((b) =>
      b.status != BookingStatus.cancelled &&
      dates.any((d) => BookingService.sameDay(b.bookingDate, d))).length;
    final blockedCount = blocked.where((b) =>
      dates.any((d) => BookingService.sameDay(b.date, d))).length;
    final available = dates.fold<int>(0, (total, date) => total +
      BookingService.standardTimeSlots.where((slot) =>
        BookingService.canReserveSlot(date: date, slot: slot, hours: hours,
          bookings: bookings, blocked: blocked)).length);
    return LayoutBuilder(builder: (context, constraints) {
      final columns = constraints.maxWidth >= 680 ? 3 : 2;
      final width = (constraints.maxWidth - (columns - 1) * 10) / columns;
      return Wrap(spacing: 10, runSpacing: 10, children: [
        SizedBox(width: width, child: _metric('Reservations', reservations,
          Icons.event_available_outlined, _accent)),
        SizedBox(width: width, child: _metric('Available slots', available,
          Icons.check_circle_outline, AppTheme.successGreen)),
        SizedBox(width: columns == 2 ? constraints.maxWidth : width,
          child: _metric('Blocked slots', blockedCount,
            Icons.block, AppTheme.alertRed)),
      ]);
    });
  }

  Widget _metric(String label, int count, IconData icon, Color color) {
    return Card(child: Padding(padding: const EdgeInsets.all(14),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(9), decoration: BoxDecoration(
          color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color, size: 22)),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('$count', style: Theme.of(context).textTheme.headlineMedium),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ])),
      ]),
    ));
  }

  Widget _controls(Map<int, WorkingDayHours> hours) {
    return Card(child: Padding(padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Wrap(spacing: 10, runSpacing: 10, children: [
          ElevatedButton.icon(onPressed: _createReservation,
            icon: const Icon(Icons.add_rounded), label: const Text('New Reservation')),
          OutlinedButton.icon(onPressed: () => _editHours(hours),
            icon: const Icon(Icons.access_time_rounded), label: const Text('Working Hours')),
        ]),
        const SizedBox(height: 16),
        Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(
          color: _soft, border: Border.all(color: _border),
          borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            for (final view in ['Daily', 'Weekly', 'Monthly'])
              Expanded(child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => setState(() => _view = view),
                child: AnimatedContainer(duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                  decoration: BoxDecoration(
                    color: _view == view ? _accent : Colors.transparent,
                    borderRadius: BorderRadius.circular(10)),
                  child: Text(view, textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                      color: _view == view ? Colors.white : _muted)),
                ),
              )),
          ]),
        ),
        const SizedBox(height: 14),
        Row(children: [
          IconButton(tooltip: 'Previous period', onPressed: () => _move(-1),
            icon: const Icon(Icons.chevron_left_rounded)),
          Expanded(child: TextButton(onPressed: _pickDate, child: Text(_heading,
            textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)))),
          IconButton(tooltip: 'Next period', onPressed: () => _move(1),
            icon: const Icon(Icons.chevron_right_rounded)),
          IconButton(tooltip: 'Today', onPressed: () => setState(() =>
            _date = DateUtils.dateOnly(DateTime.now())), icon: const Icon(Icons.today_outlined)),
        ]),
        const Divider(),
        Wrap(spacing: 16, runSpacing: 8, children: [
          _Legend(color: _accent, text: 'Reservation'),
          const _Legend(color: AppTheme.alertRed, text: 'Blocked'),
          const _Legend(color: Colors.grey, text: 'Closed / past'),
          const _Legend(color: AppTheme.successGreen, text: 'Available'),
        ]),
      ]),
    ));
  }

  Widget _sectionHeading(String title, String subtitle) => Column(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 4),
      Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
    ],
  );

  Widget _daily(List<TableBooking> bookings, List<BlockedSlot> blocked,
      Map<int, WorkingDayHours> hours) {
    final h = hours[_date.weekday] ?? const WorkingDayHours();
    String formatTime(int minutes) =>
        TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);
    return Card(child: Padding(padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _sectionHeading('Daily Schedule', _fullDate(_date)),
        const SizedBox(height: 8),
        Text(h.isOpen ? 'Working hours: ${formatTime(h.startMinute)} – ${formatTime(h.endMinute)}'
          : 'Branch closed on this day', style: TextStyle(color: h.isOpen ? _muted : AppTheme.alertRed)),
        const SizedBox(height: 16),
        for (final slot in BookingService.standardTimeSlots)
          Padding(padding: const EdgeInsets.only(bottom: 8), child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: _soft, border: Border.all(color: _border),
              borderRadius: BorderRadius.circular(12)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              SizedBox(width: 77, child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [Icon(Icons.access_time, color: _accent, size: 17),
                  const SizedBox(height: 5), Text(slot, style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w700))])),
              Expanded(child: _slotContent(_date, slot, bookings, blocked, hours, compact: false)),
            ]),
          )),
      ]),
    ));
  }

  Widget _weekly(List<TableBooking> bookings, List<BlockedSlot> blocked,
      Map<int, WorkingDayHours> hours) {
    final dates = List.generate(7, (i) => _addDays(_weekStart, i));
    return Card(child: Padding(padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _sectionHeading('Weekly Schedule', 'Select a day to open its daily schedule.'),
        const SizedBox(height: 14),
        LayoutBuilder(builder: (context, constraints) {
          final width = constraints.maxWidth < 940 ? 940.0 : constraints.maxWidth;
          final dayWidth = (width - 82) / 7;
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (constraints.maxWidth < 940) ...[
              Text('Swipe horizontally to see the full week.', style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 8),
            ],
            Scrollbar(
              controller: _weekScrollController,
              thumbVisibility: constraints.maxWidth < 940,
              child: SingleChildScrollView(controller: _weekScrollController,
                scrollDirection: Axis.horizontal, child: SizedBox(width: width,
              child: Table(
                columnWidths: {0: const FixedColumnWidth(82)},
                defaultColumnWidth: FixedColumnWidth(dayWidth),
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                children: [
                  TableRow(children: [
                    Padding(padding: const EdgeInsets.all(8), child: Text('Time', style: TextStyle(color: _muted, fontWeight: FontWeight.bold))),
                    for (final date in dates) Padding(padding: const EdgeInsets.all(3), child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(() { _date = date; _view = 'Daily'; }),
                      child: Container(padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: BookingService.sameDay(date, _date) ? _accent : _soft,
                          borderRadius: BorderRadius.circular(12)),
                        child: Column(children: [
                          Text(_days[date.weekday % 7], style: TextStyle(fontSize: 12,
                            color: BookingService.sameDay(date, _date) ? Colors.white : _muted)),
                          const SizedBox(height: 4),
                          Text(_shortDate(date), style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold,
                            color: BookingService.sameDay(date, _date) ? Colors.white : _accent)),
                        ]),
                      ),
                    )),
                  ]),
                  for (final slot in BookingService.standardTimeSlots)
                    TableRow(children: [
                      Padding(padding: const EdgeInsets.all(6), child: Text(slot,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
                      for (final date in dates) Padding(padding: const EdgeInsets.all(3),
                        child: Container(constraints: const BoxConstraints(minHeight: 58),
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(color: _soft, border: Border.all(color: _border),
                            borderRadius: BorderRadius.circular(10)),
                          alignment: Alignment.center,
                          child: _slotContent(date, slot, bookings, blocked, hours),
                        )),
                    ]),
                ],
              ),
            ))),
          ]);
        }),
      ]),
    ));
  }

  Widget _monthly(List<TableBooking> bookings, List<BlockedSlot> blocked,
      Map<int, WorkingDayHours> hours) {
    final first = DateTime(_date.year, _date.month, 1);
    final count = DateTime(_date.year, _date.month + 1, 0).day;
    final offset = first.weekday % 7;
    final cells = ((offset + count + 6) ~/ 7) * 7;
    return Card(child: Padding(padding: const EdgeInsets.all(12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _sectionHeading('Monthly Overview', 'Select a date to see its schedule.'),
        const SizedBox(height: 16),
        LayoutBuilder(builder: (context, constraints) {
          final wide = constraints.maxWidth >= 650;
          return Column(children: [
            Row(children: [for (final day in _days) Expanded(child: Center(child:
              Text(day, style: TextStyle(fontSize: 12, color: _muted, fontWeight: FontWeight.w600))))]),
            const SizedBox(height: 8),
            GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: cells,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7,
                mainAxisExtent: wide ? 84 : 62, crossAxisSpacing: wide ? 7 : 3, mainAxisSpacing: wide ? 7 : 3),
              itemBuilder: (context, i) {
                final n = i - offset + 1;
                if (n < 1 || n > count) return const SizedBox.shrink();
                final date = DateTime(first.year, first.month, n);
                final total = _dayBookings(bookings, date).where((b) => b.status != BookingStatus.cancelled).length;
                final blockedCount = blocked.where((b) => BookingService.sameDay(b.date, date)).length;
                final selected = BookingService.sameDay(date, _date);
                final today = BookingService.sameDay(date, DateTime.now());
                final closed = !(hours[date.weekday] ?? const WorkingDayHours()).isOpen;
                final foreground = selected ? Colors.white : Theme.of(context).colorScheme.onSurface;
                return Semantics(button: true, selected: selected,
                  label: '${_fullDate(date)}, $total reservations, $blockedCount blocked slots${closed ? ', closed' : ''}',
                  child: InkWell(onTap: () => setState(() => _date = date), borderRadius: BorderRadius.circular(10),
                    child: AnimatedContainer(duration: const Duration(milliseconds: 180),
                      decoration: BoxDecoration(color: selected ? _accent : _soft,
                        borderRadius: BorderRadius.circular(10), border: Border.all(
                          color: today || selected ? _accent : _border, width: today || selected ? 1.7 : 1)),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text('$n', style: TextStyle(color: foreground, fontSize: wide ? 19 : 14, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 3),
                        if (total > 0) Text(wide ? '$total ${total == 1 ? 'booking' : 'bookings'}' : '$total book',
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: wide ? 11 : 9,
                            fontWeight: FontWeight.w700, color: selected ? Colors.white : _accent)),
                        if (blockedCount > 0 || closed) Text(closed ? 'Closed' : '$blockedCount blk',
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 9,
                            color: selected ? Colors.white : AppTheme.alertRed)),
                        if (total == 0 && blockedCount == 0 && !closed)
                          Icon(Icons.circle, size: 5, color: selected ? Colors.white70 : _border),
                      ]),
                    ),
                  ),
                );
              },
            ),
          ]);
        }),
      ]),
    ));
  }

  Widget _slotContent(DateTime date, String slot, List<TableBooking> bookings,
      List<BlockedSlot> blocked, Map<int, WorkingDayHours> hours, {bool compact = true}) {
    final entries = _dayBookings(bookings, date).where((b) => b.timeSlot == slot).toList();
    final blocks = blocked.where((b) => BookingService.sameDay(b.date, date) && b.timeSlot == slot).toList();
    final available = BookingService.canReserveSlot(date: date, slot: slot, hours: hours, bookings: bookings, blocked: blocked);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      for (final b in entries) Padding(padding: const EdgeInsets.only(bottom: 3), child: Material(
        color: (b.status == BookingStatus.cancelled ? AppTheme.alertRed : _accent).withValues(alpha: .13),
        borderRadius: BorderRadius.circular(8), child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => showDialog<void>(context: context, builder: (dialogContext) => AlertDialog(
            title: Text(b.customerName),
            content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${_fullDate(b.bookingDate)} • ${b.timeSlot}'), const SizedBox(height: 8),
              Text('Phone: ${b.customerPhone}'), Text('Guests: ${b.guestCount}'),
              Text('Seating: ${b.seatingZone}'), const SizedBox(height: 8),
              Text(b.status.displayName, style: TextStyle(color: b.status.badgeColor, fontWeight: FontWeight.bold)),
            ]), actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Close'))],
          )),
          child: Container(padding: EdgeInsets.all(compact ? 6 : 12),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(
              color: (b.status == BookingStatus.cancelled ? AppTheme.alertRed : _accent).withValues(alpha: .35))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(b.customerName, style: TextStyle(fontSize: compact ? 12 : 15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('${b.guestCount} guests', style: TextStyle(fontSize: compact ? 11 : 12, color: _muted)),
              if (!compact) ...[const SizedBox(height: 3), Text(b.seatingZone, style: Theme.of(context).textTheme.bodySmall)],
              const SizedBox(height: 4),
              Text(b.status.displayName, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: b.status.badgeColor)),
            ]),
          ),
        ),
      )),
      for (final b in blocks) _slotLabel('Blocked: ${b.reason}', AppTheme.alertRed, Icons.block, compact),
      if (available) _slotLabel('Available', AppTheme.successGreen, Icons.check_circle_outline, compact),
      if (!available && entries.isEmpty && blocks.isEmpty)
        _slotLabel('Closed / past', _muted, Icons.lock_outline, compact),
    ]);
  }

  Widget _slotLabel(String text, Color color, IconData icon, bool compact) => Container(
    padding: EdgeInsets.symmetric(horizontal: compact ? 3 : 10, vertical: compact ? 7 : 10),
    decoration: BoxDecoration(color: color.withValues(alpha: .07), borderRadius: BorderRadius.circular(7)),
    child: Row(children: [Icon(icon, color: color, size: compact ? 13 : 18), const SizedBox(width: 5),
      Expanded(child: Text(text, style: TextStyle(color: color, fontSize: compact ? 11 : 13, fontWeight: FontWeight.w600))),
    ]),
  );
}

class _Legend extends StatelessWidget {
  final Color color;
  final String text;
  const _Legend({required this.color, required this.text});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(Icons.circle, color: color, size: 10), const SizedBox(width: 4), Text(text, style: const TextStyle(fontSize: 11)),
  ]);
}

/// Recurring working hours editor for the branch, Sunday through Saturday.
class _WorkingHoursScreen extends StatefulWidget {
  final String cafeId;
  final Map<int, WorkingDayHours> hours;
  const _WorkingHoursScreen({required this.cafeId, required this.hours});
  @override
  State<_WorkingHoursScreen> createState() => _WorkingHoursScreenState();
}

class _WorkingHoursScreenState extends State<_WorkingHoursScreen> {
  late Map<int, WorkingDayHours> _hours;
  bool _saving = false;
  static const _dayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  @override
  void initState() { super.initState(); _hours = Map.of(widget.hours); }

  TimeOfDay _time(int minutes) => TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);

  Future<void> _pick(int day, bool start) async {
    final h = _hours[day]!;
    final result = await showTimePicker(context: context, initialTime: _time(start ? h.startMinute : h.endMinute));
    if (result == null || !mounted) return;
    final minutes = result.hour * 60 + result.minute;
    setState(() => _hours[day] = start ? h.copyWith(startMinute: minutes) : h.copyWith(endMinute: minutes));
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await BookingService().saveWorkingHours(widget.cafeId, _hours);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e is StateError ? e.message.toString() : 'Unable to save working hours')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Working Hours')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Set the branch reservation hours for each day. Closed days and times outside these hours cannot be booked. Existing reservations are not cancelled automatically.'),
      const SizedBox(height: 12),
      for (final day in [7, 1, 2, 3, 4, 5, 6])
        Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [
          SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(_dayNames[day - 1]),
            subtitle: Text(_hours[day]!.isOpen ? 'Open' : 'Closed'), value: _hours[day]!.isOpen,
            onChanged: _saving ? null : (value) => setState(() => _hours[day] = _hours[day]!.copyWith(isOpen: value))),
          if (_hours[day]!.isOpen) Row(children: [
            Expanded(child: OutlinedButton(onPressed: _saving ? null : () => _pick(day, true), child: Text('From ${_time(_hours[day]!.startMinute).format(context)}'))),
            const SizedBox(width: 8),
            Expanded(child: OutlinedButton(onPressed: _saving ? null : () => _pick(day, false), child: Text('To ${_time(_hours[day]!.endMinute).format(context)}'))),
          ]),
        ]))),
      const SizedBox(height: 16),
      ElevatedButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Saving...' : 'Save Working Hours')),
    ]),
  );
}

/// Reservation form for a barista booking a table on a customer's behalf.
class _OwnerReservationScreen extends StatefulWidget {
  final String cafeId, cafeName;
  final DateTime initialDate;
  const _OwnerReservationScreen({required this.cafeId, required this.cafeName, required this.initialDate});
  @override
  State<_OwnerReservationScreen> createState() => _OwnerReservationScreenState();
}

class _OwnerReservationScreenState extends State<_OwnerReservationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _guests = TextEditingController(text: '2');
  final _service = BookingService();
  late DateTime _date;
  String? _slot;
  String _zone = BookingService.seatingZones.first;
  bool _saving = false;
  late final Stream<List<TableBooking>> _bookings;
  late final Stream<List<BlockedSlot>> _blocked;
  late final Stream<Map<int, WorkingDayHours>> _hours;

  @override
  void initState() {
    super.initState();
    _date = widget.initialDate;
    _bookings = _service.streamBookingsForCafe(widget.cafeId);
    _blocked = _service.streamBlockedSlotsForCafe(widget.cafeId);
    _hours = _service.streamWorkingHours(widget.cafeId);
  }
  @override
  void dispose() { _name.dispose(); _phone.dispose(); _guests.dispose(); super.dispose(); }

  Future<void> _pickDate() async {
    final result = await showDatePicker(context: context, initialDate: _date,
      firstDate: DateUtils.dateOnly(DateTime.now()), lastDate: DateTime(2100));
    if (result != null && mounted) setState(() { _date = result; _slot = null; });
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate() || _slot == null) return;
    setState(() => _saving = true);
    try {
      await _service.createCheckedBooking(cafeId: widget.cafeId, cafeName: widget.cafeName,
        customerName: _name.text, customerPhone: _phone.text, bookingDate: _date,
        timeSlot: _slot!, guestCount: int.parse(_guests.text), seatingZone: _zone);
      if (mounted) Navigator.pop(context, _date);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e is StateError ? e.message.toString() : 'Unable to create reservation')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('New Reservation')),
    body: StreamBuilder<List<TableBooking>>(
      stream: _bookings,
      builder: (context, b) => StreamBuilder<List<BlockedSlot>>(
        stream: _blocked,
        builder: (context, s) => StreamBuilder<Map<int, WorkingDayHours>>(
          stream: _hours,
          builder: (context, h) {
            if (b.hasError || s.hasError || h.hasError) return const Center(child: Text('Unable to load availability'));
            if (!b.hasData || !s.hasData || !h.hasData) return const Center(child: CircularProgressIndicator());
            final available = BookingService.standardTimeSlots.where((slot) => BookingService.canReserveSlot(
              date: _date, slot: slot, hours: h.data!, bookings: b.data!, blocked: s.data!,
            )).toList();
            final selected = available.contains(_slot) ? _slot : null;
            return Form(key: _formKey, child: ListView(padding: const EdgeInsets.all(16), children: [
              TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Customer Name'),
                validator: (v) => v == null || v.trim().isEmpty ? 'Enter customer name' : null),
              const SizedBox(height: 12),
              TextFormField(controller: _phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Customer Phone'),
                validator: (v) => v == null || v.trim().isEmpty ? 'Enter customer phone' : null),
              const SizedBox(height: 12),
              TextFormField(controller: _guests, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Number of Guests'),
                validator: (v) => (int.tryParse(v ?? '') ?? 0) <= 0 ? 'Enter a positive number' : null),
              const SizedBox(height: 12),
              OutlinedButton.icon(onPressed: _saving ? null : _pickDate, icon: const Icon(Icons.calendar_today),
                label: Text('${_date.day}/${_date.month}/${_date.year}')),
              const SizedBox(height: 12),
              Text('Available Time Slots', style: Theme.of(context).textTheme.titleMedium),
              if (available.isEmpty) const Padding(padding: EdgeInsets.all(8), child: Text('No available slots on this date')),
              Wrap(spacing: 8, children: available.map((slot) => ChoiceChip(label: Text(slot), selected: selected == slot,
                onSelected: _saving ? null : (value) => setState(() => _slot = value ? slot : null))).toList()),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(initialValue: _zone, isExpanded: true,
                decoration: const InputDecoration(labelText: 'Seating Zone'),
                items: BookingService.seatingZones.map((z) => DropdownMenuItem(value: z, child: Text(z))).toList(),
                onChanged: _saving ? null : (value) { if (value != null) setState(() => _zone = value); }),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: _saving || selected == null ? null : _save,
                child: Text(_saving ? 'Saving...' : 'Create Reservation')),
            ]));
          },
        ),
      ),
    ),
  );
}