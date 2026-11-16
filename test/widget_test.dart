import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itcs444_project/main.dart';
import 'package:itcs444_project/models/user_profile.dart';
import 'package:itcs444_project/services/auth_service.dart';

// 1x1 transparent PNG byte array for mock image HTTP responses
final List<int> _kTransparentImageBytes = <int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
];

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
  });

  testWidgets('Renders LoginScreen with validated fields and 1-Tap Demo buttons', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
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

  testWidgets('Quick login as Customer routes to Customer Dashboard', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const RoastRadarApp());
    await tester.pumpAndSettle();

    final customerButton = find.text('Quick Login as Customer (Salem)');
    await tester.ensureVisible(customerButton);
    await tester.tap(customerButton);
    await tester.pumpAndSettle();

    // Verify Customer Dashboard is active
    expect(find.text('Coffee Explorer Portal'), findsOneWidget);
    expect(find.text('Salem Al-Haddad'), findsOneWidget);
    expect(find.text('Specialty Cafes in Bahrain'), findsOneWidget);
  });

  testWidgets('Quick login as Owner routes to Cafe Owner Dashboard', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const RoastRadarApp());
    await tester.pumpAndSettle();

    final ownerButton = find.text('Quick Login as Cafe Owner (Noor)');
    await tester.ensureVisible(ownerButton);
    await tester.tap(ownerButton);
    await tester.pumpAndSettle();

    // Verify Owner Dashboard is active
    expect(find.text('Cafe Owner & Barista Console'), findsOneWidget);
    expect(find.text('BRANCH MANAGER'), findsOneWidget);
    expect(find.text('Today’s Branch Overview'), findsOneWidget);
  });

  testWidgets('Switch Role button dynamically toggles between Explorer and Owner', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const RoastRadarApp());
    await tester.pumpAndSettle();

    // Login as Customer first
    final customerButton = find.text('Quick Login as Customer (Salem)');
    await tester.ensureVisible(customerButton);
    await tester.tap(customerButton);
    await tester.pumpAndSettle();

    expect(find.text('Coffee Explorer Portal'), findsOneWidget);

    // Tap switch role button
    final switchRoleIcon = find.byIcon(Icons.swap_horiz_rounded);
    expect(switchRoleIcon, findsOneWidget);
    await tester.tap(switchRoleIcon);
    await tester.pumpAndSettle();

    // Now in Owner Dashboard
    expect(find.text('Cafe Owner & Barista Console'), findsOneWidget);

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
