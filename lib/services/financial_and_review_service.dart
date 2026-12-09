import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../data/mock_coffee_data.dart';
import '../models/booking_and_pass_models.dart';
import '../models/financial_and_review_models.dart';
import '../models/order_model.dart';
import 'pass_lifecycle_service.dart';

/// Dynamically computed financial metrics for a specific cafe branch.
class BranchFinancialStats {
  final double passesRevenue;
  final double bookingsRevenue;
  final double walkInsRevenue;
  final double totalGrossRevenue;
  final double totalExpenses;
  final double netProfit;
  final String growthLabel;
  final List<MonthlyRevenuePoint> monthlyPoints;

  const BranchFinancialStats({
    required this.passesRevenue,
    required this.bookingsRevenue,
    required this.walkInsRevenue,
    required this.totalGrossRevenue,
    required this.totalExpenses,
    required this.netProfit,
    required this.growthLabel,
    required this.monthlyPoints,
  });
}

/// Reactive singleton service managing cafe financial analytics, operational
/// expenses, and attribute-based customer reviews via Cloud Firestore streams
/// (with an in-memory fallback for isolated widget/unit tests).
class FinancialAndReviewService extends ChangeNotifier {
  static final FinancialAndReviewService _instance = FinancialAndReviewService._internal();
  factory FinancialAndReviewService() => _instance;

  FinancialAndReviewService._internal() {
    _seedInitialData();
  }

  bool get _useFirebase => Firebase.apps.isNotEmpty;

  CollectionReference<Map<String, dynamic>> get _expensesCol =>
      FirebaseFirestore.instance.collection('expenses');
  CollectionReference<Map<String, dynamic>> get _reviewsCol =>
      FirebaseFirestore.instance.collection('reviews');

  final List<ExpenseTransaction> _expenses = [];
  final List<CafeReview> _reviews = [];

  List<ExpenseTransaction> get allExpenses => List.unmodifiable(_expenses);
  List<CafeReview> get allReviews => List.unmodifiable(_reviews);

  static const List<String> expenseCategories = [
    'Coffee Beans',
    'Dairy & Milk',
    'Packaging',
    'Equipment',
    'Utilities',
  ];

  static const List<Map<String, String>> reviewPhotoPresets = [
    {
      'title': 'Latte Art',
      'url': 'https://images.unsplash.com/photo-1534778101976-62847782c213?auto=format&fit=crop&w=500&q=80',
    },
    {
      'title': 'V60 Pour-Over',
      'url': 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?auto=format&fit=crop&w=500&q=80',
    },
    {
      'title': 'Study Desk',
      'url': 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?auto=format&fit=crop&w=500&q=80',
    },
    {
      'title': 'Spanish Latte',
      'url': 'https://images.unsplash.com/photo-1517701550927-30cf4ba1dba5?auto=format&fit=crop&w=500&q=80',
    },
  ];

