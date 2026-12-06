import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../models/booking_and_pass_models.dart';
import 'pass_lifecycle_service.dart';

/// Recurring branch working hours for one weekday (minutes after midnight).
class WorkingDayHours {
  final bool isOpen;
  final int startMinute;
  final int endMinute;

  const WorkingDayHours({
    this.isOpen = true,
    this.startMinute = 9 * 60,
    this.endMinute = 23 * 60,
  });

  WorkingDayHours copyWith({bool? isOpen, int? startMinute, int? endMinute}) =>
      WorkingDayHours(
        isOpen: isOpen ?? this.isOpen,
        startMinute: startMinute ?? this.startMinute,
        endMinute: endMinute ?? this.endMinute,
      );

  Map<String, dynamic> toMap() => {
    'isOpen': isOpen,
    'startMinute': startMinute,
    'endMinute': endMinute,
  };

  factory WorkingDayHours.fromMap(Map<dynamic, dynamic> map) => WorkingDayHours(
    isOpen: map['isOpen'] == true,
    startMinute: (map['startMinute'] as num?)?.toInt() ?? 9 * 60,
    endMinute: (map['endMinute'] as num?)?.toInt() ?? 23 * 60,
  );
}

/// Central reactive service managing cafe table bookings, scheduling,
/// barista slot blocking, and coffee pass offerings via Cloud Firestore streams
/// (with an in-memory fallback for isolated widget/unit tests).
class BookingService extends ChangeNotifier {
  static final BookingService _instance = BookingService._internal();
  factory BookingService() => _instance;

  BookingService._internal() {
    _seedInitialData();
  }

  final List<TableBooking> _bookings = [];
  final List<CoffeePassOffering> _passOfferings = [];
  final List<BlockedSlot> _blockedSlots = [];

  List<TableBooking> get allBookings => List.unmodifiable(_bookings);
  List<CoffeePassOffering> get allPassOfferings => List.unmodifiable(_passOfferings);
  List<BlockedSlot> get allBlockedSlots => List.unmodifiable(_blockedSlots);

  bool get _useFirebase => Firebase.apps.isNotEmpty;

  CollectionReference<Map<String, dynamic>> get _bookingsCol =>
      FirebaseFirestore.instance.collection('bookings');
  CollectionReference<Map<String, dynamic>> get _offeringsCol =>
      FirebaseFirestore.instance.collection('pass_offerings');
  CollectionReference<Map<String, dynamic>> get _blockedCol =>
      FirebaseFirestore.instance.collection('blocked_slots');

  static const List<String> standardTimeSlots = [
    '09:00 AM',
    '10:30 AM',
    '12:00 PM',
    '02:00 PM',
    '04:00 PM',
    '05:30 PM',
    '07:00 PM',
    '08:30 PM',
    '10:00 PM',
  ];

  static const List<String> seatingZones = [
    'Quiet Study Booth (Outlets)',
    'Outdoor Patio (Scenic)',
    'Main Espresso Lounge',
  ];

  // Recurring working hours, stored in cafes/{cafeId}.workingHours.
  final Map<String, Map<int, WorkingDayHours>> _localWorkingHours = {};

  static Map<int, WorkingDayHours> defaultWorkingHours() => {
    for (int day = 1; day <= 7; day++) day: const WorkingDayHours(),
  };

  Map<int, WorkingDayHours> _readWorkingHours(dynamic raw) {
    final hours = defaultWorkingHours();
    if (raw is Map) {
      for (int day = 1; day <= 7; day++) {
        final value = raw['$day'];
        if (value is Map) hours[day] = WorkingDayHours.fromMap(value);
      }
    }
    return hours;
  }

  Stream<Map<int, WorkingDayHours>> streamWorkingHours(String cafeId) {
    if (!_useFirebase) {
      return Stream.value(_localWorkingHours[cafeId] ?? defaultWorkingHours());
    }
    return FirebaseFirestore.instance.collection('cafes').doc(cafeId)
        .snapshots().map((doc) => _readWorkingHours(doc.data()?['workingHours']));
  }

  Future<Map<int, WorkingDayHours>> getWorkingHours(String cafeId) async {
    if (!_useFirebase) {
      return _localWorkingHours[cafeId] ?? defaultWorkingHours();
    }
    final doc = await FirebaseFirestore.instance.collection('cafes').doc(cafeId).get();
    return _readWorkingHours(doc.data()?['workingHours']);
  }

