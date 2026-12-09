import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../models/booking_and_pass_models.dart';
import 'booking_service.dart';

DateTime _parseLifecycleDate(dynamic raw) {
  if (raw is Timestamp) return raw.toDate();
  if (raw is DateTime) return raw;
  if (raw is String) return DateTime.tryParse(raw) ?? DateTime.now();
  return DateTime.now();
}

/// Status workflow for barista orders, table services, and pass redemptions.
enum BaristaWorkStatus {
  scheduled,
  inProgress,
  completed,
}

extension BaristaWorkStatusExtension on BaristaWorkStatus {
  String get displayName {
    switch (this) {
      case BaristaWorkStatus.scheduled:
        return 'Scheduled';
      case BaristaWorkStatus.inProgress:
        return 'In Progress';
      case BaristaWorkStatus.completed:
        return 'Completed';
    }
  }

  Color get badgeColor {
    switch (this) {
      case BaristaWorkStatus.scheduled:
        return const Color(0xFF1976D2); // Material Blue
      case BaristaWorkStatus.inProgress:
        return const Color(0xFFF57C00); // Amber / Orange
      case BaristaWorkStatus.completed:
        return const Color(0xFF2E7D32); // Forest Green
    }
  }

  IconData get icon {
    switch (this) {
      case BaristaWorkStatus.scheduled:
        return Icons.schedule_rounded;
      case BaristaWorkStatus.inProgress:
        return Icons.coffee_maker_rounded;
      case BaristaWorkStatus.completed:
        return Icons.check_circle_rounded;
    }
  }
}

/// Represents an active customer coffee pass subscription.
class CustomerPassSubscription {
  final String id;
  final String passCode; // e.g., 'PASS-2026-BH-01'
  final String customerId;
  final String customerName;
  final String customerEmail;
  final String cafeId;
  final String cafeName;
  final String passTitle;
  final int totalCups;
  final int remainingCups;
  final DateTime expiryDate;
  final String redemptionCode; // 4-digit code e.g., 'RR-4921'
  final List<String> redemptionHistory;

  const CustomerPassSubscription({
    required this.id,
    required this.passCode,
    required this.customerId,
    required this.customerName,
    required this.customerEmail,
    required this.cafeId,
    required this.cafeName,
    required this.passTitle,
    required this.totalCups,
    required this.remainingCups,
    required this.expiryDate,
    required this.redemptionCode,
    this.redemptionHistory = const [],
  });

  bool get isActive => remainingCups > 0 && expiryDate.isAfter(DateTime.now());
  int get redeemedCups => totalCups - remainingCups;
  double get progress => totalCups > 0 ? (remainingCups / totalCups).clamp(0.0, 1.0) : 0.0;

