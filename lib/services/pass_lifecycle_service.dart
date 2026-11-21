import 'dart:math';
import 'package:flutter/material.dart';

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
}

/// Central reactive service managing the coffee pass redemption lifecycle,
/// barista work status pipeline, and proof-of-serving updates.
class PassLifecycleService extends ChangeNotifier {
  static final PassLifecycleService _instance = PassLifecycleService._internal();
  factory PassLifecycleService() => _instance;

  PassLifecycleService._internal() {
    _seedInitialData();
  }

  final List<CustomerPassSubscription> _subscriptions = [];
  final List<BaristaServiceSession> _sessions = [];
  final Map<String, int> _dailyCompletedCounters = {};

  List<CustomerPassSubscription> get allSubscriptions => List.unmodifiable(_subscriptions);
  List<BaristaServiceSession> get allSessions => List.unmodifiable(_sessions);

  // Curated specialty coffee proof photos for barista completion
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
    // Pre-seed active passes required by brief:
    // Salem (Customer): 8/10 cups remaining
    _subscriptions.add(
      CustomerPassSubscription(
        id: 'sub_salem_01',
        passCode: 'PASS-2026-BH-01',
        customerId: 'user_customer_01',
        customerName: 'Salem Al-Haddad',
        customerEmail: 'salem@roastradar.bh',
        cafeId: 'cafe_seef_01',
        cafeName: 'Roast Craft Coffee Roasters',
        passTitle: 'Specialty V60 Explorer Pass',
        totalCups: 10,
        remainingCups: 8,
        expiryDate: DateTime(2026, 12, 15),
        redemptionCode: 'RR-4921',
        redemptionHistory: const [
          'Redeemed 1 cup (Ethiopian Guji) on Nov 18',
          'Redeemed 1 cup (Colombian Geisha) on Nov 19',
        ],
      ),
    );

    // Dana Al-Ghatam: 19/30 cups remaining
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
        expiryDate: DateTime(2026, 11, 30),
        redemptionCode: 'RR-3382',
        redemptionHistory: const [
          'Redeemed Double Espresso on Nov 19',
        ],
      ),
    );

    // Hasan Radhi: 3/5 cups remaining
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
        expiryDate: DateTime(2026, 12, 5),
        redemptionCode: 'RR-8819',
      ),
    );

    // Pre-seed barista work sessions for Roast Craft (cafe_seef_01)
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

    _dailyCompletedCounters['cafe_seef_01'] = 14;
    _dailyCompletedCounters['cafe_adliya_02'] = 9;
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

  /// Customer requests a redemption session at the counter.
  String requestCupRedemption({
    required CustomerPassSubscription subscription,
    required String drinkChoice,
  }) {
    // Generate new redemption code if needed
    final code = 'RR-${1000 + Random().nextInt(9000)}';
    final index = _subscriptions.indexWhere((s) => s.id == subscription.id);
    if (index != -1) {
      _subscriptions[index] = _subscriptions[index].copyWith(redemptionCode: code);
    }

    // Create a barista work session in Scheduled state
    final newSession = BaristaServiceSession(
      id: 'sess_${DateTime.now().millisecondsSinceEpoch}',
      cafeId: subscription.cafeId,
      cafeName: subscription.cafeName,
      customerName: subscription.customerName,
      customerPhone: '39123456',
      passSubscriptionId: subscription.id,
      serviceType: 'Pass Cup Redemption',
      details: drinkChoice.isNotEmpty ? drinkChoice : '${subscription.passTitle} (Cup Request)',
      status: BaristaWorkStatus.scheduled,
      createdAt: DateTime.now(),
    );

    _sessions.insert(0, newSession);
    notifyListeners();
    return code;
  }

  /// Directly decrements pass counter by 1.
  bool decrementPassCounter(String passId, {String? notes}) {
    final index = _subscriptions.indexWhere((s) => s.id == passId);
    if (index == -1) return false;

    final current = _subscriptions[index];
    if (current.remainingCups <= 0) return false;

    final updatedRemaining = current.remainingCups - 1;
    final logEntry = notes ?? 'Redeemed 1 cup on ${_formatCurrentTimestamp()}';
    final updatedHistory = List<String>.from(current.redemptionHistory)..insert(0, logEntry);

    _subscriptions[index] = current.copyWith(
      remainingCups: updatedRemaining,
      redemptionHistory: updatedHistory,
    );

    notifyListeners();
    return true;
  }

  /// Customer purchases/subscribes to a new pass bundle.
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
    final newPass = CustomerPassSubscription(
      id: 'sub_${DateTime.now().millisecondsSinceEpoch}',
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
    return newPass;
  }

  // ---------------------------------------------------------------------------
  // Barista Workflow Pipeline & Proof Photo
  // ---------------------------------------------------------------------------

  List<BaristaServiceSession> getSessionsForCafe(String cafeId) {
    return _sessions.where((s) => s.cafeId == cafeId).toList();
  }

  int getCompletedSessionsCountForCafe(String cafeId) {
    return _dailyCompletedCounters[cafeId] ?? 0;
  }

  /// Advances a session: Scheduled -> In Progress -> Completed.
  /// When transitioning to Completed, automatically decrements customer's pass.
  bool advanceSessionStatus(
    String sessionId,
    BaristaWorkStatus newStatus, {
    String? proofPhotoUrl,
  }) {
    final index = _sessions.indexWhere((s) => s.id == sessionId);
    if (index == -1) return false;

    final current = _sessions[index];
    final isNowCompleted = newStatus == BaristaWorkStatus.completed;

    _sessions[index] = current.copyWith(
      status: newStatus,
      proofPhotoUrl: proofPhotoUrl ?? current.proofPhotoUrl,
      completedAt: isNowCompleted ? DateTime.now() : current.completedAt,
    );

    // If completed and tied to a pass subscription, decrement pass counter!
    if (isNowCompleted && current.passSubscriptionId != null) {
      decrementPassCounter(
        current.passSubscriptionId!,
        notes: 'Served "${current.details}" by barista at ${_formatCurrentTimestamp()}',
      );
    }

    // Increment branch completed counter
    if (isNowCompleted) {
      _dailyCompletedCounters[current.cafeId] = (_dailyCompletedCounters[current.cafeId] ?? 0) + 1;
    }

    notifyListeners();
    return true;
  }

  String _formatCurrentTimestamp() {
    final now = DateTime.now();
    final hour = now.hour > 12 ? now.hour - 12 : (now.hour == 0 ? 12 : now.hour);
    final period = now.hour >= 12 ? 'PM' : 'AM';
    final minute = now.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }
}