  void _seedInitialData() {
    _expenses.addAll([
      ExpenseTransaction(
        id: 'exp_01',
        cafeId: 'cafe_seef_01',
        title: 'Specialty Green Beans (Ethiopia Guji & Colombia Huila)',
        amountBHD: 450.000,
        category: 'Coffee Beans',
        status: ExpenseStatus.paid,
        date: DateTime(2026, 12, 2),
        invoiceNumber: 'INV-2026-104',
      ),
      ExpenseTransaction(
        id: 'exp_02',
        cafeId: 'cafe_seef_01',
        title: 'Fresh Jersey & Barista Oat Milk Supply',
        amountBHD: 185.000,
        category: 'Dairy & Milk',
        status: ExpenseStatus.pending,
        date: DateTime(2026, 12, 6),
        invoiceNumber: 'INV-2026-112',
      ),
      ExpenseTransaction(
        id: 'exp_03',
        cafeId: 'cafe_seef_01',
        title: 'Eco Takeaway Cups & Roastery Packaging',
        amountBHD: 120.000,
        category: 'Packaging',
        status: ExpenseStatus.overdue,
        date: DateTime(2026, 11, 22),
        invoiceNumber: 'INV-2026-098',
      ),
    ]);

    _reviews.addAll([
      CafeReview(
        id: 'rev_01',
        cafeId: 'cafe_seef_01',
        customerName: 'Salem Al-Haddad',
        customerAvatar: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=400&q=80',
        date: DateTime(2026, 11, 22),
        overallRating: 4.9,
        coffeeQualityRating: 5.0,
        wifiRating: 4.9,
        studyVibeRating: 4.8,
        valueForMoneyRating: 4.8,
        comment:
            'Best Ethiopian V60 in Seef! The 150+ Mbps Wi-Fi held up through my entire 3-hour coding sprint and every booth has dual power outlets.',
        photoUrls: const [
          'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?auto=format&fit=crop&w=500&q=80',
          'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?auto=format&fit=crop&w=500&q=80',
        ],
      ),
      CafeReview(
        id: 'rev_02',
        cafeId: 'cafe_seef_01',
        customerName: 'Dana Al-Ghatam',
        customerAvatar: 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=400&q=80',
        date: DateTime(2026, 11, 19),
        overallRating: 4.7,
        coffeeQualityRating: 4.9,
        wifiRating: 4.8,
        studyVibeRating: 4.6,
        valueForMoneyRating: 4.5,
        comment:
            'Morning Espresso Pass makes daily visits effortless. Quiet acoustic design and very attentive baristas.',
        photoUrls: const [
          'https://images.unsplash.com/photo-1534778101976-62847782c213?auto=format&fit=crop&w=500&q=80',
        ],
      ),
      CafeReview(
        id: 'rev_03',
        cafeId: 'cafe_seef_01',
        customerName: 'Zaid Ebrahim',
        customerAvatar: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=400&q=80',
        date: DateTime(2026, 11, 14),
        overallRating: 4.7,
        coffeeQualityRating: 4.8,
        wifiRating: 4.7,
        studyVibeRating: 4.7,
        valueForMoneyRating: 4.5,
        comment:
            'Spanish Latte is consistently balanced. Great natural lighting for afternoon study sessions.',
        photoUrls: const [
          'https://images.unsplash.com/photo-1517701550927-30cf4ba1dba5?auto=format&fit=crop&w=500&q=80',
        ],
      ),
      CafeReview(
        id: 'rev_04',
        cafeId: 'cafe_adliya_02',
        customerName: 'Reem Bu-Khammas',
        customerAvatar: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=400&q=80',
        date: DateTime(2026, 11, 18),
        overallRating: 4.8,
        coffeeQualityRating: 4.9,
        wifiRating: 4.6,
        studyVibeRating: 4.9,
        valueForMoneyRating: 4.7,
        comment:
            'Block 338 garden patio is unbeatable in November weather! Their Cold Brew Summer Pass is great value.',
        photoUrls: const [
          'https://images.unsplash.com/photo-1517256064527-09c73fc73e38?auto=format&fit=crop&w=500&q=80',
        ],
      ),
    ]);
  }

  // ---------------------------------------------------------------------------
  // Real-Time Firestore Streams
  // ---------------------------------------------------------------------------

  Stream<List<ExpenseTransaction>> streamExpensesForCafe(String cafeId) {
    if (!_useFirebase) {
      return Stream<List<ExpenseTransaction>>.value(
        _expenses.where((e) => e.cafeId == cafeId).toList(),
      );
    }
    return _expensesCol.where('cafeId', isEqualTo: cafeId).snapshots().map((snap) {
      final list = snap.docs
          .map((d) => ExpenseTransaction.fromMap(d.data(), docId: d.id))
          .toList();
      list.sort((a, b) => b.date.compareTo(a.date));
      return list;
    });
  }

  Stream<List<CafeReview>> streamReviewsForCafe(String cafeId) {
    if (!_useFirebase) {
      return Stream<List<CafeReview>>.value(getReviewsForCafe(cafeId));
    }
    return _reviewsCol.where('cafeId', isEqualTo: cafeId).snapshots().map((snap) {
      final list = snap.docs
          .map((d) => CafeReview.fromMap(d.data(), docId: d.id))
          .toList();
      list.sort((a, b) => b.date.compareTo(a.date));
      return list;
    });
  }

