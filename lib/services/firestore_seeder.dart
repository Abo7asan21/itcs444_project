import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../data/mock_coffee_data.dart';
import 'booking_service.dart';
import 'financial_and_review_service.dart';
import 'pass_lifecycle_service.dart';

/// Seeds initial Bahrain specialty coffee roasteries and operational records
/// into Cloud Firestore on first launch if collections are empty.
class FirestoreSeeder {
  static final FirestoreSeeder _instance = FirestoreSeeder._internal();
  factory FirestoreSeeder() => _instance;

  FirestoreSeeder._internal();

  bool get _useFirebase => Firebase.apps.isNotEmpty;

  Future<void> seedIfEmpty() async {
    if (!_useFirebase) return;

    try {
      final db = FirebaseFirestore.instance;

      // 1. Seed 4 Bahrain roasteries if `cafes` is empty
      final cafesSnap = await db.collection('cafes').limit(1).get();
      if (cafesSnap.docs.isEmpty) {
        final batch = db.batch();
        for (final cafe in MockCoffeeData.mockCafes) {
          batch.set(db.collection('cafes').doc(cafe.id), cafe.toMap());
        }
        await batch.commit();
      }

      // 2. Seed bookings, pass offerings, and blocked slots if empty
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

      // 3. Seed customer coffee passes & barista sessions if empty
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

      // 4. Seed operational expenses & attribute reviews if empty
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