  String get formattedExpiry {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[expiryDate.month - 1]} ${expiryDate.day}, ${expiryDate.year}';
  }

  CustomerPassSubscription copyWith({
    String? id,
    String? passCode,
    String? customerId,
    String? customerName,
    String? customerEmail,
    String? cafeId,
    String? cafeName,
    String? passTitle,
    int? totalCups,
    int? remainingCups,
    DateTime? expiryDate,
    String? redemptionCode,
    List<String>? redemptionHistory,
  }) {
    return CustomerPassSubscription(
      id: id ?? this.id,
      passCode: passCode ?? this.passCode,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerEmail: customerEmail ?? this.customerEmail,
      cafeId: cafeId ?? this.cafeId,
      cafeName: cafeName ?? this.cafeName,
      passTitle: passTitle ?? this.passTitle,
      totalCups: totalCups ?? this.totalCups,
      remainingCups: remainingCups ?? this.remainingCups,
      expiryDate: expiryDate ?? this.expiryDate,
      redemptionCode: redemptionCode ?? this.redemptionCode,
      redemptionHistory: redemptionHistory ?? this.redemptionHistory,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'passCode': passCode,
      'userId': customerId,
      'customerId': customerId,
      'customerName': customerName,
      'customerEmail': customerEmail,
      'cafeId': cafeId,
      'cafeName': cafeName,
      'passTitle': passTitle,
      'totalCups': totalCups,
      'remainingCups': remainingCups,
      'expiryDate': Timestamp.fromDate(expiryDate),
      'redemptionCode': redemptionCode,
      'redemptionHistory': redemptionHistory,
    };
  }

  factory CustomerPassSubscription.fromMap(Map<String, dynamic> map, {String? docId}) {
    return CustomerPassSubscription(
      id: docId ?? (map['id'] as String? ?? ''),
      passCode: map['passCode'] as String? ?? '',
      customerId: map['customerId'] as String? ?? (map['userId'] as String? ?? ''),
      customerName: map['customerName'] as String? ?? '',
      customerEmail: map['customerEmail'] as String? ?? '',
      cafeId: map['cafeId'] as String? ?? '',
      cafeName: map['cafeName'] as String? ?? '',
      passTitle: map['passTitle'] as String? ?? '',
      totalCups: (map['totalCups'] as num?)?.toInt() ?? 10,
      remainingCups: (map['remainingCups'] as num?)?.toInt() ?? 0,
      expiryDate: _parseLifecycleDate(map['expiryDate']),
      redemptionCode: map['redemptionCode'] as String? ?? 'RR-0000',
      redemptionHistory: (map['redemptionHistory'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const <String>[],
    );
  }
}

/// Represents an active work session in the barista queue.
class BaristaServiceSession {
  final String id;
  final String cafeId;
  final String cafeName;
  final String customerName;
  final String customerPhone;
  final String? passSubscriptionId;
  final String? bookingId;
  final String serviceType; // 'Pass Cup Redemption' or 'Table Reservation'
  final String details; // e.g. 'Single Origin Ethiopian V60'
  final BaristaWorkStatus status;
  final String? proofPhotoUrl;
  final DateTime createdAt;
  final DateTime? completedAt;

  const BaristaServiceSession({
    required this.id,
    required this.cafeId,
    required this.cafeName,
    required this.customerName,
    required this.customerPhone,
    this.passSubscriptionId,
    this.bookingId,
    required this.serviceType,
    required this.details,
    this.status = BaristaWorkStatus.scheduled,
    this.proofPhotoUrl,
    required this.createdAt,
    this.completedAt,
  });

  bool get isCompleted => status == BaristaWorkStatus.completed;

  BaristaServiceSession copyWith({
    String? id,
    String? cafeId,
    String? cafeName,
    String? customerName,
    String? customerPhone,
    String? passSubscriptionId,
    String? bookingId,
    String? serviceType,
    String? details,
    BaristaWorkStatus? status,
    String? proofPhotoUrl,
    DateTime? createdAt,
    DateTime? completedAt,
  }) {
    return BaristaServiceSession(
      id: id ?? this.id,
      cafeId: cafeId ?? this.cafeId,
      cafeName: cafeName ?? this.cafeName,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      passSubscriptionId: passSubscriptionId ?? this.passSubscriptionId,
      bookingId: bookingId ?? this.bookingId,
      serviceType: serviceType ?? this.serviceType,
      details: details ?? this.details,
      status: status ?? this.status,
      proofPhotoUrl: proofPhotoUrl ?? this.proofPhotoUrl,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'cafeId': cafeId,
      'cafeName': cafeName,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'passSubscriptionId': passSubscriptionId,
      'bookingId': bookingId,
      'serviceType': serviceType,
      'details': details,
      'status': status.name,
      'proofPhotoUrl': proofPhotoUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
    };
  }

  factory BaristaServiceSession.fromMap(Map<String, dynamic> map, {String? docId}) {
    final statusName = map['status'] as String? ?? 'scheduled';
    final parsedStatus = BaristaWorkStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => BaristaWorkStatus.scheduled,
    );

    return BaristaServiceSession(
      id: docId ?? (map['id'] as String? ?? ''),
      cafeId: map['cafeId'] as String? ?? '',
      cafeName: map['cafeName'] as String? ?? '',
      customerName: map['customerName'] as String? ?? '',
      customerPhone: map['customerPhone'] as String? ?? '',
      passSubscriptionId: map['passSubscriptionId'] as String?,
      bookingId: map['bookingId'] as String?,
      serviceType: map['serviceType'] as String? ?? 'Pass Cup Redemption',
      details: map['details'] as String? ?? '',
      status: parsedStatus,
      proofPhotoUrl: map['proofPhotoUrl'] as String?,
      createdAt: _parseLifecycleDate(map['createdAt']),
      completedAt: map['completedAt'] != null ? _parseLifecycleDate(map['completedAt']) : null,
    );
  }
}

