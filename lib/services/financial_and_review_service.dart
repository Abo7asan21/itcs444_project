import 'package:flutter/foundation.dart';
import '../data/mock_coffee_data.dart';
import '../models/financial_and_review_models.dart';

/// Reactive singleton service managing cafe financial analytics, operational
/// expenses, and attribute-based customer reviews with photo galleries.
class FinancialAndReviewService extends ChangeNotifier {
  static final FinancialAndReviewService _instance = FinancialAndReviewService._internal();
  factory FinancialAndReviewService() => _instance;

  FinancialAndReviewService._internal() {
    _seedInitialData();
  }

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
    // 6-Month Revenue History (Jun to Nov 2026)
    _monthlyRevenue.addAll(const [
      MonthlyRevenuePoint(month: 'Jun', revenueBHD: 1890.000),
      MonthlyRevenuePoint(month: 'Jul', revenueBHD: 2045.250),
      MonthlyRevenuePoint(month: 'Aug', revenueBHD: 2180.000),
      MonthlyRevenuePoint(month: 'Sep', revenueBHD: 2350.750),
      MonthlyRevenuePoint(month: 'Oct', revenueBHD: 2491.500),
      MonthlyRevenuePoint(month: 'Nov', revenueBHD: 2845.500),
    ]);

    // Pre-seeded operational expenses from brief
    _expenses.addAll([
      ExpenseTransaction(
        id: 'exp_01',
        title: 'Specialty Green Beans (Ethiopia Guji & Colombia Huila)',
        amountBHD: 450.000,
        category: 'Coffee Beans',
        status: ExpenseStatus.paid,
        date: DateTime(2026, 11, 20),
        invoiceNumber: 'INV-2026-104',
      ),
      ExpenseTransaction(
        id: 'exp_02',
        title: 'Fresh Jersey & Barista Oat Milk Supply',
        amountBHD: 185.000,
        category: 'Dairy & Milk',
        status: ExpenseStatus.pending,
        date: DateTime(2026, 11, 24),
        invoiceNumber: 'INV-2026-112',
      ),
      ExpenseTransaction(
        id: 'exp_03',
        title: 'Eco Takeaway Cups & Roastery Packaging',
        amountBHD: 120.000,
        category: 'Packaging',
        status: ExpenseStatus.overdue,
        date: DateTime(2026, 11, 10),
        invoiceNumber: 'INV-2026-098',
      ),
    ]);

    // Pre-seeded attribute-based reviews for Roast Craft & The Dot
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
  // Expenses CRUD & Analytics
  // ---------------------------------------------------------------------------

  double get totalExpensesBHD => _expenses.fold(0.0, (sum, e) => sum + e.amountBHD);

  double get netProfitBHD => totalGrossRevenue - totalExpensesBHD;

  List<ExpenseTransaction> getFilteredExpenses(String statusFilter) {
    if (statusFilter == 'All') return allExpenses;
    return _expenses
        .where((e) => e.status.displayName.toLowerCase() == statusFilter.toLowerCase())
        .toList();
  }

  void addExpense(ExpenseTransaction expense) {
    _expenses.insert(0, expense);
    notifyListeners();
  }

  void updateExpenseStatus(String expenseId, ExpenseStatus newStatus) {
    final index = _expenses.indexWhere((e) => e.id == expenseId);
    if (index != -1) {
      _expenses[index] = _expenses[index].copyWith(status: newStatus);
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Reviews & Attribute Rating Calculations
  // ---------------------------------------------------------------------------

  List<CafeReview> getReviewsForCafe(String cafeId) {
    return _reviews.where((r) => r.cafeId == cafeId).toList();
  }

  CafeRatingSummary getCafeRatingSummary(String cafeId) {
    final cafeReviews = getReviewsForCafe(cafeId);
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

  void addReview(CafeReview newReview) {
    _reviews.insert(0, newReview);

    // Recalculate and sync the cafe's main rating in MockCoffeeData
    final summary = getCafeRatingSummary(newReview.cafeId);
    final cafeIndex = MockCoffeeData.mockCafes.indexWhere((c) => c.id == newReview.cafeId);
    if (cafeIndex != -1) {
      final existingCafe = MockCoffeeData.mockCafes[cafeIndex];
      MockCoffeeData.mockCafes[cafeIndex] = existingCafe.copyWith(
        rating: double.parse(summary.overall.toStringAsFixed(1)),
      );
    }

    notifyListeners();
  }
}
