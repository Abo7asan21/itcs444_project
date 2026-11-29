import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../data/mock_coffee_data.dart';
import '../models/cafe_branch.dart';
import 'booking_service.dart';
import 'financial_and_review_service.dart';
import 'pass_lifecycle_service.dart';

/// Real-time Cloud Firestore repository for Bahrain specialty cafes
/// and first-launch database seeder.
class CafeRepository {
  static final CafeRepository _instance = CafeRepository._internal();
  factory CafeRepository() => _instance;

  CafeRepository._internal();

  bool get _useFirebase => Firebase.apps.isNotEmpty;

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
  Stream<CafeBranch?> getCafeStream(String cafeId) {
    if (!_useFirebase) {
      return Stream<CafeBranch?>.value(MockCoffeeData.getCafeById(cafeId));
    }

    return _cafesCollection.doc(cafeId).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) {
        return MockCoffeeData.getCafeById(cafeId);
      }
      return CafeBranch.fromMap(doc.data()!, docId: doc.id);
    });
  }

  /// Creates a new cafe branch in Firestore (e.g. when a Cafe Owner registers).
  Future<void> createCafe(CafeBranch cafe) async {
    MockCoffeeData.updateCafe(cafe);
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
    if (!_useFirebase) return;
    await _cafesCollection.doc(updated.id).set(updated.toMap(), SetOptions(merge: true));
  }

  /// Seeds initial Bahrain roasteries and sample operational data into Firestore
  /// if the `cafes` collection is empty on first launch.
  Future<void> seedIfEmpty() async {
    if (!_useFirebase) return;

    try {
      final db = FirebaseFirestore.instance;
      final cafesSnapshot = await _cafesCollection.limit(1).get();
      if (cafesSnapshot.docs.isEmpty) {
        final batch = db.batch();
        for (final cafe in MockCoffeeData.mockCafes) {
          batch.set(_cafesCollection.doc(cafe.id), cafe.toMap());
        }
        await batch.commit();
      }

      // Seed bookings, pass offerings, and blocked slots if empty
      final bookingsSnap = await db.collection('bookings').limit(1).get();
      if (bookingsSnap.docs.isEmpty) {
        final batch = db.batch();
        for (final b in BookingService().allBookings) {
          batch.set(db.collection('bookings').doc(b.id), b.toMap());
        }
        for (final o in BookingService().allPassOfferings) {
          batch.set(db.collection('pass_offerings').doc(o.id), o.toMap());
        }
        for (final s in BookingService().allBlockedSlots) {
          batch.set(db.collection('blocked_slots').doc(s.id), s.toMap());
        }
        await batch.commit();
      }

      // Seed passes & barista sessions if empty
      final passesSnap = await db.collection('passes').limit(1).get();
      if (passesSnap.docs.isEmpty) {
        final batch = db.batch();
        for (final p in PassLifecycleService().allSubscriptions) {
          batch.set(db.collection('passes').doc(p.id), p.toMap());
        }
        for (final sess in PassLifecycleService().allSessions) {
          batch.set(db.collection('barista_sessions').doc(sess.id), sess.toMap());
        }
        await batch.commit();
      }

      // Seed expenses & reviews if empty
      final expensesSnap = await db.collection('expenses').limit(1).get();
      if (expensesSnap.docs.isEmpty) {
        final batch = db.batch();
        for (final e in FinancialAndReviewService().allExpenses) {
          batch.set(db.collection('expenses').doc(e.id), e.toMap());
        }
        for (final r in FinancialAndReviewService().allReviews) {
          batch.set(db.collection('reviews').doc(r.id), r.toMap());
        }
        await batch.commit();
      }
    } catch (_) {
      // Allow offline or restricted startup without crashing
    }
  }
}
