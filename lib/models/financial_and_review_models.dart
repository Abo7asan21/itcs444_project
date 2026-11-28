import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

DateTime _parseFirestoreDate(dynamic raw) {
  if (raw is Timestamp) return raw.toDate();
  if (raw is DateTime) return raw;
  if (raw is String) return DateTime.tryParse(raw) ?? DateTime.now();
  return DateTime.now();
}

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
  final String cafeId;
  final String title;
  final double amountBHD;
  final String category;
  final ExpenseStatus status;
  final DateTime date;
  final String invoiceNumber;

  const ExpenseTransaction({
    required this.id,
    this.cafeId = 'cafe_seef_01',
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
    String? cafeId,
    String? title,
    double? amountBHD,
    String? category,
    ExpenseStatus? status,
    DateTime? date,
    String? invoiceNumber,
  }) {
    return ExpenseTransaction(
      id: id ?? this.id,
      cafeId: cafeId ?? this.cafeId,
      title: title ?? this.title,
      amountBHD: amountBHD ?? this.amountBHD,
      category: category ?? this.category,
      status: status ?? this.status,
      date: date ?? this.date,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'cafeId': cafeId,
      'title': title,
      'amountBHD': amountBHD,
      'category': category,
      'status': status.name,
      'date': Timestamp.fromDate(date),
      'invoiceNumber': invoiceNumber,
    };
  }

  factory ExpenseTransaction.fromMap(Map<String, dynamic> map, {String? docId}) {
    final statusName = map['status'] as String? ?? 'pending';
    final parsedStatus = ExpenseStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => ExpenseStatus.pending,
    );

    return ExpenseTransaction(
      id: docId ?? (map['id'] as String? ?? ''),
      cafeId: map['cafeId'] as String? ?? 'cafe_seef_01',
      title: map['title'] as String? ?? '',
      amountBHD: (map['amountBHD'] as num?)?.toDouble() ?? 0.0,
      category: map['category'] as String? ?? 'Coffee Beans',
      status: parsedStatus,
      date: _parseFirestoreDate(map['date']),
      invoiceNumber: map['invoiceNumber'] as String? ?? '',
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

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'cafeId': cafeId,
      'customerName': customerName,
      'customerAvatar': customerAvatar,
      'date': Timestamp.fromDate(date),
      'overallRating': overallRating,
      'coffeeQualityRating': coffeeQualityRating,
      'wifiRating': wifiRating,
      'studyVibeRating': studyVibeRating,
      'valueForMoneyRating': valueForMoneyRating,
      'comment': comment,
      'photoUrls': photoUrls,
    };
  }

  factory CafeReview.fromMap(Map<String, dynamic> map, {String? docId}) {
    return CafeReview(
      id: docId ?? (map['id'] as String? ?? ''),
      cafeId: map['cafeId'] as String? ?? '',
      customerName: map['customerName'] as String? ?? '',
      customerAvatar: map['customerAvatar'] as String? ?? '',
      date: _parseFirestoreDate(map['date']),
      overallRating: (map['overallRating'] as num?)?.toDouble() ?? 5.0,
      coffeeQualityRating: (map['coffeeQualityRating'] as num?)?.toDouble() ?? 5.0,
      wifiRating: (map['wifiRating'] as num?)?.toDouble() ?? 5.0,
      studyVibeRating: (map['studyVibeRating'] as num?)?.toDouble() ?? 5.0,
      valueForMoneyRating: (map['valueForMoneyRating'] as num?)?.toDouble() ?? 5.0,
      comment: map['comment'] as String? ?? '',
      photoUrls: (map['photoUrls'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const <String>[],
    );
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