  // ---------------------------------------------------------------------------
  // Expenses CRUD & Analytics
  // ---------------------------------------------------------------------------

  /// Computes 100% dynamic revenue, net profit, and 6-month chart data
  /// from actual Firestore bookings, passes, and expenses for a branch.
  ///
  /// [bookings] should carry their creation dates so revenue can be bucketed
  /// into calendar months for the trend chart. Bookings seeded without a
  /// reliable date fall back to the current month.
  static BranchFinancialStats computeBranchFinancials({
    required List<TableBooking> bookings,
    required List<CustomerPassSubscription> passes,
    required List<CoffeePassOffering> offerings,
    required List<ExpenseTransaction> expenses,
    List<CafeOrder> orders = const [],
    double pricePerGuestBHD = 2.500,
  }) {
    final now = DateTime.now();
    final monthBuckets = <int, double>{};

    // 1. Revenue from active/confirmed/seated/completed bookings, bucketed by month
    for (final b in bookings) {
      if (b.status == BookingStatus.cancelled) continue;
      final amount = b.guestCount * pricePerGuestBHD;
      final monthKey = DateTime(b.bookingDate.year, b.bookingDate.month).millisecondsSinceEpoch;
      monthBuckets[monthKey] = (monthBuckets[monthKey] ?? 0) + amount;
    }

    // 2. Revenue from active coffee pass subscriptions (current month)
    double passesRev = 0.0;
    for (final p in passes) {
      final matchingOffering = offerings.where(
        (o) => o.passTitle.toLowerCase() == p.passTitle.toLowerCase(),
      );
      if (matchingOffering.isNotEmpty) {
        passesRev += matchingOffering.first.priceBHD;
      } else {
        passesRev += p.totalCups * 2.000;
      }
    }
    if (passesRev > 0) {
      final monthKey = DateTime(now.year, now.month).millisecondsSinceEpoch;
      monthBuckets[monthKey] = (monthBuckets[monthKey] ?? 0) + passesRev;
    }

    // 3. Walk-in / drink orders revenue bucketed by order month
    double walkInsRev = 0.0;
    for (final order in orders) {
      walkInsRev += order.totalAmountBHD;
      final monthKey = DateTime(order.createdAt.year, order.createdAt.month).millisecondsSinceEpoch;
      monthBuckets[monthKey] = (monthBuckets[monthKey] ?? 0) + order.totalAmountBHD;
    }

    // 4. Build the last 6 calendar months (oldest -> newest) for the chart
    final List<MonthlyRevenuePoint> points = [];
    for (int i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i);
      final key = month.millisecondsSinceEpoch;
      final label = const [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ][month.month - 1];
      points.add(MonthlyRevenuePoint(
        month: label,
        revenueBHD: double.parse((monthBuckets[key] ?? 0.0).toStringAsFixed(3)),
      ));
    }

    final double gross = double.parse(
      monthBuckets.values.fold<double>(0.0, (total, v) => total + v).toStringAsFixed(3),
    );
    final double expTotal = double.parse(
      expenses.fold<double>(0.0, (total, e) => total + e.amountBHD).toStringAsFixed(3),
    );
    final double net = double.parse((gross - expTotal).toStringAsFixed(3));

    // Month-over-month growth label comparing the two latest buckets
    final thisMonth = points.last.revenueBHD;
    final prevMonth = points.length >= 2 ? points[points.length - 2].revenueBHD : 0.0;
    String growthLabel;
    if (gross <= 0) {
      growthLabel = 'New Branch';
    } else if (prevMonth <= 0) {
      growthLabel = 'Live Revenue';
    } else {
      final change = ((thisMonth - prevMonth) / prevMonth) * 100;
      growthLabel = '${change >= 0 ? '+' : ''}${change.toStringAsFixed(1)}% vs last month';
    }