  Future<void> saveWorkingHours(String cafeId, Map<int, WorkingDayHours> hours) async {
    for (int day = 1; day <= 7; day++) {
      final h = hours[day];
      if (h == null || h.startMinute < 0 || h.endMinute > 1439 ||
          (h.isOpen && h.startMinute >= h.endMinute)) {
        throw StateError('Choose valid opening and closing hours for every day.');
      }
    }
    if (_useFirebase) {
      await FirebaseFirestore.instance.collection('cafes').doc(cafeId).update({
        'workingHours': {for (final entry in hours.entries) '${entry.key}': entry.value.toMap()},
      });
    }
    _localWorkingHours[cafeId] = Map.of(hours);
    notifyListeners();
  }

  static bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static int slotMinutes(String slot) {
    final match = RegExp(r'^(\d{1,2}):(\d{2}) (AM|PM)$').firstMatch(slot);
    if (match == null) return -1;
    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    return (hour % 12 + (match.group(3) == 'PM' ? 12 : 0)) * 60 + minute;
  }

  static bool isWithinWorkingHours(Map<int, WorkingDayHours> hours, DateTime date, String slot) {
    final h = hours[date.weekday] ?? const WorkingDayHours();
    final minutes = slotMinutes(slot);
    return h.isOpen && minutes >= h.startMinute && minutes < h.endMinute;
  }

  static bool isFutureSlot(DateTime date, String slot) {
    final minutes = slotMinutes(slot);
    if (minutes < 0) return false;
    return DateTime(date.year, date.month, date.day, minutes ~/ 60, minutes % 60)
        .isAfter(DateTime.now());
  }

  static bool canReserveSlot({
    required DateTime date,
    required String slot,
    required Map<int, WorkingDayHours> hours,
    required List<TableBooking> bookings,
    required List<BlockedSlot> blocked,
    String? ignoreBookingId,
  }) => standardTimeSlots.contains(slot) && isFutureSlot(date, slot) &&
      isWithinWorkingHours(hours, date, slot) &&
      !bookings.any((b) => b.id != ignoreBookingId && b.isActive &&
          sameDay(b.bookingDate, date) && b.timeSlot == slot) &&
      !blocked.any((b) => sameDay(b.date, date) && b.timeSlot == slot);

  // Check the current database before either role creates or moves a reservation.
  Future<void> _checkReservationSlot(String cafeId, DateTime date, String slot,
      {String? ignoreBookingId}) async {
    final hours = await getWorkingHours(cafeId);
    List<TableBooking> bookings = getBookingsForCafe(cafeId);
    List<BlockedSlot> blocked = _blockedSlots.where((b) => b.cafeId == cafeId).toList();
    if (_useFirebase) {
      final b = await _bookingsCol.where('cafeId', isEqualTo: cafeId).get();
      final s = await _blockedCol.where('cafeId', isEqualTo: cafeId).get();
      bookings = b.docs.map((d) => TableBooking.fromMap(d.data(), docId: d.id)).toList();
      blocked = s.docs.map((d) => BlockedSlot.fromMap(d.data(), docId: d.id)).toList();
    }
    if (!canReserveSlot(date: date, slot: slot, hours: hours, bookings: bookings,
        blocked: blocked, ignoreBookingId: ignoreBookingId)) {
      throw StateError('This slot is unavailable or outside working hours. Choose another.');
    }
  }

  Future<TableBooking> createCheckedBooking({
    required String cafeId,
    required String cafeName,
    required String customerName,
    required String customerPhone,
    required DateTime bookingDate,
    required String timeSlot,
    required int guestCount,
    required String seatingZone,
  }) async {
    if (customerName.trim().isEmpty || customerPhone.trim().isEmpty ||
        guestCount <= 0 || !seatingZones.contains(seatingZone)) {
      throw StateError('Enter valid reservation details.');
    }
    await _checkReservationSlot(cafeId, bookingDate, timeSlot);
    final id = _useFirebase ? _bookingsCol.doc().id :
        'book_${DateTime.now().microsecondsSinceEpoch}';
    final booking = TableBooking(
      id: id, cafeId: cafeId, cafeName: cafeName,
      customerName: customerName.trim(), customerPhone: customerPhone.trim(),
      bookingDate: DateTime(bookingDate.year, bookingDate.month, bookingDate.day),
      timeSlot: timeSlot, guestCount: guestCount, seatingZone: seatingZone,
      status: BookingStatus.confirmed,
    );
    if (_useFirebase) await _bookingsCol.doc(id).set(booking.toMap());
    _bookings.insert(0, booking);
    notifyListeners();
    PassLifecycleService().enqueueBookingSession(booking);
    return booking;
  }

