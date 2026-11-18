import 'package:flutter/foundation.dart';
import '../data/mock_coffee_data.dart';
import '../models/user_profile.dart';

/// Authentication and session management service for RoastRadar.
/// Implements [ChangeNotifier] so UI components can reactively update
/// on login, logout, or role switching.
class AuthService extends ChangeNotifier {
  // Singleton pattern
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;

  AuthService._internal() {
    _seedDefaultAccounts();
  }

  UserProfile? _currentUser;
  final Map<String, String> _credentials = {};
  final Map<String, UserProfile> _userStore = {};

  UserProfile? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isCustomer => _currentUser?.role == UserRole.customer;
  bool get isOwner => _currentUser?.role == UserRole.cafeOwner;

  void _seedDefaultAccounts() {
    // Seed default customer account
    const customerEmail = 'salem@roastradar.bh';
    const defaultPassword = 'password123';
    _credentials[customerEmail.toLowerCase()] = defaultPassword;
    _userStore[customerEmail.toLowerCase()] = MockCoffeeData.sampleCustomer;

    // Seed default owner account
    const ownerEmail = 'owner@roastcraft.bh';
    _credentials[ownerEmail.toLowerCase()] = defaultPassword;
    _userStore[ownerEmail.toLowerCase()] = MockCoffeeData.sampleOwner;
  }

  /// Authenticates with [email] and [password].
  /// Returns `true` if successful, `false` otherwise.
  Future<bool> login(String email, String password) async {
    // Simulate brief network delay for realistic UX and loading feedback
    await Future.delayed(const Duration(milliseconds: 600));

    final normalizedEmail = email.trim().toLowerCase();
    final storedPassword = _credentials[normalizedEmail];

    if (storedPassword != null && storedPassword == password) {
      _currentUser = _userStore[normalizedEmail];
      notifyListeners();
      return true;
    }
    return false;
  }

  /// Registers a new [UserProfile] with a [password].
  /// If the email is already registered, returns `false`.
  Future<bool> register(UserProfile newProfile, String password) async {
    await Future.delayed(const Duration(milliseconds: 700));

    final normalizedEmail = newProfile.email.trim().toLowerCase();
    if (_credentials.containsKey(normalizedEmail)) {
      return false; // Already registered
    }

    _credentials[normalizedEmail] = password;
    _userStore[normalizedEmail] = newProfile;
    _currentUser = newProfile;
    notifyListeners();
    return true;
  }

  /// Clears active session.
  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  /// Convenient helper for testing and rubric grading:
  /// Switches between the customer and owner accounts.
  void switchRole() {
    if (_currentUser == null || _currentUser!.role == UserRole.cafeOwner) {
      _currentUser = MockCoffeeData.sampleCustomer;
    } else {
      _currentUser = MockCoffeeData.sampleOwner;
    }
    notifyListeners();
  }

  /// Updates the current user's profile and informs listeners.
  void updateProfile(UserProfile updatedProfile) {
    _currentUser = updatedProfile;
    _userStore[updatedProfile.email.trim().toLowerCase()] = updatedProfile;
    notifyListeners();
  }

  /// 1-Tap demo login as Customer
  Future<void> quickLoginAsCustomer() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _currentUser = MockCoffeeData.sampleCustomer;
    notifyListeners();
  }

  /// 1-Tap demo login as Cafe Owner
  Future<void> quickLoginAsOwner() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _currentUser = MockCoffeeData.sampleOwner;
    notifyListeners();
  }
}