/// Central reactive service managing the coffee pass redemption lifecycle,
/// barista work status pipeline, and proof-of-serving updates via Cloud Firestore streams.
class PassLifecycleService extends ChangeNotifier {
  static final PassLifecycleService _instance = PassLifecycleService._internal();
  factory PassLifecycleService() => _instance;

  PassLifecycleService._internal() {
    _seedInitialData();
  }

  bool get _useFirebase => Firebase.apps.isNotEmpty;

  CollectionReference<Map<String, dynamic>> get _passesCol =>
      FirebaseFirestore.instance.collection('passes');
  CollectionReference<Map<String, dynamic>> get _sessionsCol =>
      FirebaseFirestore.instance.collection('barista_sessions');

  final List<CustomerPassSubscription> _subscriptions = [];
  final List<BaristaServiceSession> _sessions = [];
  final Map<String, int> _dailyCompletedCounters = {};
  String _dailyCounterDate = '';

  List<CustomerPassSubscription> get allSubscriptions => List.unmodifiable(_subscriptions);
  List<BaristaServiceSession> get allSessions => List.unmodifiable(_sessions);

  static const List<Map<String, String>> proofPhotoPresets = [
    {
      'title': 'V60 Pour-over Pour',
      'url': 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?auto=format&fit=crop&w=500&q=80',
    },
    {
      'title': 'Latte Art Heart',
      'url': 'https://images.unsplash.com/photo-1534778101976-62847782c213?auto=format&fit=crop&w=500&q=80',
    },
    {
      'title': 'Spanish Latte Layers',
      'url': 'https://images.unsplash.com/photo-1517701550927-30cf4ba1dba5?auto=format&fit=crop&w=500&q=80',
    },
    {
      'title': 'Nitro Cold Brew Glass',
      'url': 'https://images.unsplash.com/photo-1517256064527-09c73fc73e38?auto=format&fit=crop&w=500&q=80',
    },
  ];