    return BranchFinancialStats(
      passesRevenue: double.parse(passesRev.toStringAsFixed(3)),
      bookingsRevenue: double.parse(
        (gross - passesRev - walkInsRev).toStringAsFixed(3),
      ),
      walkInsRevenue: double.parse(walkInsRev.toStringAsFixed(3)),
      totalGrossRevenue: gross,
      totalExpenses: expTotal,
      netProfit: net,
      growthLabel: growthLabel,
      monthlyPoints: points,
    );
  }

  List<ExpenseTransaction> getFilteredExpenses(String statusFilter) {
    if (statusFilter == 'All') return allExpenses;
    return _expenses
        .where((e) => e.status.displayName.toLowerCase() == statusFilter.toLowerCase())
        .toList();
  }

  void addExpense(ExpenseTransaction expense) {
    _expenses.insert(0, expense);
    notifyListeners();

    if (_useFirebase) {
      unawaited(_expensesCol.doc(expense.id).set(expense.toMap()));
    }
  }

  void updateExpenseStatus(String expenseId, ExpenseStatus newStatus) {
    final index = _expenses.indexWhere((e) => e.id == expenseId);
    if (index != -1) {
      _expenses[index] = _expenses[index].copyWith(status: newStatus);
    }
    notifyListeners();

    if (_useFirebase) {
      unawaited(_expensesCol.doc(expenseId).update({'status': newStatus.name}));
    }
  }

  // ---------------------------------------------------------------------------
  // Reviews & Attribute Rating Calculations
  // ---------------------------------------------------------------------------

  List<CafeReview> getReviewsForCafe(String cafeId) {
    return _reviews.where((r) => r.cafeId == cafeId).toList();
  }

  static CafeRatingSummary computeRatingSummary(
    String cafeId,
    List<CafeReview> cafeReviews,
  ) {
    if (cafeReviews.isEmpty) {
      final cafe = MockCoffeeData.getCafeById(cafeId);
      final base = cafe?.rating ?? 4.7;
      return CafeRatingSummary(
        overall: base,
        coffeeQuality: base,
        wifiReliability: base - 0.1,
        studyVibe: base - 0.1,
        valueForMoney: base - 0.2,
        reviewCount: 0,
      );
    }

    double sumOverall = 0;
    double sumCoffee = 0;
    double sumWifi = 0;
    double sumVibe = 0;
    double sumValue = 0;

    for (final r in cafeReviews) {
      sumOverall += r.overallRating;
      sumCoffee += r.coffeeQualityRating;
      sumWifi += r.wifiRating;
      sumVibe += r.studyVibeRating;
      sumValue += r.valueForMoneyRating;
    }

    final count = cafeReviews.length;
    return CafeRatingSummary(
      overall: sumOverall / count,
      coffeeQuality: sumCoffee / count,
      wifiReliability: sumWifi / count,
      studyVibe: sumVibe / count,
      valueForMoney: sumValue / count,
      reviewCount: count,
    );
  }

  CafeRatingSummary getCafeRatingSummary(String cafeId) {
    return computeRatingSummary(cafeId, getReviewsForCafe(cafeId));
  }

  void addReview(CafeReview newReview) {
    _reviews.insert(0, newReview);

    final summary = getCafeRatingSummary(newReview.cafeId);
    final updatedRating = double.parse(summary.overall.toStringAsFixed(1));
    final cafeIndex = MockCoffeeData.mockCafes.indexWhere((c) => c.id == newReview.cafeId);
    if (cafeIndex != -1) {
      final existingCafe = MockCoffeeData.mockCafes[cafeIndex];
      MockCoffeeData.mockCafes[cafeIndex] = existingCafe.copyWith(rating: updatedRating);
    }

    notifyListeners();

    if (_useFirebase) {
      unawaited(_reviewsCol.doc(newReview.id).set(newReview.toMap()));
      unawaited(
        FirebaseFirestore.instance
            .collection('cafes')
            .doc(newReview.cafeId)
            .update({'rating': updatedRating}),
      );
    }
  }
}
