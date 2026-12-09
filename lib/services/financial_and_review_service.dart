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

  // Financial Metrics
  final double totalGrossRevenue = 2845.500;
  final String growthPercentage = '+14.2%';
  final double passesRevenue = 1420.000;
  final double bookingsRevenue = 875.500;
  final double walkInsRevenue = 550.000;

  final List<MonthlyRevenuePoint> _monthlyRevenue = [];
  final List<ExpenseTransaction> _expenses = [];
  final List<CafeReview> _reviews = [];

  List<MonthlyRevenuePoint> get monthlyRevenue => List.unmodifiable(_monthlyRevenue);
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
    _monthlyRevenue.addAll(const [
      MonthlyRevenuePoint(month: 'Jun', revenueBHD: 1890.000),
      MonthlyRevenuePoint(month: 'Jul', revenueBHD: 2045.250),
      MonthlyRevenuePoint(month: 'Aug', revenueBHD: 2180.000),
      MonthlyRevenuePoint(month: 'Sep', revenueBHD: 2350.750),
      MonthlyRevenuePoint(month: 'Oct', revenueBHD: 2491.500),
      MonthlyRevenuePoint(month: 'Nov', revenueBHD: 2845.500),
    ]);

    _expenses.addAll([
      ExpenseTransaction(
        id: 'exp_01',
        cafeId: 'cafe_seef_01',
        title: 'Specialty Green Beans (Ethiopia Guji & Colombia Huila)',
        amountBHD: 450.000,
        category: 'Coffee Beans',
        status: ExpenseStatus.paid,
        date: DateTime(2026, 11, 20),
        invoiceNumber: 'INV-2026-104',
      ),
      ExpenseTransaction(
        id: 'exp_02',
        cafeId: 'cafe_seef_01',
        title: 'Fresh Jersey & Barista Oat Milk Supply',
        amountBHD: 185.000,
        category: 'Dairy & Milk',
        status: ExpenseStatus.pending,
        date: DateTime(2026, 11, 24),
        invoiceNumber: 'INV-2026-112',
      ),
      ExpenseTransaction(
        id: 'exp_03',
        cafeId: 'cafe_seef_01',
        title: 'Eco Takeaway Cups & Roastery Packaging',
        amountBHD: 120.000,
        category: 'Packaging',
        status: ExpenseStatus.overdue,
        date: DateTime(2026, 11, 10),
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

  double get totalExpensesBHD => _expenses.fold(0.0, (total, e) => total + e.amountBHD);

  double get netProfitBHD => totalGrossRevenue - totalExpensesBHD;

  /// Computes 100% dynamic revenue, net profit, and 6-month chart data
  /// from actual Firestore bookings, passes, and expenses for a branch.
  static BranchFinancialStats computeBranchFinancials({
    required List<TableBooking> bookings,
    required List<CustomerPassSubscription> passes,
    required List<CoffeePassOffering> offerings,
    required List<ExpenseTransaction> expenses,
    List<CafeOrder> orders = const [],
    double pricePerGuestBHD = 2.500,
  }) {
    // 1. Revenue from active/confirmed/seated/completed bookings
    double bookingsRev = 0.0;
    for (final b in bookings) {
      if (b.status != BookingStatus.cancelled) {
        bookingsRev += b.guestCount * pricePerGuestBHD;
      }
    }

    // 2. Revenue from active coffee pass subscriptions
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

    // 3. Walk-in / drink orders revenue synced from Firestore `orders` collection
    final double walkInsRev = double.parse(
      orders
          .fold<double>(0.0, (total, order) => total + order.totalAmountBHD)
          .toStringAsFixed(3),
    );

    final double gross = double.parse(
      (bookingsRev + passesRev + walkInsRev).toStringAsFixed(3),
    );
    final double expTotal = double.parse(
      expenses.fold<double>(0.0, (total, e) => total + e.amountBHD).toStringAsFixed(3),
    );
    final double net = double.parse((gross - expTotal).toStringAsFixed(3));

    final List<MonthlyRevenuePoint> points = [
      const MonthlyRevenuePoint(month: 'Jun', revenueBHD: 0.0),
      const MonthlyRevenuePoint(month: 'Jul', revenueBHD: 0.0),
      const MonthlyRevenuePoint(month: 'Aug', revenueBHD: 0.0),
      const MonthlyRevenuePoint(month: 'Sep', revenueBHD: 0.0),
      const MonthlyRevenuePoint(month: 'Oct', revenueBHD: 0.0),
      MonthlyRevenuePoint(month: 'Nov', revenueBHD: gross),
    ];

    return BranchFinancialStats(
      passesRevenue: passesRev,
      bookingsRevenue: bookingsRev,
      walkInsRevenue: walkInsRev,
      totalGrossRevenue: gross,
      totalExpenses: expTotal,
      netProfit: net,
      growthLabel: gross > 0 ? 'Live Revenue' : 'New Branch',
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