  void _seedInitialData() {
    _subscriptions.add(
      CustomerPassSubscription(
        id: 'sub_salem_01',
        passCode: 'PASS-2026-BH-01',
        customerId: 'user_cust_01',
        customerName: 'Salem Al-Haddad',
        customerEmail: 'salem@roastradar.bh',
        cafeId: 'cafe_seef_01',
        cafeName: 'Roast Craft Coffee Roasters',
        passTitle: 'Specialty V60 Explorer Pass',
        totalCups: 10,
        remainingCups: 8,
        expiryDate: DateTime(2027, 1, 31),
        redemptionCode: 'RR-4921',
        redemptionHistory: const [
          'Redeemed 1 cup (Ethiopian Guji) on Nov 18',
          'Redeemed 1 cup (Colombian Geisha) on Nov 19',
        ],
      ),
    );

    _subscriptions.add(
      CustomerPassSubscription(
        id: 'sub_dana_02',
        passCode: 'PASS-2026-BH-02',
        customerId: 'user_customer_02',
        customerName: 'Dana Al-Ghatam',
        customerEmail: 'dana@roastradar.bh',
        cafeId: 'cafe_seef_01',
        cafeName: 'Roast Craft Coffee Roasters',
        passTitle: 'Unlimited Morning Espresso Pass',
        totalCups: 30,
        remainingCups: 19,
        expiryDate: DateTime(2027, 2, 15),
        redemptionCode: 'RR-3382',
        redemptionHistory: const [
          'Redeemed Double Espresso on Nov 19',
        ],
      ),
    );

    _subscriptions.add(
      CustomerPassSubscription(
        id: 'sub_hasan_03',
        passCode: 'PASS-2026-BH-03',
        customerId: 'user_customer_03',
        customerName: 'Hasan Radhi',
        customerEmail: 'hasan@roastradar.bh',
        cafeId: 'cafe_adliya_02',
        cafeName: 'The Dot Specialty Lab',
        passTitle: 'Spanish Latte Connoisseur Card',
        totalCups: 5,
        remainingCups: 3,
        expiryDate: DateTime(2027, 1, 5),
        redemptionCode: 'RR-8819',
      ),
    );

    _sessions.addAll([
      BaristaServiceSession(
        id: 'sess_01',
        cafeId: 'cafe_seef_01',
        cafeName: 'Roast Craft Coffee Roasters',
        customerName: 'Salem Al-Haddad',
        customerPhone: '39123456',
        passSubscriptionId: 'sub_salem_01',
        serviceType: 'Pass Cup Redemption',
        details: 'Single Origin Ethiopian Yirgacheffe V60',
        status: BaristaWorkStatus.scheduled,
        createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
      ),
      BaristaServiceSession(
        id: 'sess_02',
        cafeId: 'cafe_seef_01',
        cafeName: 'Roast Craft Coffee Roasters',
        customerName: 'Fatima Al-Doseri',
        customerPhone: '38112233',
        bookingId: 'book_02',
        serviceType: 'Table Reservation',
        details: 'Main Espresso Lounge • 4 Guests • Seated',
        status: BaristaWorkStatus.inProgress,
        createdAt: DateTime.now().subtract(const Duration(minutes: 35)),
      ),
      BaristaServiceSession(
        id: 'sess_03',
        cafeId: 'cafe_seef_01',
        cafeName: 'Roast Craft Coffee Roasters',
        customerName: 'Dana Al-Ghatam',
        customerPhone: '39990011',
        passSubscriptionId: 'sub_dana_02',
        serviceType: 'Pass Cup Redemption',
        details: 'Double Espresso Morning Shot',
        status: BaristaWorkStatus.completed,
        proofPhotoUrl: 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?auto=format&fit=crop&w=500&q=80',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        completedAt: DateTime.now().subtract(const Duration(hours: 1)),
      ),
    ]);

    final seedNow = DateTime.now();
    _dailyCounterDate = '${seedNow.year}-${seedNow.month}-${seedNow.day}';
    _dailyCompletedCounters['cafe_seef_01'] = 14;
    _dailyCompletedCounters['cafe_adliya_02'] = 9;
  }

  // ---------------------------------------------------------------------------
  // Real-Time Firestore Streams
  // ---------------------------------------------------------------------------

  Stream<List<CustomerPassSubscription>> streamPassesForCustomer({
    String? userId,
    String? customerName,
  }) {
    if (!_useFirebase) {
      return Stream<List<CustomerPassSubscription>>.value(
        getPassesForCustomer(customerName ?? 'Salem Al-Haddad'),
      );
    }

    final Query<Map<String, dynamic>> query = (customerName != null && customerName.isNotEmpty)
        ? _passesCol.where('customerName', isEqualTo: customerName)
        : _passesCol.where('userId', isEqualTo: userId ?? '');

    return query.snapshots().map((snap) {
      return snap.docs
          .map((d) => CustomerPassSubscription.fromMap(d.data(), docId: d.id))
          .toList();
    });
  }

  Stream<List<CustomerPassSubscription>> streamPassesForCafe(String cafeId) {
    if (!_useFirebase) {
      return Stream<List<CustomerPassSubscription>>.value(getPassesForCafe(cafeId));
    }
    return _passesCol.where('cafeId', isEqualTo: cafeId).snapshots().map((snap) {
      return snap.docs
          .map((d) => CustomerPassSubscription.fromMap(d.data(), docId: d.id))
          .toList();
    });
  }