  Future<void> rescheduleCheckedBooking(TableBooking booking, DateTime date, String slot) async {
    await _checkReservationSlot(booking.cafeId, date, slot, ignoreBookingId: booking.id);
    final normalized = DateTime(date.year, date.month, date.day);
    if (_useFirebase) {
      await _bookingsCol.doc(booking.id).update({
        'bookingDate': Timestamp.fromDate(normalized),
        'timeSlot': slot,
        'status': BookingStatus.confirmed.name,
      });
    }
    final index = _bookings.indexWhere((b) => b.id == booking.id);
    if (index != -1) {
      _bookings[index] = _bookings[index].copyWith(bookingDate: normalized,
          timeSlot: slot, status: BookingStatus.confirmed);
    }
    notifyListeners();
  }

  void _seedInitialData() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    _bookings.addAll([
      TableBooking(
        id: 'book_01',
        cafeId: 'cafe_seef_01',
        cafeName: 'Roast Craft Coffee Roasters',
        customerName: 'Salem Al-Haddad',
        customerPhone: '39123456',
        bookingDate: today,
        timeSlot: '10:30 AM',
        guestCount: 2,
        seatingZone: 'Quiet Study Booth (Outlets)',
        status: BookingStatus.confirmed,
      ),
      TableBooking(
        id: 'book_02',
        cafeId: 'cafe_seef_01',
        cafeName: 'Roast Craft Coffee Roasters',
        customerName: 'Fatima Al-Doseri',
        customerPhone: '38112233',
        bookingDate: today,
        timeSlot: '02:00 PM',
        guestCount: 4,
        seatingZone: 'Main Espresso Lounge',
        status: BookingStatus.seated,
      ),
      TableBooking(
        id: 'book_03',
        cafeId: 'cafe_seef_01',
        cafeName: 'Roast Craft Coffee Roasters',
        customerName: 'Zaid Ebrahim',
        customerPhone: '36998877',
        bookingDate: tomorrow,
        timeSlot: '05:30 PM',
        guestCount: 1,
        seatingZone: 'Quiet Study Booth (Outlets)',
        status: BookingStatus.confirmed,
      ),
      TableBooking(
        id: 'book_04',
        cafeId: 'cafe_adliya_02',
        cafeName: 'The Dot Specialty Lab',
        customerName: 'Reem Bu-Khammas',
        customerPhone: '39445566',
        bookingDate: today,
        timeSlot: '07:00 PM',
        guestCount: 3,
        seatingZone: 'Outdoor Patio (Scenic)',
        status: BookingStatus.confirmed,
      ),
    ]);

    _passOfferings.addAll([
      const CoffeePassOffering(
        id: 'pass_offering_01',
        cafeId: 'cafe_seef_01',
        passTitle: 'Specialty V60 Explorer Pass',
        totalCups: 10,
        priceBHD: 22.000,
        validityDays: 30,
        description: 'Enjoy 10 hand-brewed single origin V60 pour-overs (Ethiopian / Colombian).',
      ),
      const CoffeePassOffering(
        id: 'pass_offering_02',
        cafeId: 'cafe_seef_01',
        passTitle: 'Unlimited Morning Espresso Pass',
        totalCups: 30,
        priceBHD: 28.000,
        validityDays: 30,
        description: 'One double espresso or Americano every morning before 12:00 PM.',
      ),
      const CoffeePassOffering(
        id: 'pass_offering_03',
        cafeId: 'cafe_seef_01',
        passTitle: 'Signature Spanish Latte Card',
        totalCups: 8,
        priceBHD: 16.500,
        validityDays: 45,
        description: 'Prepaid card for 8 hot or iced Spanish Lattes with condensed milk.',
      ),
      const CoffeePassOffering(
        id: 'pass_offering_04',
        cafeId: 'cafe_adliya_02',
        passTitle: 'Cold Brew Summer Pass',
        totalCups: 12,
        priceBHD: 24.000,
        validityDays: 60,
        description: 'Nitro cold brews and cascara coolers for hot Bahrain afternoons.',
      ),
    ]);

