import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../models/cafe_branch.dart';
import '../models/cafe_menu_item.dart';
import '../models/order_model.dart';

/// Reactive singleton service managing the customer's shopping cart
/// and real-time Cloud Firestore cafe orders (`orders` collection).
class OrderService extends ChangeNotifier {
  static final OrderService _instance = OrderService._internal();
  factory OrderService() => _instance;

  OrderService._internal();

  bool get _useFirebase => Firebase.apps.isNotEmpty;

  CollectionReference<Map<String, dynamic>> get _ordersCol =>
      FirebaseFirestore.instance.collection('orders');

  // Shared Cart State
  String? _cartCafeId;
  String? _cartCafeName;
  final List<OrderItem> _cartItems = [];

  // In-memory orders mirror (used in tests and offline fallback)
  final List<CafeOrder> _localOrders = [];

  String? get cartCafeId => _cartCafeId;
  String? get cartCafeName => _cartCafeName;
  List<OrderItem> get cartItems => List.unmodifiable(_cartItems);
  int get cartCount => _cartItems.fold<int>(0, (total, item) => total + item.quantity);

  double _roundBHD(double val) => double.parse(val.toStringAsFixed(3));

  double get cartSubtotalBHD => _roundBHD(
        _cartItems.fold<double>(0.0, (total, item) => total + item.lineTotalBHD),
      );

  /// Bahrain 10% VAT
  double get cartVatBHD => _roundBHD(cartSubtotalBHD * 0.10);
  double get cartTotalBHD => _roundBHD(cartSubtotalBHD + cartVatBHD);

  static double sizeUpcharge(String size) {
    switch (size) {
      case 'Medium':
        return 0.400;
      case 'Large':
        return 0.800;
      default:
        return 0.0;
    }
  }

  /// Adds a customized menu item to the cart.
  /// If the user switches to a different cafe, resets the previous cart items.
  void addToCart({
    required CafeBranch cafe,
    required CafeMenuItem item,
    required String size,
    required int quantity,
  }) {
    if (_cartCafeId != null && _cartCafeId != cafe.id) {
      _cartItems.clear();
    }
    _cartCafeId = cafe.id;
    _cartCafeName = cafe.name;

    final unitPrice = _roundBHD(item.priceBHD + sizeUpcharge(size));
    final existingIndex = _cartItems.indexWhere(
      (i) => i.itemId == item.id && i.size == size,
    );

    if (existingIndex != -1) {
      final existing = _cartItems[existingIndex];
      _cartItems[existingIndex] = existing.copyWith(
        quantity: existing.quantity + quantity,
      );
    } else {
      _cartItems.add(
        OrderItem(
          itemId: item.id,
          itemName: item.name,
          size: size,
          priceBHD: unitPrice,
          quantity: quantity,
          imageUrl: item.imageUrl,
        ),
      );
    }

    notifyListeners();
  }

  void updateCartItemQuantity(int index, int delta) {
    if (index < 0 || index >= _cartItems.length) return;
    final current = _cartItems[index];
    final nextQty = current.quantity + delta;
    if (nextQty <= 0) {
      _cartItems.removeAt(index);
      if (_cartItems.isEmpty) {
        _cartCafeId = null;
        _cartCafeName = null;
      }
    } else {
      _cartItems[index] = current.copyWith(quantity: nextQty);
    }
    notifyListeners();
  }

  void clearCart() {
    _cartItems.clear();
    _cartCafeId = null;
    _cartCafeName = null;
    notifyListeners();
  }

  /// Places an order to Cloud Firestore (`orders/{order.id}`) and clears the cart.
  Future<void> placeOrder(CafeOrder order) async {
    final roundedOrder = order.copyWith(
      totalAmountBHD: _roundBHD(order.totalAmountBHD),
    );
    _localOrders.insert(0, roundedOrder);
    clearCart();

    if (_useFirebase) {
      await _ordersCol.doc(roundedOrder.id).set(roundedOrder.toMap());
    }
  }

  /// Live stream of incoming orders for a specific cafe branch (`cafeId`).
  Stream<List<CafeOrder>> getOrdersForCafe(String cafeId) {
    if (!_useFirebase) {
      return Stream<List<CafeOrder>>.value(
        _localOrders.where((o) => o.cafeId == cafeId).toList(),
      );
    }

    return _ordersCol.where('cafeId', isEqualTo: cafeId).snapshots().map((snap) {
      final list = snap.docs
          .map((d) => CafeOrder.fromMap(d.data(), docId: d.id))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  List<CafeOrder> getLocalOrdersForCafe(String cafeId) {
    return _localOrders.where((o) => o.cafeId == cafeId).toList();
  }

  /// Live stream of orders placed by a specific customer (`customerName`).
  Stream<List<CafeOrder>> getOrdersForCustomer(String customerName) {
    if (!_useFirebase) {
      return Stream<List<CafeOrder>>.value(
        getLocalOrdersForCustomer(customerName),
      );
    }

    return _ordersCol
        .where('customerName', isEqualTo: customerName)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => CafeOrder.fromMap(d.data(), docId: d.id))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  List<CafeOrder> getLocalOrdersForCustomer(String customerName) {
    return _localOrders.where((o) => o.customerName == customerName).toList();
  }

  /// Updates the barista preparation status ('Received' -> 'Preparing' -> 'Ready' -> 'Completed').
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    final index = _localOrders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      _localOrders[index] = _localOrders[index].copyWith(status: newStatus);
    }
    notifyListeners();

    if (_useFirebase) {
      await _ordersCol.doc(orderId).update({'status': newStatus});
    }
  }
}