  Stream<List<BaristaServiceSession>> streamSessionsForCafe(String cafeId) {
    if (!_useFirebase) {
      return Stream<List<BaristaServiceSession>>.value(getSessionsForCafe(cafeId));
    }
    return _sessionsCol.where('cafeId', isEqualTo: cafeId).snapshots().map((snap) {
      final list = snap.docs
          .map((d) => BaristaServiceSession.fromMap(d.data(), docId: d.id))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  // ---------------------------------------------------------------------------
  // Customer Subscriptions Queries & Actions
  // ---------------------------------------------------------------------------

  List<CustomerPassSubscription> getPassesForCustomer(String customerName) {
    return _subscriptions
        .where((s) => s.customerName.toLowerCase() == customerName.toLowerCase())
        .toList();
  }

  List<CustomerPassSubscription> getPassesForCafe(String cafeId) {
    return _subscriptions.where((s) => s.cafeId == cafeId).toList();
  }

  CustomerPassSubscription? getPassById(String id) {
    try {
      return _subscriptions.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Requests a cup redemption: validates the pass is active (cups remaining
  /// and not expired), rotates the redemption code, and enqueues a barista
  /// session. [customerPhone] is carried from the logged-in customer for the
  /// barista workflow card. Returns the new code, or `null` when the pass
  /// cannot be redeemed.
  String? requestCupRedemption({
    required CustomerPassSubscription subscription,
    required String drinkChoice,
    String customerPhone = '',
  }) {
    if (!subscription.isActive) {
      return null;
    }
    final code = 'RR-${1000 + Random().nextInt(9000)}';
    final index = _subscriptions.indexWhere((s) => s.id == subscription.id);
    if (index != -1) {
      _subscriptions[index] = _subscriptions[index].copyWith(redemptionCode: code);
    }

    final sessionId = 'sess_${DateTime.now().millisecondsSinceEpoch}';
    final newSession = BaristaServiceSession(
      id: sessionId,
      cafeId: subscription.cafeId,
      cafeName: subscription.cafeName,
      customerName: subscription.customerName,
      customerPhone: customerPhone,
      passSubscriptionId: subscription.id,
      serviceType: 'Pass Cup Redemption',
      details: drinkChoice.isNotEmpty ? drinkChoice : '${subscription.passTitle} (Cup Request)',
      status: BaristaWorkStatus.scheduled,
      createdAt: DateTime.now(),
    );

    _sessions.insert(0, newSession);
    notifyListeners();

    if (_useFirebase) {
      unawaited(_passesCol.doc(subscription.id).update({'redemptionCode': code}));
      unawaited(_sessionsCol.doc(sessionId).set(newSession.toMap()));
    }
    return code;
  }

  bool decrementPassCounter(String passId, {String? notes}) {
    final index = _subscriptions.indexWhere((s) => s.id == passId);
    final logEntry = notes ?? 'Redeemed 1 cup on ${_formatCurrentTimestamp()}';

    if (index != -1) {
      final current = _subscriptions[index];
      if (current.remainingCups <= 0) return false;
      final updatedRemaining = current.remainingCups - 1;
      final updatedHistory = List<String>.from(current.redemptionHistory)..insert(0, logEntry);

      _subscriptions[index] = current.copyWith(
        remainingCups: updatedRemaining,
        redemptionHistory: updatedHistory,
      );
    }
    notifyListeners();

    if (_useFirebase) {
      unawaited(
        _passesCol.doc(passId).update({
          'remainingCups': FieldValue.increment(-1),
          'redemptionHistory': FieldValue.arrayUnion([logEntry]),
        }),
      );
      return true;
    }
    return index != -1;
  }

  CustomerPassSubscription purchasePass({
    required String customerId,
    required String customerName,
    required String customerEmail,
    required String cafeId,
    required String cafeName,
    required String passTitle,
    required int totalCups,
    required int validityDays,
  }) {
    final docId = 'sub_${DateTime.now().millisecondsSinceEpoch}';
    final newPass = CustomerPassSubscription(
      id: docId,
      passCode: 'PASS-${DateTime.now().year}-BH-${10 + _subscriptions.length}',
      customerId: customerId,
      customerName: customerName,
      customerEmail: customerEmail,
      cafeId: cafeId,
      cafeName: cafeName,
      passTitle: passTitle,
      totalCups: totalCups,
      remainingCups: totalCups,
      expiryDate: DateTime.now().add(Duration(days: validityDays)),
      redemptionCode: 'RR-${1000 + Random().nextInt(9000)}',
    );

    _subscriptions.insert(0, newPass);
    notifyListeners();

    if (_useFirebase) {
      unawaited(_passesCol.doc(docId).set(newPass.toMap()));
    }
    return newPass;
  }

  // ---------------------------------------------------------------------------
  // Barista Workflow Pipeline & Proof Photo
  // ---------------------------------------------------------------------------

  List<BaristaServiceSession> getSessionsForCafe(String cafeId) {
    return _sessions.where((s) => s.cafeId == cafeId).toList();
  }

  /// Automatically enqueues a newly created [TableBooking] into the barista's
  /// live work queue (`Scheduled` -> `In Progress` -> `Completed`).
  void enqueueBookingSession(TableBooking booking) {
    final sessionId = 'sess_${booking.id}';
    final session = BaristaServiceSession(
      id: sessionId,
      cafeId: booking.cafeId,
      cafeName: booking.cafeName,
      customerName: booking.customerName,
      customerPhone: booking.customerPhone,
      bookingId: booking.id,
      serviceType: 'Table Reservation',
      details: '${booking.seatingZone} • ${booking.guestCount} Guests • ${booking.timeSlot}',
      status: BaristaWorkStatus.scheduled,
      createdAt: DateTime.now(),
    );

    _sessions.insert(0, session);
    notifyListeners();

    if (_useFirebase) {
      unawaited(_sessionsCol.doc(sessionId).set(session.toMap()));
    }
  }

  int getCompletedSessionsCountForCafe(String cafeId) {
    // Reset the "served today" counter when the calendar day changes.
    final today = DateTime.now();
    final todayKey = '${today.year}-${today.month}-${today.day}';
    if (_dailyCounterDate != todayKey) {
      _dailyCompletedCounters.clear();
      _dailyCounterDate = todayKey;
    }
    return _dailyCompletedCounters[cafeId] ?? 0;
  }

  bool advanceSessionStatus(
    String sessionId,
    BaristaWorkStatus newStatus, {
    String? proofPhotoUrl,
    String? passSubscriptionIdOverride,
    String? bookingIdOverride,
    String? detailsOverride,
  }) {
    final index = _sessions.indexWhere((s) => s.id == sessionId);
    final currentSession = index != -1 ? _sessions[index] : null;
    // Guard: an already-completed session must not be advanced again
    // (would double-count the daily counter and deduct two cups).
    if (currentSession != null && currentSession.isCompleted) return false;

    final isNowCompleted = newStatus == BaristaWorkStatus.completed;
    final now = DateTime.now();

    String? passId = passSubscriptionIdOverride;
    String? bookingId = bookingIdOverride;
    String details = detailsOverride ?? 'Specialty Coffee Order';

    if (currentSession != null) {
      passId ??= currentSession.passSubscriptionId;
      bookingId ??= currentSession.bookingId;
      details = currentSession.details;

      _sessions[index] = currentSession.copyWith(
        status: newStatus,
        proofPhotoUrl: proofPhotoUrl ?? currentSession.proofPhotoUrl,
        completedAt: isNowCompleted ? now : currentSession.completedAt,
      );

      if (isNowCompleted) {
        _dailyCompletedCounters[currentSession.cafeId] = (_dailyCompletedCounters[currentSession.cafeId] ?? 0) + 1;
      }
    }

    // Sync linked TableBooking status so Customer Profile ("My Table Reservations") updates live
    if (bookingId != null && bookingId.isNotEmpty) {
      if (newStatus == BaristaWorkStatus.inProgress) {
        BookingService().updateBookingStatus(bookingId, BookingStatus.seated);
      } else if (isNowCompleted) {
        BookingService().updateBookingStatus(bookingId, BookingStatus.completed);
      }
    }

    if (isNowCompleted && passId != null && passId.isNotEmpty) {
      decrementPassCounter(
        passId,
        notes: 'Served "$details" by barista at ${_formatCurrentTimestamp()}',
      );
    }

    notifyListeners();

    if (_useFirebase) {
      final updateMap = <String, Object?>{
        'status': newStatus.name,
      };
      if (proofPhotoUrl != null) {
        updateMap['proofPhotoUrl'] = proofPhotoUrl;
      }
      if (isNowCompleted) {
        updateMap['completedAt'] = Timestamp.fromDate(now);
      }
      unawaited(_sessionsCol.doc(sessionId).update(updateMap));
      return true;
    }
    return index != -1;
  }

  String _formatCurrentTimestamp() {
    final now = DateTime.now();
    final hour = now.hour > 12 ? now.hour - 12 : (now.hour == 0 ? 12 : now.hour);
    final period = now.hour >= 12 ? 'PM' : 'AM';
    final minute = now.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }
}
