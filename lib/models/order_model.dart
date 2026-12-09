import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

double _roundBHD(double val) => double.parse(val.toStringAsFixed(3));

DateTime _parseOrderDate(dynamic raw) {
  if (raw is Timestamp) return raw.toDate();
  if (raw is DateTime) return raw;
  if (raw is String) return DateTime.tryParse(raw) ?? DateTime.now();
  return DateTime.now();
}

/// Represents a customized menu item inside a customer's cart or placed order.
class OrderItem {
  final String itemId;
  final String itemName;
  final String size; // 'Small', 'Medium', 'Large'
  final double priceBHD; // Unit price including size upcharge
  final int quantity;
  final String imageUrl;

  const OrderItem({
    required this.itemId,
    required this.itemName,
    required this.size,
    required this.priceBHD,
    required this.quantity,
    this.imageUrl = '',
  });

  double get lineTotalBHD => _roundBHD(priceBHD * quantity);
  String get formattedLineTotal => '${lineTotalBHD.toStringAsFixed(3)} BHD';
  String get formattedUnitPrice => '${priceBHD.toStringAsFixed(3)} BHD';

  OrderItem copyWith({
    String? itemId,
    String? itemName,
    String? size,
    double? priceBHD,
    int? quantity,
    String? imageUrl,
  }) {
    return OrderItem(
      itemId: itemId ?? this.itemId,
      itemName: itemName ?? this.itemName,
      size: size ?? this.size,
      priceBHD: priceBHD ?? this.priceBHD,
      quantity: quantity ?? this.quantity,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'itemId': itemId,
      'itemName': itemName,
      'size': size,
      'priceBHD': _roundBHD(priceBHD),
      'quantity': quantity,
      'imageUrl': imageUrl,
    };
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      itemId: map['itemId'] as String? ?? '',
      itemName: map['itemName'] as String? ?? '',
      size: map['size'] as String? ?? 'Small',
      priceBHD: _roundBHD((map['priceBHD'] as num?)?.toDouble() ?? 0.0),
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      imageUrl: map['imageUrl'] as String? ?? '',
    );
  }
}

/// Represents a customer's cafe order synced in real time via Firestore.
class CafeOrder {
  final String id;
  final String cafeId;
  final String cafeName;
  final String customerName;
  final String customerPhone;
  final List<OrderItem> items;
  final double totalAmountBHD;
  final String paymentMethod; // 'Online Payment' vs. 'Pay in Branch upon Receipt'
  final String status; // 'Received' -> 'Preparing' -> 'Ready' -> 'Completed'
  final DateTime createdAt;

  const CafeOrder({
    required this.id,
    required this.cafeId,
    required this.cafeName,
    required this.customerName,
    required this.customerPhone,
    required this.items,
    required this.totalAmountBHD,
    required this.paymentMethod,
    this.status = 'Received',
    required this.createdAt,
  });

  String get formattedTotal => '${totalAmountBHD.toStringAsFixed(3)} BHD';

  String get formattedTime {
    final hour = createdAt.hour > 12
        ? createdAt.hour - 12
        : (createdAt.hour == 0 ? 12 : createdAt.hour);
    final period = createdAt.hour >= 12 ? 'PM' : 'AM';
    final minute = createdAt.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }

  static Color statusBadgeColor(String status) {
    switch (status) {
      case 'Received':
        return const Color(0xFF1976D2); // Blue
      case 'Preparing':
        return const Color(0xFFF57C00); // Amber
      case 'Ready':
        return const Color(0xFF7B1FA2); // Purple
      case 'Completed':
        return const Color(0xFF2E7D32); // Green
      default:
        return const Color(0xFF756F6B);
    }
  }

  CafeOrder copyWith({
    String? id,
    String? cafeId,
    String? cafeName,
    String? customerName,
    String? customerPhone,
    List<OrderItem>? items,
    double? totalAmountBHD,
    String? paymentMethod,
    String? status,
    DateTime? createdAt,
  }) {
    return CafeOrder(
      id: id ?? this.id,
      cafeId: cafeId ?? this.cafeId,
      cafeName: cafeName ?? this.cafeName,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      items: items ?? this.items,
      totalAmountBHD: totalAmountBHD ?? this.totalAmountBHD,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'cafeId': cafeId,
      'cafeName': cafeName,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'items': items.map((e) => e.toMap()).toList(),
      'totalAmountBHD': _roundBHD(totalAmountBHD),
      'paymentMethod': paymentMethod,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory CafeOrder.fromMap(Map<String, dynamic> map, {String? docId}) {
    return CafeOrder(
      id: (docId != null && docId.isNotEmpty) ? docId : (map['id'] as String? ?? ''),
      cafeId: map['cafeId'] as String? ?? '',
      cafeName: map['cafeName'] as String? ?? '',
      customerName: map['customerName'] as String? ?? '',
      customerPhone: map['customerPhone'] as String? ?? '',
      items: (map['items'] as List<dynamic>?)
              ?.whereType<Map<dynamic, dynamic>>()
              .map((e) => OrderItem.fromMap(Map<String, dynamic>.from(e)))
              .toList() ??
          const <OrderItem>[],
      totalAmountBHD: _roundBHD((map['totalAmountBHD'] as num?)?.toDouble() ?? 0.0),
      paymentMethod: map['paymentMethod'] as String? ?? 'Pay in Branch upon Receipt',
      status: map['status'] as String? ?? 'Received',
      createdAt: _parseOrderDate(map['createdAt']),
    );
  }
}
