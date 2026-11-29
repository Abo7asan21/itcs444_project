import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../models/booking_and_pass_models.dart';
import 'pass_lifecycle_service.dart';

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
