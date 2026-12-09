import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../data/mock_coffee_data.dart';
import '../models/cafe_branch.dart';
import '../models/cafe_menu_item.dart';

/// Real-time Cloud Firestore repository for Bahrain specialty cafes
/// and first-launch database seeder.
class CafeRepository {
  static final CafeRepository _instance = CafeRepository._internal();
  factory CafeRepository() => _instance;

  CafeRepository._internal();

  bool get _useFirebase => Firebase.apps.isNotEmpty;

  final StreamController<String> _localCafeUpdates =
      StreamController<String>.broadcast();

  CollectionReference<Map<String, dynamic>> get _cafesCollection =>
      FirebaseFirestore.instance.collection('cafes');

  /// Streams all Bahrain cafes in real time from Firestore (with test fallback).
  Stream<List<CafeBranch>> getCafesStream() {
    if (!_useFirebase) {
      return Stream<List<CafeBranch>>.value(List<CafeBranch>.from(MockCoffeeData.mockCafes));
    }

    return _cafesCollection.snapshots().map((snapshot) {
      if (snapshot.docs.isEmpty) {
        return List<CafeBranch>.from(MockCoffeeData.mockCafes);
      }
      return snapshot.docs
          .map((doc) => CafeBranch.fromMap(doc.data(), docId: doc.id))
          .toList();
    });
  }

  /// Streams a single cafe branch by [cafeId] in real time from Firestore.
  Stream<CafeBranch?> getCafeStream(String cafeId) async* {
    if (!_useFirebase) {
      yield MockCoffeeData.getCafeById(cafeId);
      await for (final updatedId in _localCafeUpdates.stream) {
        if (updatedId == cafeId) {
          yield MockCoffeeData.getCafeById(cafeId);
        }
      }
      return;
    }

    yield* _cafesCollection.doc(cafeId).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) {
        return MockCoffeeData.getCafeById(cafeId);
      }
      return CafeBranch.fromMap(doc.data()!, docId: doc.id);
    });
  }

  /// Creates a new cafe branch in Firestore (e.g. when a Cafe Owner registers).
  Future<void> createCafe(CafeBranch cafe) async {
    MockCoffeeData.updateCafe(cafe);
    _localCafeUpdates.add(cafe.id);
    if (!_useFirebase) return;
    try {
      await _cafesCollection.doc(cafe.id).set(cafe.toMap());
      debugPrint('Successfully created cafe branch: ${cafe.name} with ID: ${cafe.id}');
    } catch (e) {
      debugPrint('Error creating cafe in Firestore: $e');
      rethrow;
    }
  }

  /// Updates a cafe branch's specifications, prices, or photos in Firestore.
  Future<void> updateCafe(CafeBranch updated) async {
    MockCoffeeData.updateCafe(updated);
    _localCafeUpdates.add(updated.id);
    if (!_useFirebase) return;
    await _cafesCollection.doc(updated.id).set(updated.toMap(), SetOptions(merge: true));
  }

  /// Removes a cafe branch document (used to roll back an owner registration
  /// whose account creation failed).
  Future<void> deleteCafe(String cafeId) async {
    MockCoffeeData.mockCafes.removeWhere((c) => c.id == cafeId);
    _localCafeUpdates.add(cafeId);
    if (!_useFirebase) return;
    await _cafesCollection.doc(cafeId).delete();
  }

  /// Adds a new [CafeMenuItem] to the `menu` array in `cafes/{cafeId}`.
  Future<void> addMenuItem(String cafeId, CafeMenuItem item) async {
    await _mutateMenu(cafeId, (menu) => [...menu, item]);
  }

  /// Updates an existing [CafeMenuItem] in `cafes/{cafeId}` matched by `id`.
  Future<void> updateMenuItem(String cafeId, CafeMenuItem updatedItem) async {
    await _mutateMenu(
      cafeId,
      (menu) => menu
          .map((item) => item.id == updatedItem.id ? updatedItem : item)
          .toList(),
    );
  }

  /// Removes a [CafeMenuItem] by [itemId] from `cafes/{cafeId}`.
  Future<void> deleteMenuItem(String cafeId, String itemId) async {
    await _mutateMenu(
      cafeId,
      (menu) => menu.where((item) => item.id != itemId).toList(),
    );
  }

  Future<void> _mutateMenu(
    String cafeId,
    List<CafeMenuItem> Function(List<CafeMenuItem> current) transform,
  ) async {
    CafeBranch? cafe = MockCoffeeData.getCafeById(cafeId);
    List<CafeMenuItem> currentMenu = List<CafeMenuItem>.from(cafe?.menu ?? const []);
    bool docExists = false;

    if (_useFirebase) {
      final doc = await _cafesCollection.doc(cafeId).get();
      docExists = doc.exists && doc.data() != null;
      if (docExists) {
        final data = doc.data()!;
        cafe = CafeBranch.fromMap(data, docId: doc.id);
        final rawMenu = data['menu'] as List<dynamic>?;
        currentMenu = rawMenu != null
            ? rawMenu
                .whereType<Map<dynamic, dynamic>>()
                .map((m) => CafeMenuItem.fromMap(Map<String, dynamic>.from(m)))
                .toList()
            : List<CafeMenuItem>.from(cafe.menu);
      }
    }

    final updatedMenu = transform(currentMenu);
    final List<Map<String, dynamic>> menuMaps =
        updatedMenu.map((m) => m.toMap()).toList();

    if (cafe != null) {
      MockCoffeeData.updateCafe(cafe.copyWith(menu: updatedMenu));
    }
    _localCafeUpdates.add(cafeId);

    if (_useFirebase) {
      if (docExists) {
        await _cafesCollection.doc(cafeId).update({'menu': menuMaps});
      } else if (cafe != null) {
        await _cafesCollection
            .doc(cafeId)
            .set(cafe.copyWith(menu: updatedMenu).toMap());
      } else {
        await _cafesCollection
            .doc(cafeId)
            .set({'menu': menuMaps}, SetOptions(merge: true));
      }
    }
  }
}
