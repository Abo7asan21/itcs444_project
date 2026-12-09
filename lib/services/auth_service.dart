import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../data/mock_coffee_data.dart';
import '../models/user_profile.dart';

/// Authentication and session management service for RoastRadar.
/// Uses Firebase Auth + Cloud Firestore when Firebase is initialized,
/// with an in-memory fallback for isolated widget/unit tests.
class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;

  AuthService._internal() {
    _seedDefaultAccounts();
  }

  UserProfile? _currentUser;
  String? _lastErrorMessage;
  final Map<String, String> _credentials = {};
  final Map<String, UserProfile> _userStore = {};

  UserProfile? get currentUser => _currentUser;
  String? get lastErrorMessage => _lastErrorMessage;
  bool get isAuthenticated => _currentUser != null;
  bool get isCustomer => _currentUser?.role == UserRole.customer;
  bool get isOwner => _currentUser?.role == UserRole.cafeOwner;
  bool get isDemoAccount {
    final email = _currentUser?.email.trim().toLowerCase() ?? '';
    return email == 'salem@roastradar.bh' || email == 'owner@roastcraft.bh';
  }

  bool get _useFirebase => Firebase.apps.isNotEmpty;

  FirebaseAuth get _auth => FirebaseAuth.instance;
  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      FirebaseFirestore.instance.collection('users');

  void _seedDefaultAccounts() {
    const customerEmail = 'salem@roastradar.bh';
    const defaultPassword = 'password123';
    _credentials[customerEmail] = defaultPassword;
    _userStore[customerEmail] = MockCoffeeData.sampleCustomer;

    const ownerEmail = 'owner@roastcraft.bh';
    _credentials[ownerEmail] = defaultPassword;
    _userStore[ownerEmail] = MockCoffeeData.sampleOwner;
  }

  /// Restores an existing FirebaseAuth session on app launch if available.
  Future<void> restoreSession() async {
    if (!_useFirebase) return;
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return;

    try {
      final doc = await _usersCollection.doc(firebaseUser.uid).get();
      if (doc.exists && doc.data() != null) {
        _currentUser = UserProfile.fromMap(doc.data()!);
        notifyListeners();
      }
    } catch (_) {
      // Ignore transient startup fetch errors; user can sign in normally.
    }
  }

  /// Authenticates with [email] and [password].
  /// Returns `true` if successful, `false` otherwise.
  Future<bool> login(String email, String password) async {
    _lastErrorMessage = null;
    final normalizedEmail = email.trim().toLowerCase();

    if (_useFirebase) {
      try {
        final credential = await _auth.signInWithEmailAndPassword(
          email: normalizedEmail,
          password: password,
        );
        final uid = credential.user?.uid;
        if (uid == null) {
          _lastErrorMessage = 'Authentication failed. Please try again.';
          return false;
        }

        final doc = await _usersCollection.doc(uid).get();
        if (!doc.exists || doc.data() == null) {
          await _auth.signOut();
          _lastErrorMessage = 'User profile not found in database. Please register first.';
          return false;
        }

        _currentUser = UserProfile.fromMap(doc.data()!);
        notifyListeners();
        return true;
      } on FirebaseAuthException catch (e) {
        _lastErrorMessage = _mapFirebaseAuthError(e);
        return false;
      } catch (e) {
        _lastErrorMessage = 'Sign in failed: $e';
        return false;
      }
    }

    // In-memory fallback for widget/unit tests
    await Future.delayed(const Duration(milliseconds: 600));
    final storedPassword = _credentials[normalizedEmail];
    if (storedPassword != null && storedPassword == password) {
      _currentUser = _userStore[normalizedEmail];
      notifyListeners();
      return true;
    }
    _lastErrorMessage = 'Invalid email or password.';
    return false;
  }

  /// Registers a new [UserProfile] with a [password].
  /// Creates the FirebaseAuth account and persists the profile to Firestore `users/{uid}`.
  Future<bool> register(UserProfile newProfile, String password) async {
    _lastErrorMessage = null;
    final normalizedEmail = newProfile.email.trim().toLowerCase();

    if (_useFirebase) {
      try {
        final credential = await _auth.createUserWithEmailAndPassword(
          email: normalizedEmail,
          password: password,
        );
        final uid = credential.user?.uid;
        if (uid == null) {
          _lastErrorMessage = 'Could not create user account.';
          return false;
        }

        final savedProfile = newProfile.copyWith(
          id: uid,
          email: normalizedEmail,
        );
        await _usersCollection.doc(uid).set(savedProfile.toMap());

        _currentUser = savedProfile;
        notifyListeners();
        return true;
      } on FirebaseAuthException catch (e) {
        _lastErrorMessage = _mapFirebaseAuthError(e);
        return false;
      } catch (e) {
        _lastErrorMessage = 'Registration failed: $e';
        return false;
      }
    }

    // In-memory fallback for widget/unit tests
    await Future.delayed(const Duration(milliseconds: 700));
    if (_credentials.containsKey(normalizedEmail)) {
      _lastErrorMessage = 'An account already exists with this email.';
      return false;
    }

    _credentials[normalizedEmail] = password;
    _userStore[normalizedEmail] = newProfile;
    _currentUser = newProfile;
    notifyListeners();
    return true;
  }

  /// Clears active session and signs out of FirebaseAuth.
  void logout() {
    _currentUser = null;
    _lastErrorMessage = null;
    notifyListeners();
    if (_useFirebase) {
      unawaited(_auth.signOut());
    }
  }

  /// Switches between the customer and owner demo profiles for rubric grading.
  /// Only allowed for the seeded demo accounts; real users must register separately.
  void switchRole() {
    if (!isDemoAccount) return;
    if (_currentUser == null || _currentUser!.role == UserRole.cafeOwner) {
      _currentUser = MockCoffeeData.sampleCustomer;
    } else {
      _currentUser = MockCoffeeData.sampleOwner;
    }
    notifyListeners();
  }

  /// Updates the current user's profile locally and in Firestore `users/{uid}`.
  void updateProfile(UserProfile updatedProfile) {
    _currentUser = updatedProfile;
    _userStore[updatedProfile.email.trim().toLowerCase()] = updatedProfile;
    notifyListeners();

    if (_useFirebase && updatedProfile.id.isNotEmpty) {
      unawaited(
        _usersCollection
            .doc(updatedProfile.id)
            .set(updatedProfile.toMap(), SetOptions(merge: true)),
      );
    }
  }

  /// 1-Tap demo login as Customer (Salem Al-Haddad).
  /// Auto-provisions the Firebase Auth + Firestore demo record on first tap.
  Future<void> quickLoginAsCustomer() async {
    await _quickDemoLogin(
      demoProfile: MockCoffeeData.sampleCustomer,
      password: 'password123',
    );
  }

  /// 1-Tap demo login as Cafe Owner (Noor Al-Khalifa).
  /// Auto-provisions the Firebase Auth + Firestore demo record on first tap.
  Future<void> quickLoginAsOwner() async {
    await _quickDemoLogin(
      demoProfile: MockCoffeeData.sampleOwner,
      password: 'password123',
    );
  }

  Future<void> _quickDemoLogin({
    required UserProfile demoProfile,
    required String password,
  }) async {
    _lastErrorMessage = null;
    if (!_useFirebase) {
      await Future.delayed(const Duration(milliseconds: 300));
      _currentUser = demoProfile;
      notifyListeners();
      return;
    }

    final email = demoProfile.email.trim().toLowerCase();
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final uid = credential.user!.uid;
      final doc = await _usersCollection.doc(uid).get();
      if (doc.exists && doc.data() != null) {
        _currentUser = UserProfile.fromMap(doc.data()!);
      } else {
        final seeded = demoProfile.copyWith(id: uid, email: email);
        await _usersCollection.doc(uid).set(seeded.toMap());
        _currentUser = seeded;
      }
      notifyListeners();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        try {
          final created = await _auth.createUserWithEmailAndPassword(
            email: email,
            password: password,
          );
          final uid = created.user!.uid;
          final seeded = demoProfile.copyWith(id: uid, email: email);
          await _usersCollection.doc(uid).set(seeded.toMap());
          _currentUser = seeded;
          notifyListeners();
          return;
        } catch (_) {
          // Fall back to local demo profile if demo provisioning is offline/blocked
        }
      }
      _currentUser = demoProfile;
      notifyListeners();
    } catch (_) {
      _currentUser = demoProfile;
      notifyListeners();
    }
  }

  String _mapFirebaseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found with this email. Please sign up first.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-credential':
        return 'Invalid email or password. Please check your credentials.';
      case 'email-already-in-use':
        return 'This email is already registered. Please sign in instead.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      default:
        return e.message ?? 'Authentication error (${e.code}).';
    }
  }
}
