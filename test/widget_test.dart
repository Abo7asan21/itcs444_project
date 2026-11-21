import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itcs444_project/main.dart';
import 'package:itcs444_project/models/user_profile.dart';
import 'package:itcs444_project/services/auth_service.dart';
import 'package:itcs444_project/services/comparison_service.dart';

// Valid 1x1 transparent PNG
final Uint8List _kTransparentImageBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

class _TestHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return _MockHttpClient();
  }
}

class _MockHttpClient implements HttpClient {
  @override
  bool autoUncompress = true;
  @override
  Duration? connectionTimeout;
  @override
  Duration idleTimeout = const Duration(seconds: 15);
  @override
  int? maxConnectionsPerHost;
  @override
  String? userAgent;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _MockHttpClientRequest();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MockHttpClientRequest implements HttpClientRequest {
  @override
  final HttpHeaders headers = _MockHttpHeaders();

  @override
  Future<HttpClientResponse> close() async => _MockHttpClientResponse();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MockHttpHeaders implements HttpHeaders {
  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {}
  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MockHttpClientResponse extends Stream<List<int>> implements HttpClientResponse {
  @override
  int get statusCode => 200;

  @override
  int get contentLength => _kTransparentImageBytes.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  final HttpHeaders headers = _MockHttpHeaders();

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.fromIterable([_kTransparentImageBytes]).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() {
    HttpOverrides.global = _TestHttpOverrides();
  });

  setUp(() {
    AuthService().logout();
    ComparisonService().resetFilterCriteria();
    ComparisonService().setComparisonPair(['cafe_seef_01', 'cafe_adliya_02']);
  });

  testWidgets('Renders LoginScreen with validated fields and 1-Tap Demo buttons', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const RoastRadarApp());
    await tester.pumpAndSettle();

    expect(find.text('RoastRadar'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2)); // Email & Password
    expect(find.text('Quick Login as Customer (Salem)'), findsOneWidget);
    expect(find.text('Quick Login as Cafe Owner (Noor)'), findsOneWidget);
  });

  testWidgets('Customer Navigation Shell: Explore, Compare, and Profile tabs', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const RoastRadarApp());
    await tester.pumpAndSettle();

    final customerButton = find.text('Quick Login as Customer (Salem)');
    await tester.ensureVisible(customerButton);
    await tester.tap(customerButton);
    await tester.pumpAndSettle();