    _blockedSlots.add(
      BlockedSlot(
        id: 'block_01',
        cafeId: 'cafe_seef_01',
        date: today,
        timeSlot: '12:00 PM',
        reason: 'Barista Latte Art Workshop',
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Real-Time Firestore Streams
  // ---------------------------------------------------------------------------

  Stream<List<TableBooking>> streamBookingsForCafe(String cafeId) {
    if (!_useFirebase) {
      return Stream<List<TableBooking>>.value(getBookingsForCafe(cafeId));
    }
    return _bookingsCol.where('cafeId', isEqualTo: cafeId).snapshots().map((snap) {
      final list = snap.docs
          .map((d) => TableBooking.fromMap(d.data(), docId: d.id))
          .toList();
      list.sort((a, b) => b.bookingDate.compareTo(a.bookingDate));
      return list;
    });
  }

  Stream<List<TableBooking>> streamBookingsForCustomer(String customerName) {
    if (!_useFirebase) {
      return Stream<List<TableBooking>>.value(getBookingsForCustomer(customerName));
    }
    return _bookingsCol
        .where('customerName', isEqualTo: customerName)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => TableBooking.fromMap(d.data(), docId: d.id))
          .toList();
      list.sort((a, b) => b.bookingDate.compareTo(a.bookingDate));
      return list;
    });
  }

  Stream<List<BlockedSlot>> streamBlockedSlotsForCafe(String cafeId) {
    if (!_useFirebase) {
      return Stream<List<BlockedSlot>>.value(
        _blockedSlots.where((s) => s.cafeId == cafeId).toList(),
      );
    }
    return _blockedCol.where('cafeId', isEqualTo: cafeId).snapshots().map((snap) {
      return snap.docs
          .map((d) => BlockedSlot.fromMap(d.data(), docId: d.id))
          .toList();
    });
  }

  Stream<List<CoffeePassOffering>> streamPassOfferingsForCafe(String cafeId) {
    if (!_useFirebase) {
      return Stream<List<CoffeePassOffering>>.value(getPassOfferingsForCafe(cafeId));
    }
    return _offeringsCol.where('cafeId', isEqualTo: cafeId).snapshots().map((snap) {
      return snap.docs
          .map((d) => CoffeePassOffering.fromMap(d.data(), docId: d.id))
          .toList();
    });
  }

  Stream<List<CoffeePassOffering>> streamAllPassOfferings() {
    if (!_useFirebase) {
      return Stream<List<CoffeePassOffering>>.value(allPassOfferings);
    }
    return _offeringsCol.snapshots().map((snap) {
      return snap.docs
          .map((d) => CoffeePassOffering.fromMap(d.data(), docId: d.id))
          .toList();
    });
  }

  // ---------------------------------------------------------------------------
  // Synchronous Queries & Firestore CRUD
  // ---------------------------------------------------------------------------

  List<TableBooking> getBookingsForCafe(String cafeId) {
    return _bookings.where((b) => b.cafeId == cafeId).toList();
  }

  List<TableBooking> getBookingsForCustomer(String customerName) {
    return _bookings
        .where((b) => b.customerName.toLowerCase() == customerName.toLowerCase())
        .toList();
  }

  TableBooking createBooking({
    required String cafeId,
    required String cafeName,
    required String customerName,
    required String customerPhone,
    required DateTime bookingDate,
    required String timeSlot,
    required int guestCount,
    required String seatingZone,
  }) {
    final docId = 'book_${DateTime.now().millisecondsSinceEpoch}';
    final booking = TableBooking(
      id: docId,
      cafeId: cafeId,
      cafeName: cafeName,
      customerName: customerName,
      customerPhone: customerPhone,
      bookingDate: bookingDate,
      timeSlot: timeSlot,
      guestCount: guestCount,
      seatingZone: seatingZone,
      status: BookingStatus.confirmed,
    );

    _bookings.insert(0, booking);
    notifyListeners();

    if (_useFirebase) {
      unawaited(_bookingsCol.doc(docId).set(booking.toMap()));
    }
    PassLifecycleService().enqueueBookingSession(booking);
    return booking;
  }

  bool rescheduleBooking(String bookingId, DateTime newDate, String newTimeSlot) {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index != -1) {
      _bookings[index] = _bookings[index].copyWith(
        bookingDate: newDate,
        timeSlot: newTimeSlot,
        status: BookingStatus.confirmed,
      );
    }
    notifyListeners();

    if (_useFirebase) {
      unawaited(
        _bookingsCol.doc(bookingId).update({
          'bookingDate': Timestamp.fromDate(newDate),
          'timeSlot': newTimeSlot,
          'status': BookingStatus.confirmed.name,
        }),
      );
      return true;
    }
    return index != -1;
  }

  bool updateBookingStatus(String bookingId, BookingStatus newStatus) {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index != -1) {
      _bookings[index] = _bookings[index].copyWith(status: newStatus);
    }
    notifyListeners();

    if (_useFirebase) {
      unawaited(_bookingsCol.doc(bookingId).update({'status': newStatus.name}));
      return true;
    }
    return index != -1;
  }

  bool cancelBooking(String bookingId) {
    return updateBookingStatus(bookingId, BookingStatus.cancelled);
  }

  // ---------------------------------------------------------------------------
  // Slot Availability & Blocking
  // ---------------------------------------------------------------------------

  bool isSlotBlocked(String cafeId, DateTime date, String timeSlot) {
    return _blockedSlots.any((slot) =>
        slot.cafeId == cafeId &&
        slot.date.year == date.year &&
        slot.date.month == date.month &&
        slot.date.day == date.day &&
        slot.timeSlot == timeSlot);
  }

  bool isSlotBooked(String cafeId, DateTime date, String timeSlot) {
    return _bookings.any((booking) =>
        booking.cafeId == cafeId &&
        booking.bookingDate.year == date.year &&
        booking.bookingDate.month == date.month &&
        booking.bookingDate.day == date.day &&
        booking.timeSlot == timeSlot &&
        booking.isActive);
  }

  bool isSlotAvailable(String cafeId, DateTime date, String timeSlot) {
    if (isSlotBlocked(cafeId, date, timeSlot)) return false;
    if (isSlotBooked(cafeId, date, timeSlot)) return false;
    return true;
  }

  void blockSlot(String cafeId, DateTime date, String timeSlot, String reason) {
    final blockId = 'block_${DateTime.now().millisecondsSinceEpoch}';
    final block = BlockedSlot(
      id: blockId,
      cafeId: cafeId,
      date: date,
      timeSlot: timeSlot,
      reason: reason,
    );
    _blockedSlots.add(block);
    notifyListeners();

    if (_useFirebase) {
      unawaited(_blockedCol.doc(blockId).set(block.toMap()));
    }
  }

  void unblockSlot(String blockId) {
    _blockedSlots.removeWhere((s) => s.id == blockId);
    notifyListeners();

    if (_useFirebase) {
      unawaited(_blockedCol.doc(blockId).delete());
    }
  }

  // ---------------------------------------------------------------------------
  // Coffee Pass Offerings CRUD
  // ---------------------------------------------------------------------------

  List<CoffeePassOffering> getPassOfferingsForCafe(String cafeId) {
    return _passOfferings.where((p) => p.cafeId == cafeId).toList();
  }

  void createPassOffering(CoffeePassOffering offering) {
    _passOfferings.insert(0, offering);
    notifyListeners();

    if (_useFirebase) {
      unawaited(_offeringsCol.doc(offering.id).set(offering.toMap()));
    }
  }

  void updatePassOffering(CoffeePassOffering updated) {
    final index = _passOfferings.indexWhere((p) => p.id == updated.id);
    if (index != -1) {
      _passOfferings[index] = updated;
    }
    notifyListeners();

    if (_useFirebase) {
      unawaited(_offeringsCol.doc(updated.id).set(updated.toMap(), SetOptions(merge: true)));
    }
  }

  void deletePassOffering(String offeringId) {
    _passOfferings.removeWhere((p) => p.id == offeringId);
    notifyListeners();

    if (_useFirebase) {
      unawaited(_offeringsCol.doc(offeringId).delete());
    }
  }
}