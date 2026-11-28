import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

DateTime _parseBookingDate(dynamic raw) {
  if (raw is Timestamp) return raw.toDate();
  if (raw is DateTime) return raw;
  if (raw is String) return DateTime.tryParse(raw) ?? DateTime.now();
  return DateTime.now();
}

/// Status of a table reservation at a specialty cafe.
enum BookingStatus {
  confirmed,
  seated,
  completed,
  cancelled,
}

extension BookingStatusExtension on BookingStatus {
  String get displayName {
    switch (this) {
      case BookingStatus.confirmed:
        return 'Confirmed';
      case BookingStatus.seated:
        return 'Seated';
      case BookingStatus.completed:
        return 'Completed';
      case BookingStatus.cancelled:
        return 'Cancelled';
    }
  }

  Color get badgeColor {
    switch (this) {
      case BookingStatus.confirmed:
        return const Color(0xFF2E7D32); // Soft green
      case BookingStatus.seated:
        return const Color(0xFFC67C4E); // Warm caramel
      case BookingStatus.completed:
        return const Color(0xFF756F6B); // Grey
      case BookingStatus.cancelled:
        return const Color(0xFFD9534F); // Soft red
    }
  }
}

/// Represents a customer's table reservation at a cafe branch.
class TableBooking {
  final String id;
  final String cafeId;
  final String cafeName;
  final String customerName;
  final String customerPhone;
  final DateTime bookingDate;
  final String timeSlot; // e.g., '10:00 AM', '02:00 PM', '07:00 PM'
  final int guestCount;
  final String seatingZone; // e.g., 'Quiet Study Booth (Outlets)', 'Outdoor Patio', 'Main Lounge'
  final BookingStatus status;

  const TableBooking({
    required this.id,
    required this.cafeId,
    required this.cafeName,
    required this.customerName,
    required this.customerPhone,
    required this.bookingDate,
    required this.timeSlot,
    required this.guestCount,
    required this.seatingZone,
    this.status = BookingStatus.confirmed,
  });

  String get formattedDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(bookingDate.year, bookingDate.month, bookingDate.day);
    final diff = target.difference(today).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    return '${bookingDate.day}/${bookingDate.month}/${bookingDate.year}';
  }

  bool get isActive => status == BookingStatus.confirmed || status == BookingStatus.seated;

  TableBooking copyWith({
    String? id,
    String? cafeId,
    String? cafeName,
    String? customerName,
    String? customerPhone,
    DateTime? bookingDate,
    String? timeSlot,
    int? guestCount,
    String? seatingZone,
    BookingStatus? status,
  }) {
    return TableBooking(
      id: id ?? this.id,
      cafeId: cafeId ?? this.cafeId,
      cafeName: cafeName ?? this.cafeName,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      bookingDate: bookingDate ?? this.bookingDate,
      timeSlot: timeSlot ?? this.timeSlot,
      guestCount: guestCount ?? this.guestCount,
      seatingZone: seatingZone ?? this.seatingZone,
      status: status ?? this.status,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'cafeId': cafeId,
      'cafeName': cafeName,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'bookingDate': Timestamp.fromDate(bookingDate),
      'timeSlot': timeSlot,
      'guestCount': guestCount,
      'seatingZone': seatingZone,
      'status': status.name,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory TableBooking.fromMap(Map<String, dynamic> map, {String? docId}) {
    final statusName = map['status'] as String? ?? 'confirmed';
    final parsedStatus = BookingStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => BookingStatus.confirmed,
    );

    return TableBooking(
      id: docId ?? (map['id'] as String? ?? ''),
      cafeId: map['cafeId'] as String? ?? '',
      cafeName: map['cafeName'] as String? ?? '',
      customerName: map['customerName'] as String? ?? '',
      customerPhone: map['customerPhone'] as String? ?? '',
      bookingDate: _parseBookingDate(map['bookingDate']),
      timeSlot: map['timeSlot'] as String? ?? '',
      guestCount: (map['guestCount'] as num?)?.toInt() ?? 1,
      seatingZone: map['seatingZone'] as String? ?? '',
      status: parsedStatus,
    );
  }
}

/// Represents a subscription coffee pass offering configured by a cafe owner.
class CoffeePassOffering {
  final String id;
  final String cafeId;
  final String passTitle;
  final int totalCups;
  final double priceBHD;
  final int validityDays;
  final String description;

  const CoffeePassOffering({
    required this.id,
    required this.cafeId,
    required this.passTitle,
    required this.totalCups,
    required this.priceBHD,
    required this.validityDays,
    required this.description,
  });

  String get formattedPrice => '${priceBHD.toStringAsFixed(3)} BHD';

  CoffeePassOffering copyWith({
    String? id,
    String? cafeId,
    String? passTitle,
    int? totalCups,
    double? priceBHD,
    int? validityDays,
    String? description,
  }) {
    return CoffeePassOffering(
      id: id ?? this.id,
      cafeId: cafeId ?? this.cafeId,
      passTitle: passTitle ?? this.passTitle,
      totalCups: totalCups ?? this.totalCups,
      priceBHD: priceBHD ?? this.priceBHD,
      validityDays: validityDays ?? this.validityDays,
      description: description ?? this.description,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'cafeId': cafeId,
      'passTitle': passTitle,
      'totalCups': totalCups,
      'priceBHD': priceBHD,
      'validityDays': validityDays,
      'description': description,
    };
  }

  factory CoffeePassOffering.fromMap(Map<String, dynamic> map, {String? docId}) {
    return CoffeePassOffering(
      id: docId ?? (map['id'] as String? ?? ''),
      cafeId: map['cafeId'] as String? ?? '',
      passTitle: map['passTitle'] as String? ?? '',
      totalCups: (map['totalCups'] as num?)?.toInt() ?? 10,
      priceBHD: (map['priceBHD'] as num?)?.toDouble() ?? 0.0,
      validityDays: (map['validityDays'] as num?)?.toInt() ?? 30,
      description: map['description'] as String? ?? '',
    );
  }
}

/// Represents a time slot intentionally blocked by cafe baristas.
class BlockedSlot {
  final String id;
  final String cafeId;
  final DateTime date;
  final String timeSlot;
  final String reason;

  const BlockedSlot({
    required this.id,
    required this.cafeId,
    required this.date,
    required this.timeSlot,
    required this.reason,
  });

  String get formattedDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = target.difference(today).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    return '${date.day}/${date.month}/${date.year}';
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'cafeId': cafeId,
      'date': Timestamp.fromDate(date),
      'timeSlot': timeSlot,
      'reason': reason,
    };
  }

  factory BlockedSlot.fromMap(Map<String, dynamic> map, {String? docId}) {
    return BlockedSlot(
      id: docId ?? (map['id'] as String? ?? ''),
      cafeId: map['cafeId'] as String? ?? '',
      date: _parseBookingDate(map['date']),
      timeSlot: map['timeSlot'] as String? ?? '',
      reason: map['reason'] as String? ?? '',
    );
  }
}