    // Verify Tab 0 (Explore)
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Compare'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Specialty Cafes in Bahrain'), findsOneWidget);

    // Switch to Tab 1 (Compare)
    await tester.tap(find.text('Compare'));
    await tester.pumpAndSettle();
    expect(find.text('RoastRadar Matrix'), findsOneWidget);
    expect(find.text('Side-by-Side Specialty Cafe Comparison Tool'), findsOneWidget);

    // Switch to Tab 2 (Profile)
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('COFFEE EXPLORER • BAHRAIN'), findsOneWidget);
    expect(find.text('Coffee Taster Preferences'), findsOneWidget);
    expect(find.text('Favorite Specialty Drinks'), findsOneWidget);

    // Scroll and save profile changes
    final saveButton = find.widgetWithText(ElevatedButton, 'Save Profile Changes');
    await tester.scrollUntilVisible(
      saveButton,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(saveButton);
    await tester.pump();
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('Comparison Engine: Side-by-side metrics, best-value badges, presets & saving lists', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const RoastRadarApp());
    await tester.pumpAndSettle();

    // Quick login as Customer
    await tester.tap(find.text('Quick Login as Customer (Salem)'));
    await tester.pumpAndSettle();

    // Navigate to Compare tab
    await tester.tap(find.text('Compare'));
    await tester.pumpAndSettle();

    // Verify comparison categories are rendered
    expect(find.text('Drink Pricing in BHD'), findsOneWidget);
    expect(find.text('Work & Study Environment'), findsOneWidget);
    expect(find.text('Convenience & Facilities'), findsOneWidget);

    // Verify best value badges are calculated and rendered
    expect(find.text('Best Value'), findsWidgets);

    // Switch to preset: Study Spots
    final presetChip = find.text('Study Spots');
    await tester.ensureVisible(presetChip);
    await tester.tap(presetChip);
    await tester.pumpAndSettle();
    expect(find.textContaining('Black 22'), findsWidgets);

    // Open Save Comparison Dialog
    final saveIcon = find.byTooltip('Save This Comparison');
    expect(saveIcon, findsOneWidget);
    await tester.ensureVisible(saveIcon);
    await tester.tap(saveIcon);
    await tester.pumpAndSettle();

    expect(find.text('Save Comparison List'), findsOneWidget);
    expect(find.text('Quick Suggestions:'), findsOneWidget);

    // Pick a suggestion & save
    await tester.tap(find.text('Exam Study Spots'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save List'));
    await tester.pump();
    expect(find.byType(SnackBar), findsOneWidget);

    // Open Saved Lists Sheet
    await tester.pumpAndSettle();
    final savedListsIcon = find.byTooltip('My Saved Lists');
    await tester.ensureVisible(savedListsIcon);
    await tester.tap(savedListsIcon);
    await tester.pumpAndSettle();

    expect(find.text('My Saved Lists (3)'), findsOneWidget);
    expect(find.text('Exam Study Spots (Quiet & Outlets)'), findsOneWidget);
  });

  testWidgets('Explore Feed: Smart search, multi-parameter filter sheet, and "+ Compare" shortcut', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const RoastRadarApp());
    await tester.pumpAndSettle();

    // Quick login as Customer
    await tester.tap(find.text('Quick Login as Customer (Salem)'));
    await tester.pumpAndSettle();

    // Verify search input field exists
    expect(find.byType(TextField), findsOneWidget);

    // Enter search text "Seef"
    await tester.enterText(find.byType(TextField), 'Seef');
    await tester.pumpAndSettle();
    expect(find.text('Roast Craft Coffee Roasters'), findsOneWidget);
    expect(find.text('The Dot Specialty Lab'), findsNothing);

    // Clear search text
    final clearIcon = find.byIcon(Icons.clear);
    expect(clearIcon, findsOneWidget);
    await tester.tap(clearIcon);
    await tester.pumpAndSettle();

    // Tap Filter button to open SearchFilterSheet
    final filterButton = find.byIcon(Icons.tune_rounded);
    expect(filterButton, findsOneWidget);
    await tester.tap(filterButton);
    await tester.pumpAndSettle();

    expect(find.text('Filter Specialty Cafes'), findsOneWidget);
    expect(find.text('Maximum Drink Price'), findsOneWidget);
    expect(find.text('Must Have Power Outlets'), findsOneWidget);

    // Apply filters
    await tester.tap(find.text('Apply Filters'));
    await tester.pumpAndSettle();

    // Tap compare action on the first cafe card in the feed
    final compareButton = find.widgetWithText(OutlinedButton, 'Comparing').first;
    await tester.tap(compareButton);
    await tester.pumpAndSettle();

    // Verify auto-switched to Compare tab
    expect(find.text('RoastRadar Matrix'), findsOneWidget);
  });

  testWidgets('Quick login as Owner routes to Cafe Owner Navigation Shell with 3 tabs', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const RoastRadarApp());
    await tester.pumpAndSettle();

    final ownerButton = find.text('Quick Login as Cafe Owner (Noor)');
    await tester.ensureVisible(ownerButton);
    await tester.tap(ownerButton);
    await tester.pumpAndSettle();

    // Verify Tab 0 (Overview)
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Branch Setup'), findsOneWidget);
    expect(find.text('Passes'), findsOneWidget);
    expect(find.text('BRANCH MANAGER'), findsOneWidget);
    expect(find.text('Today’s Branch Overview'), findsOneWidget);

    // Switch to Tab 1 (Branch Setup)
    await tester.tap(find.text('Branch Setup'));
    await tester.pumpAndSettle();
    expect(find.text('BRANCH SPECIFICATIONS'), findsOneWidget);
    expect(find.text('Work & Study Amenities'), findsOneWidget);
    expect(find.text('Live Menu Prices (BHD)'), findsOneWidget);

    // Scroll and save branch specs
    final saveBranchBtn = find.widgetWithText(ElevatedButton, 'Save Branch Specifications');
    await tester.scrollUntilVisible(
      saveBranchBtn,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(saveBranchBtn);
    await tester.pump();
    expect(find.byType(SnackBar), findsOneWidget);

    // Switch to Tab 2 (Passes & Reservations)
    await tester.pumpAndSettle();
    await tester.tap(find.text('Passes'));
    await tester.pumpAndSettle();
    expect(find.text('PASSES & RESERVATIONS'), findsOneWidget);
    expect(find.text('Today’s Table Reservations'), findsOneWidget);
    expect(find.text('Active Member Coffee Passes'), findsOneWidget);
  });

  testWidgets('Switch Role button dynamically toggles between Explorer and Owner shells', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const RoastRadarApp());
    await tester.pumpAndSettle();

    // Login as Customer first
    final customerButton = find.text('Quick Login as Customer (Salem)');
    await tester.ensureVisible(customerButton);
    await tester.tap(customerButton);
    await tester.pumpAndSettle();

    expect(find.text('Explore'), findsOneWidget);

    // Tap switch role button
    final switchRoleIcon = find.byIcon(Icons.swap_horiz_rounded);
    expect(switchRoleIcon, findsOneWidget);
    await tester.tap(switchRoleIcon);
    await tester.pumpAndSettle();

    // Now in Owner Shell
    expect(find.text('Branch Setup'), findsOneWidget);
    expect(find.text('BRANCH MANAGER'), findsOneWidget);

    // Tap logout button
    final logoutIcon = find.byIcon(Icons.logout_rounded);
    expect(logoutIcon, findsOneWidget);
    await tester.tap(logoutIcon);
    await tester.pumpAndSettle();

    // Back to LoginScreen
    expect(find.text('Sign In'), findsOneWidget);
  });

  test('AuthService handles credentials, role registration, and session accurately', () async {
    final auth = AuthService();
    auth.logout();
    expect(auth.isAuthenticated, isFalse);

    // Test invalid credentials
    final failResult = await auth.login('salem@roastradar.bh', 'wrongPassword');
    expect(failResult, isFalse);
    expect(auth.isAuthenticated, isFalse);

    // Test valid customer login
    final successCustomer = await auth.login('salem@roastradar.bh', 'password123');
    expect(successCustomer, isTrue);
    expect(auth.isAuthenticated, isTrue);
    expect(auth.currentUser?.role, UserRole.customer);
    expect(auth.isCustomer, isTrue);
    expect(auth.isOwner, isFalse);

    // Test role switch
    auth.switchRole();
    expect(auth.currentUser?.role, UserRole.cafeOwner);
    expect(auth.isOwner, isTrue);

    // Test new registration
    const newEmail = 'newbarista@crust.bh';
    final newProfile = const UserProfile(
      id: 'user_new_01',
      name: 'Ahmed Barista',
      email: newEmail,
      phone: '33221100',
      role: UserRole.cafeOwner,
      profileImageUrl: 'https://example.com/avatar.jpg',
      managedCafeName: 'Crust & Crema',
      managedNeighborhood: 'Seef',
    );
    final regSuccess = await auth.register(newProfile, 'secretPass123');
    expect(regSuccess, isTrue);
    expect(auth.currentUser?.name, 'Ahmed Barista');
    expect(auth.currentUser?.managedCafeName, 'Crust & Crema');

    // Duplicate registration should fail
    final duplicateReg = await auth.register(newProfile, 'secretPass123');
    expect(duplicateReg, isFalse);
  });
}
