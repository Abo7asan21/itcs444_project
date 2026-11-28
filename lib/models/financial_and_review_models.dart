import 'package:flutter/material.dart';

/// Payment status for cafe operational expenses and supplier invoices.
enum ExpenseStatus {
  paid,
  pending,
  overdue,
}

extension ExpenseStatusExtension on ExpenseStatus {
  String get displayName {
    switch (this) {
      case ExpenseStatus.paid:
        return 'Paid';
      case ExpenseStatus.pending:
        return 'Pending';
      case ExpenseStatus.overdue:
        return 'Overdue';
    }
  }

  Color get badgeColor {
    switch (this) {
      case ExpenseStatus.paid:
        return const Color(0xFF2E7D32); // Soft green
      case ExpenseStatus.pending:
        return const Color(0xFFF57C00); // Soft amber
      case ExpenseStatus.overdue:
        return const Color(0xFFD9534F); // Soft red
    }
  }
}

/// Represents an operational expense or supplier invoice for a cafe branch.
class ExpenseTransaction {
  final String id;
  final String title;
  final double amountBHD;
  final String category;
  final ExpenseStatus status;
  final DateTime date;
  final String invoiceNumber;

  const ExpenseTransaction({
    required this.id,
    required this.title,
    required this.amountBHD,
    required this.category,
    required this.status,
    required this.date,
    required this.invoiceNumber,
  });

  String get formattedAmount => '${amountBHD.toStringAsFixed(3)} BHD';

  String get formattedDate {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  ExpenseTransaction copyWith({
    String? id,
    String? title,
    double? amountBHD,
    String? category,
    ExpenseStatus? status,
    DateTime? date,
    String? invoiceNumber,
  }) {
    return ExpenseTransaction(
      id: id ?? this.id,
      title: title ?? this.title,
      amountBHD: amountBHD ?? this.amountBHD,
      category: category ?? this.category,
      status: status ?? this.status,
      date: date ?? this.date,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
    );
  }
}

/// Represents one month of revenue for the 6-month analytics bar chart.
class MonthlyRevenuePoint {
  final String month;
  final double revenueBHD;

  const MonthlyRevenuePoint({
    required this.month,
    required this.revenueBHD,
  });
}

/// Represents a multi-attribute cafe review with drink/workspace photos.
class CafeReview {
  final String id;
  final String cafeId;
  final String customerName;
  final String customerAvatar;
  final DateTime date;
  final double overallRating;
  final double coffeeQualityRating;
  final double wifiRating;
  final double studyVibeRating;
  final double valueForMoneyRating;
  final String comment;
  final List<String> photoUrls;

  const CafeReview({
    required this.id,
    required this.cafeId,
    required this.customerName,
    required this.customerAvatar,
    required this.date,
    required this.overallRating,
    required this.coffeeQualityRating,
    required this.wifiRating,
    required this.studyVibeRating,
    required this.valueForMoneyRating,
    required this.comment,
    this.photoUrls = const [],
  });

  String get formattedDate {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}

/// Aggregated rating breakdown across all 4 core attributes for a cafe.
class CafeRatingSummary {
  final double overall;
  final double coffeeQuality;
  final double wifiReliability;
  final double studyVibe;
  final double valueForMoney;
  final int reviewCount;

  const CafeRatingSummary({
    required this.overall,
    required this.coffeeQuality,
    required this.wifiReliability,
    required this.studyVibe,
    required this.valueForMoney,
    required this.reviewCount,
  });
}
