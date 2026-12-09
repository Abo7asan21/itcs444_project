import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itcs444_project/core/theme/app_theme.dart';
import 'package:itcs444_project/data/mock_coffee_data.dart';
import 'package:itcs444_project/main.dart';
import 'package:itcs444_project/models/cafe_menu_item.dart';
import 'package:itcs444_project/models/order_model.dart';
import 'package:itcs444_project/models/user_profile.dart';
import 'package:itcs444_project/screens/customer/cafe_comparison_screen.dart';
import 'package:itcs444_project/screens/customer/cafe_details_screen.dart';
import 'package:itcs444_project/screens/customer/cafe_reviews_screen.dart';
import 'package:itcs444_project/screens/customer/cart_screen.dart';
import 'package:itcs444_project/screens/customer/customer_orders_screen.dart';
import 'package:itcs444_project/screens/customer/customer_passes_screen.dart';
import 'package:itcs444_project/screens/customer/customer_profile_screen.dart';
import 'package:itcs444_project/screens/customer/item_details_screen.dart';
import 'package:itcs444_project/screens/customer/table_booking_screen.dart';
import 'package:itcs444_project/screens/owner/barista_session_workflow.dart';
import 'package:itcs444_project/screens/owner/coffee_pass_crud_screen.dart';
import 'package:itcs444_project/screens/owner/financial_analytics_screen.dart';
import 'package:itcs444_project/screens/owner/owner_menu_crud_screen.dart';
import 'package:itcs444_project/screens/owner/owner_orders_screen.dart';
import 'package:itcs444_project/screens/owner/owner_passes_bookings_screen.dart';
import 'package:itcs444_project/services/auth_service.dart';
import 'package:itcs444_project/services/booking_service.dart';
import 'package:itcs444_project/services/cafe_repository.dart';
import 'package:itcs444_project/services/comparison_service.dart';
import 'package:itcs444_project/services/financial_and_review_service.dart';
import 'package:itcs444_project/services/order_service.dart';
import 'package:itcs444_project/services/pass_lifecycle_service.dart';
import 'package:itcs444_project/services/theme_service.dart';
import 'package:itcs444_project/widgets/shimmer_loading_skeleton.dart';
import 'package:itcs444_project/widgets/theme_toggle_button.dart';
import 'package:itcs444_project/widgets/user_avatar.dart';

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
    ComparisonService().clearComparison();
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
    final compareTab = find.descendant(
      of: find.byType(BottomNavigationBar),
      matching: find.text('Compare'),
    );
    expect(compareTab, findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Specialty Cafes in Bahrain'), findsOneWidget);

    // Switch to Tab 1 (Compare)
    await tester.tap(compareTab);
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

    // Navigate to Compare tab (starts empty with 0 selected cafes)
    final compareTab = find.descendant(
      of: find.byType(BottomNavigationBar),
      matching: find.text('Compare'),
    );
    await tester.tap(compareTab);
    await tester.pumpAndSettle();

    expect(find.text('Build Your Side-by-Side Comparison'), findsOneWidget);
    expect(find.text('+ Select Cafe 1'), findsWidgets);
    expect(find.text('+ Select Cafe 2'), findsWidgets);

    // Verify comparison categories are rendered even at 0 cafes
    expect(find.text('Drink Pricing in BHD'), findsOneWidget);
    expect(find.text('Work & Study Environment'), findsOneWidget);
    expect(find.text('Seating & Comfort'), findsOneWidget);
    expect(find.text('Convenience & Facilities'), findsOneWidget);

    // Add Cafe 1 (Roast Craft)
    await tester.tap(find.text('Add Cafe'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Roast Craft Coffee Roasters').last);
    await tester.pumpAndSettle();

    expect(find.text('Roast Craft Coffee Roasters'), findsWidgets);
    expect(find.text('+ Select Cafe 2 to Compare'), findsWidgets);

    // Add Cafe 2 (The Dot)
    await tester.tap(find.text('Add Cafe'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('The Dot Specialty Lab').last);
    await tester.pumpAndSettle();

    // Verify best value badges are calculated and rendered
    expect(find.text('Best Value'), findsWidgets);

    // Tap Clear All and verify reset to 0 cafes
    await tester.tap(find.text('Clear All'));
    await tester.pumpAndSettle();
    expect(find.text('+ Select Cafe 1'), findsWidgets);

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
    final compareButton = find.widgetWithText(OutlinedButton, 'Compare').first;
    await tester.tap(compareButton);
    await tester.pumpAndSettle();

    // Verify auto-switched to Compare tab with Cafe 1 loaded and Slot 2 empty
    expect(find.text('RoastRadar Matrix'), findsOneWidget);
    expect(find.text('+ Select Cafe 2 to Compare'), findsWidgets);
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

  testWidgets('Customer Table Booking: date/slot selection, zone/guest picker, and confirmation', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const RoastRadarApp());
    await tester.pumpAndSettle();

    // Login as Salem
    final customerButton = find.text('Quick Login as Customer (Salem)');
    await tester.ensureVisible(customerButton);
    await tester.tap(customerButton);
    await tester.pumpAndSettle();

    // Find and tap "Book a Table" on the first cafe card
    final bookTableBtn = find.widgetWithText(ElevatedButton, 'Book a Table').first;
    await tester.scrollUntilVisible(
      bookTableBtn,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(bookTableBtn);
    await tester.pumpAndSettle();

    // Verify Table Booking screen rendered
    expect(find.text('1. Select Date'), findsOneWidget);
    expect(find.text('2. Select Time Slot'), findsOneWidget);
    expect(find.text('3. Preferred Seating Zone'), findsOneWidget);

    // Verify 10:30 AM is booked (disabled) and 12:00 PM is blocked
    expect(find.text('10:30 AM'), findsOneWidget);
    expect(find.text('12:00 PM'), findsOneWidget);

    // Select tomorrow so 04:00 PM is always in the future
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    await tester.tap(find.text('${tomorrow.day}').first);
    await tester.pumpAndSettle();

    // Tap an available slot: 04:00 PM
    final slot0400 = find.text('04:00 PM');
    await tester.ensureVisible(slot0400);
    await tester.tap(slot0400);
    await tester.pumpAndSettle();

    // Increment guest counter
    final addGuestIcon = find.byIcon(Icons.add_rounded);
    await tester.tap(addGuestIcon);
    await tester.pumpAndSettle();
    expect(find.text('3'), findsAtLeastNWidgets(1));

    // Confirm reservation
    final confirmBtn = find.widgetWithText(ElevatedButton, 'Confirm Reservation');
    await tester.scrollUntilVisible(
      confirmBtn,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(confirmBtn);
    await tester.pumpAndSettle();

    // Verify confirmation dialog
    expect(find.text('Table Reserved!'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);

    // Dismiss dialog
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    // Verify user is back on Explore feed
    expect(find.text('Explore'), findsOneWidget);

    // Verify booking in BookingService
    final bookings = BookingService().getBookingsForCustomer('Salem Al-Haddad');
    expect(bookings.any((b) => b.timeSlot == '04:00 PM' && b.guestCount == 3), isTrue);
  });

  testWidgets('Customer Profile: shows active table reservations with rescheduling', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const RoastRadarApp());
    await tester.pumpAndSettle();

    // Login as Salem
    final customerButton = find.text('Quick Login as Customer (Salem)');
    await tester.ensureVisible(customerButton);
    await tester.tap(customerButton);
    await tester.pumpAndSettle();

    // Switch to Profile Tab
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    // Scroll to "My Table Reservations"
    final reservationsHeader = find.text('My Table Reservations');
    await tester.scrollUntilVisible(
      reservationsHeader,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    expect(reservationsHeader, findsOneWidget);

    // Find and tap Reschedule button on the first reservation
    final rescheduleBtn = find.widgetWithText(OutlinedButton, 'Reschedule').first;
    await tester.scrollUntilVisible(
      rescheduleBtn,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(rescheduleBtn);
    await tester.pumpAndSettle();

    // Reschedule bottom sheet opens
    expect(find.text('Reschedule Reservation'), findsOneWidget);
    expect(find.text('Pick New Time Slot'), findsOneWidget);

    // Pick tomorrow in reschedule sheet so 08:30 PM is always in the future
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    await tester.tap(find.text('${tomorrow.day}/${tomorrow.month}'));
    await tester.pumpAndSettle();

    // Pick 08:30 PM
    final slot0830 = find.text('08:30 PM');
    await tester.tap(slot0830);
    await tester.pumpAndSettle();

    // Tap Update Reservation
    final updateBtn = find.widgetWithText(ElevatedButton, 'Update Reservation');
    await tester.tap(updateBtn);
    await tester.pumpAndSettle();

    // Verify updated slot in service
    final bookings = BookingService().getBookingsForCustomer('Salem Al-Haddad');
    expect(bookings.any((b) => b.timeSlot == '08:30 PM'), isTrue);
  });

  testWidgets('Owner Passes & Bookings: Seating guests and Barista slot blocking', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const RoastRadarApp());
    await tester.pumpAndSettle();

    // Login as Cafe Owner
    final ownerButton = find.text('Quick Login as Cafe Owner (Noor)');
    await tester.ensureVisible(ownerButton);
    await tester.tap(ownerButton);
    await tester.pumpAndSettle();

    // Navigate to Passes tab
    await tester.tap(find.text('Passes'));
    await tester.pumpAndSettle();

    expect(find.text('PASSES & RESERVATIONS'), findsOneWidget);
    expect(find.text('Today’s Table Reservations'), findsOneWidget);

    // Seat guest if any confirmed booking exists
    final seatGuestBtn = find.widgetWithText(ElevatedButton, 'Seat Guest');
    if (seatGuestBtn.evaluate().isNotEmpty) {
      await tester.scrollUntilVisible(
        seatGuestBtn.first,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(seatGuestBtn.first);
      await tester.pumpAndSettle();
    }

    // Scroll to Barista Slot Blocking
    final blockSlotBtn = find.widgetWithText(OutlinedButton, 'Block Slot');
    await tester.scrollUntilVisible(
      blockSlotBtn,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    expect(blockSlotBtn, findsOneWidget);

    // Tap Block Slot
    await tester.tap(blockSlotBtn);
    await tester.pumpAndSettle();

    expect(find.text('Block Time Slot'), findsOneWidget);
    final confirmBlockBtn = find.widgetWithText(ElevatedButton, 'Confirm Block');
    await tester.tap(confirmBlockBtn);
    await tester.pumpAndSettle();

    // Verify slot blocking added
    expect(BookingService().allBlockedSlots.isNotEmpty, isTrue);
  });

  testWidgets('Owner Coffee Pass CRUD: creates, edits, and deletes pass offerings', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(
        home: CoffeePassCrudScreen(cafeId: 'cafe_seef_01'),
      ),
    );
    await tester.pumpAndSettle();

    // Verify screen title and seeded passes
    expect(find.text('Manage Pass Offerings'), findsOneWidget);
    expect(find.text('Specialty V60 Explorer Pass'), findsOneWidget);

    // Tap New Pass button
    final newPassBtn = find.widgetWithText(ElevatedButton, 'New Pass');
    await tester.tap(newPassBtn);
    await tester.pumpAndSettle();

    expect(find.text('Create Coffee Pass'), findsOneWidget);

    // Enter pass details
    await tester.enterText(find.widgetWithText(TextFormField, 'Pass Title'), 'Cold Brew Summer Bundle');
    await tester.enterText(find.widgetWithText(TextFormField, 'Total Cups'), '12');
    await tester.enterText(find.widgetWithText(TextFormField, 'Price (BHD)'), '24.000');
    await tester.enterText(find.widgetWithText(TextFormField, 'Validity (Days)'), '45');
    await tester.enterText(find.widgetWithText(TextFormField, 'Description'), '12 chilled nitro cold brew drinks');

    // Tap Create
    final createBtn = find.widgetWithText(ElevatedButton, 'Create');
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    // Verify new pass appears in the list
    expect(find.text('Cold Brew Summer Bundle'), findsOneWidget);
    expect(find.text('12 Cups Total'), findsOneWidget);

    // Delete the newly created pass
    final deleteIcons = find.byIcon(Icons.delete_outline);
    await tester.tap(deleteIcons.first);
    await tester.pumpAndSettle();

    expect(find.text('Delete Pass Offering?'), findsOneWidget);
    final deleteConfirmBtn = find.widgetWithText(ElevatedButton, 'Delete');
    await tester.tap(deleteConfirmBtn);
    await tester.pumpAndSettle();

    // Verify deleted
    expect(find.text('Cold Brew Summer Bundle'), findsNothing);
  });

  testWidgets('Customer Coffee Pass: visual cup counter grid (8/10 cups), QR redemption code modal, and bundle browsing', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(
        home: CustomerPassesScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify screen title and active pass details
    expect(find.text('Specialty Coffee Passes'), findsOneWidget);
    expect(find.text('Specialty V60 Explorer Pass'), findsOneWidget);
    expect(find.text('8 / 10 Cups Remaining'), findsOneWidget);
    expect(find.text('Live Cup Counter Matrix'), findsOneWidget);
    expect(find.text('Available'), findsOneWidget);
    expect(find.text('Redeemed'), findsOneWidget);

    // Tap "Redeem a Cup"
    final redeemBtn = find.widgetWithText(ElevatedButton, 'Redeem a Cup');
    await tester.tap(redeemBtn);
    await tester.pumpAndSettle();

    // Verify redemption modal with 4-digit code
    expect(find.text('Redeem Cup'), findsOneWidget);
    expect(find.text('REDEMPTION CODE'), findsOneWidget);
    expect(find.text('RR-4921'), findsOneWidget);

    // Tap "Send to Barista"
    final sendToBaristaBtn = find.widgetWithText(ElevatedButton, 'Send to Barista');
    await tester.tap(sendToBaristaBtn);
    await tester.pumpAndSettle();

    // Animated success dialog appears
    expect(find.text('Cup Request Sent!'), findsOneWidget);
    await tester.tap(find.text('Awesome!'));
    await tester.pumpAndSettle();

    // Switch to Tab 2: Browse Pass Bundles
    await tester.tap(find.text('Browse Pass Bundles'));
    await tester.pumpAndSettle();

    expect(find.text('Bahrain Specialty Coffee Passes'), findsOneWidget);
    expect(find.text('Subscribe & Activate Pass'), findsAtLeastNWidgets(1));
  });

  testWidgets('Barista Workflow & Proof Photo: advances status, attaches proof photo, and decrements pass counter', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    final passService = PassLifecycleService();
    final initialSalemPass = passService.getPassesForCustomer('Salem Al-Haddad').first;
    final initialRemaining = initialSalemPass.remainingCups; // 8 cups

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: BaristaSessionWorkflowView(
              cafeId: 'cafe_seef_01',
              cafeName: 'Roast Craft Coffee Roasters',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify live barista queue header
    expect(find.text('BARISTA WORKFLOW & STATUS PIPELINE'), findsOneWidget);
    expect(find.text('Live Brewing & Serving Queue'), findsOneWidget);

    // Find the scheduled session for Salem Al-Haddad
    expect(find.text('Salem Al-Haddad'), findsAtLeastNWidgets(1));

    // Tap "Start Brewing / Seating" to move to In Progress
    final startBrewingBtn = find.widgetWithText(ElevatedButton, 'Start Brewing / Seating').first;
    await tester.tap(startBrewingBtn);
    await tester.pumpAndSettle();

    // Verify button transitioned to "Complete & Proof Photo"
    final completeBtn = find.widgetWithText(ElevatedButton, 'Complete & Proof Photo').first;
    expect(completeBtn, findsOneWidget);

    // Tap "Complete & Proof Photo"
    await tester.tap(completeBtn);
    await tester.pumpAndSettle();

    // Verify proof photo completion dialog
    expect(find.text('Proof of Serving Photo'), findsOneWidget);
    expect(find.text('Select Proof Photo Preset'), findsOneWidget);

    // Tap "Complete & Deduct Cup"
    final markCompletedBtn = find.widgetWithText(ElevatedButton, 'Complete & Deduct Cup');
    await tester.tap(markCompletedBtn);
    await tester.pumpAndSettle();

    // Verify session status updated
    expect(find.text('Completed & Served'), findsAtLeastNWidgets(1));

    // Verify Salem's pass counter was automatically decremented by 1!
    final updatedSalemPass = passService.getPassesForCustomer('Salem Al-Haddad').first;
    expect(updatedSalemPass.remainingCups, initialRemaining - 1);
  });

  testWidgets('Owner Financial Hub: displays revenue chart, expense filters, and logs new expense', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(
        home: FinancialAnalyticsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify dynamic gross revenue and live badge
    expect(find.text('Financial & Revenue Hub'), findsOneWidget);
    expect(find.text('Live Revenue'), findsOneWidget);
    expect(find.text('Total Gross Revenue'), findsOneWidget);

    // Verify 6-month chart labels (window rolls with the current date)
    const monthNames = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    final oldest = DateTime.now().month - 5;
    final newest = DateTime.now().month;
    expect(find.text('6-Month Revenue Trend'), findsOneWidget);
    expect(find.text(monthNames[((oldest - 1) % 12 + 12) % 12]), findsOneWidget);
    expect(find.text(monthNames[((newest - 1) % 12 + 12) % 12]), findsOneWidget);

    // Verify pre-seeded expenses
    expect(find.text('Specialty Green Beans (Ethiopia Guji & Colombia Huila)'), findsOneWidget);
    expect(find.text('Fresh Jersey & Barista Oat Milk Supply'), findsOneWidget);
    expect(find.text('Eco Takeaway Cups & Roastery Packaging'), findsOneWidget);

    // Filter by Overdue
    final overdueChip = find.widgetWithText(ChoiceChip, 'Overdue');
    await tester.scrollUntilVisible(
      overdueChip,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(overdueChip);
    await tester.pumpAndSettle();

    expect(find.text('Eco Takeaway Cups & Roastery Packaging'), findsOneWidget);
    expect(find.text('Specialty Green Beans (Ethiopia Guji & Colombia Huila)'), findsNothing);

    // Switch back to All
    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();

    // Tap Log Expense FAB
    await tester.tap(find.widgetWithText(FloatingActionButton, 'Log Expense'));
    await tester.pumpAndSettle();

    expect(find.text('Log Operational Expense'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Expense / Invoice Title'), 'La Marzocco Gasket Kit');
    await tester.enterText(find.widgetWithText(TextFormField, 'Amount (BHD)'), '42.500');

    await tester.tap(find.widgetWithText(ElevatedButton, 'Save Expense'));
    await tester.pumpAndSettle();

    expect(find.text('La Marzocco Gasket Kit'), findsOneWidget);
    expect(find.text('42.500 BHD'), findsOneWidget);
  });

  testWidgets('Customer Cafe Reviews: displays 4-attribute ratings, photo reviews, and submits new review', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    final cafe = MockCoffeeData.mockCafes.first;
    final initialCount = FinancialAndReviewService().getReviewsForCafe(cafe.id).length;

    await tester.pumpWidget(
      MaterialApp(
        home: CafeReviewsScreen(cafe: cafe),
      ),
    );
    await tester.pumpAndSettle();

    // Verify 4 attribute progress bars
    expect(find.text('Coffee Quality'), findsOneWidget);
    expect(find.text('Wi-Fi Reliability'), findsOneWidget);
    expect(find.text('Study Vibe & Comfort'), findsOneWidget);
    expect(find.text('Value for Money'), findsOneWidget);

    // Verify seeded review text
    expect(find.textContaining('Best Ethiopian V60 in Seef!'), findsOneWidget);

    // Tap Write a Review FAB
    await tester.tap(find.widgetWithText(FloatingActionButton, 'Write a Review'));
    await tester.pumpAndSettle();

    expect(find.text('Write a Specialty Review'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'Share your experience'),
      'Amazing cold brew and super fast fiber Wi-Fi for studying!',
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Submit Review'));
    await tester.pumpAndSettle();

    // Verify new review appears and count incremented
    expect(find.text('Amazing cold brew and super fast fiber Wi-Fi for studying!'), findsOneWidget);
    expect(FinancialAndReviewService().getReviewsForCafe(cafe.id).length, initialCount + 1);
  });

  testWidgets('Final Polish: Dark Theme toggle (Midnight Espresso) & Shimmer loading skeleton', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    ThemeService().setThemeMode(ThemeMode.light);

    await tester.pumpWidget(const RoastRadarApp());
    await tester.pumpAndSettle();

    // Quick login as Customer (login() has a 400ms simulated delay)
    final customerButton = find.text('Quick Login as Customer (Salem)');
    await tester.ensureVisible(customerButton);
    await tester.tap(customerButton);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(ShimmerCafeListSkeleton), findsOneWidget);

    // Wait for 800ms shimmer timer to finish
    await tester.pumpAndSettle();
    expect(find.byType(ShimmerCafeListSkeleton), findsNothing);
    expect(find.text('Roast Craft Coffee Roasters'), findsOneWidget);

    // Toggle Dark Theme ("Midnight Espresso")
    expect(ThemeService().isDarkMode, isFalse);
    await tester.tap(find.byType(ThemeToggleButton));
    await tester.pumpAndSettle();

    expect(ThemeService().isDarkMode, isTrue);

    // Toggle back to Light Mode
    await tester.tap(find.byType(ThemeToggleButton));
    await tester.pumpAndSettle();
    expect(ThemeService().isDarkMode, isFalse);
  });

  testWidgets('CafeDetailsScreen: displays Hero header, workspace matrix, categorized menu, and bottom dock', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    final cafe = MockCoffeeData.mockCafes.first;

    await tester.pumpWidget(
      MaterialApp(
        home: CafeDetailsScreen(cafe: cafe),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Hero header, title, and workspace matrix
    expect(find.byType(Hero), findsOneWidget);
    expect(find.text('Roast Craft Coffee Roasters'), findsOneWidget);
    expect(find.text('Work & Study Environment'), findsOneWidget);
    expect(find.text('Ultra (150+ Mbps)'), findsOneWidget);

    // Verify Specialty Coffee Menu and tasting notes
    expect(find.text('Specialty Coffee Menu'), findsOneWidget);
    expect(find.text('Ethiopian Guji V60'), findsOneWidget);
    expect(find.text('Jasmine'), findsOneWidget);

    // Filter menu by Pastries
    final pastriesChip = find.widgetWithText(ChoiceChip, 'Pastries');
    await tester.ensureVisible(pastriesChip);
    await tester.tap(pastriesChip);
    await tester.pumpAndSettle();

    expect(find.text('Cardamom Honey Croissant'), findsOneWidget);
    expect(find.text('Ethiopian Guji V60'), findsNothing);

    // Verify bottom action dock
    expect(find.widgetWithText(ElevatedButton, 'Book a Table'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Compare'), findsOneWidget);
  });

  testWidgets('Phase A: UserAvatar default guest fallback & ImagePicker bottom sheet', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    // 1. Default guest avatar renders person icon when imageUrl is empty
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: UserAvatar(imageUrl: '', radius: 32, isEditable: true),
        ),
      ),
    );
    expect(find.byIcon(Icons.person_rounded), findsOneWidget);
    expect(find.byIcon(Icons.camera_alt_rounded), findsOneWidget);

    // 2. Customer Profile opens Camera/Gallery bottom sheet & resets to default
    await tester.pumpWidget(const RoastRadarApp());
    await tester.pumpAndSettle();

    final customerButton = find.text('Quick Login as Customer (Salem)');
    await tester.ensureVisible(customerButton);
    await tester.tap(customerButton);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    // Tap editable UserAvatar on Profile header
    await tester.tap(find.byType(UserAvatar));
    await tester.pumpAndSettle();

    expect(find.text('Update Profile Photo'), findsOneWidget);
    expect(find.text('Take a Photo'), findsOneWidget);
    expect(find.text('Choose from Gallery'), findsOneWidget);
    expect(find.text('Remove Photo / Use Default'), findsOneWidget);

    // Tap Remove Photo / Use Default -> resets to guest avatar
    await tester.tap(find.text('Remove Photo / Use Default'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(UserAvatar),
        matching: find.byIcon(Icons.person_rounded),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Dynamic Branch Stats: new cafe branch (668 Cafe) starts at 0.000 BHD and empty expenses', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(
        home: FinancialAnalyticsScreen(
          cafeId: 'cafe_668_new',
          cafeName: '668 Cafe',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('New Branch'), findsOneWidget);
    expect(find.text('0.000 BHD'), findsAtLeastNWidgets(1));
    expect(find.text('No expenses logged yet'), findsOneWidget);
  });

  testWidgets('Cafe Ordering & Kitchen Workflow: ItemDetails -> CartScreen -> OwnerOrdersScreen', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    final orderService = OrderService();
    orderService.clearCart();

    final cafe = MockCoffeeData.mockCafes.first;
    final menuItem = cafe.menu.first;

    // 1. ItemDetailsScreen: select Medium size, increment quantity to 2, add to cart
    await tester.pumpWidget(
      MaterialApp(
        home: ItemDetailsScreen(cafe: cafe, item: menuItem),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(menuItem.name), findsAtLeastNWidgets(1));

    await tester.tap(find.textContaining('Medium'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Add to Cart'));
    await tester.pumpAndSettle();

    expect(orderService.cartCount, 2);

    // 2. CartScreen: select Pay in Branch upon Receipt and place order
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        home: const CartScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(menuItem.name), findsOneWidget);

    await tester.tap(find.text('Pay in Branch upon Receipt'));
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Place Order'));
    await tester.pumpAndSettle();

    expect(find.text('Order Placed!'), findsOneWidget);
    expect(orderService.cartCount, 0);

    // Dismiss success dialog
    await tester.tap(find.text('Awesome!'));
    await tester.pumpAndSettle();

    // 3. OwnerOrdersScreen: verify order appears with Received badge and advances through statuses
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        home: Scaffold(
          body: OwnerOrdersScreen(
            cafeId: cafe.id,
            cafeName: cafe.name,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Received'), findsAtLeastNWidgets(1));
    expect(find.text('Start Preparing'), findsOneWidget);

    await tester.tap(find.text('Start Preparing'));
    await tester.pumpAndSettle();

    expect(find.text('Preparing'), findsAtLeastNWidgets(1));
    expect(find.text('Mark as Ready'), findsOneWidget);

    await tester.tap(find.text('Mark as Ready'));
    await tester.pumpAndSettle();

    expect(find.text('Ready'), findsAtLeastNWidgets(1));
    expect(find.text('Complete Order'), findsOneWidget);

    await tester.tap(find.text('Complete Order'));
    await tester.pumpAndSettle();

    expect(find.text('Completed'), findsAtLeastNWidgets(1));

    // 4. CustomerOrdersScreen: verify customer sees their completed order
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        home: const CustomerOrdersScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('My Orders'), findsOneWidget);
    expect(find.text(cafe.name), findsOneWidget);
    expect(find.text('Completed'), findsAtLeastNWidgets(1));
  });

  testWidgets('Owner Menu CRUD & Live CafeDetailsScreen Menu Stream', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    final cafe = MockCoffeeData.mockCafes.first;

    await tester.pumpWidget(
      MaterialApp(
        home: OwnerMenuCrudScreen(
          cafeId: cafe.id,
          cafeName: cafe.name,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Add Menu Item
    await tester.tap(find.text('Add Menu Item'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Item Name'), 'Costa Rica Honey Process');
    await tester.enterText(find.widgetWithText(TextFormField, 'Price (BHD)'), '2.850');
    await tester.enterText(find.widgetWithText(TextFormField, 'Description'), 'Sweet honey process pour-over');
    await tester.enterText(find.widgetWithText(TextFormField, 'Bean Origin'), 'Costa Rica Tarrazu');
    await tester.enterText(find.widgetWithText(TextFormField, 'Tasting Notes (comma-separated)'), 'Honey, Red Apple');

    await tester.tap(find.text('Save Item'));
    await tester.pumpAndSettle();

    expect(find.text('Costa Rica Honey Process'), findsOneWidget);
    expect(find.text('2.850 BHD'), findsAtLeastNWidgets(1));

    // 2. Edit Menu Item
    final itemCard = find.ancestor(
      of: find.text('Costa Rica Honey Process'),
      matching: find.byType(Card),
    );
    final editButton = find.descendant(
      of: itemCard,
      matching: find.widgetWithText(TextButton, 'Edit'),
    );
    await tester.ensureVisible(editButton);
    await tester.pumpAndSettle();
    await tester.tap(editButton);
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Price (BHD)'), '3.100');
    await tester.tap(find.text('Save Item'));
    await tester.pumpAndSettle();

    expect(find.text('3.100 BHD'), findsAtLeastNWidgets(1));

    // 3. Delete Menu Item
    final deleteButton = find.descendant(
      of: itemCard,
      matching: find.widgetWithText(TextButton, 'Delete'),
    );
    await tester.ensureVisible(deleteButton);
    await tester.pumpAndSettle();
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextButton, 'Delete').last);
    await tester.pumpAndSettle();

    expect(find.text('Costa Rica Honey Process'), findsNothing);

    // 4. Verify live stream on CafeDetailsScreen
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        home: CafeDetailsScreen(cafe: cafe),
      ),
    );
    await tester.pumpAndSettle();

    const liveItem = CafeMenuItem(
      id: 'live_test_item',
      name: 'Live Panama Geisha',
      category: 'Pour-Over (V60)',
      priceBHD: 4.500,
      description: 'Floral single origin pour-over',
      beanOrigin: 'Panama Boquete',
      tastingNotes: ['Jasmine', 'Bergamot'],
      imageUrl: 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?w=600',
    );
    await CafeRepository().addMenuItem(cafe.id, liveItem);
    await tester.pumpAndSettle();

    expect(find.text('Live Panama Geisha'), findsOneWidget);
    await CafeRepository().deleteMenuItem(cafe.id, 'live_test_item');
    await tester.pumpAndSettle();
  });

  testWidgets('Seat Comfort & Seating Types: Comparison matrix + Table Booking + Profile/Owner cards', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    // 1. Comparison Matrix shows Seating & Comfort rows
    ComparisonService().setComparisonPair(['cafe_seef_01', 'cafe_adliya_02']);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(body: CafeComparisonScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Seating & Comfort'), findsOneWidget);
    expect(find.text('Comfort Style'), findsOneWidget);
    expect(find.text('Available Zones'), findsOneWidget);
    expect(find.text('Total Capacity'), findsOneWidget);
    expect(find.text('Plush Armchairs & Sofas'), findsOneWidget);

    // 2. Book Outdoor Patio zone at Roast Craft Coffee Roasters
    final cafe = MockCoffeeData.mockCafes.first;
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: AppTheme.lightTheme,
        home: TableBookingScreen(cafe: cafe),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Comfort: Plush Armchairs & Sofas'), findsOneWidget);
    expect(find.text('Outdoor Patio'), findsOneWidget);

    // Pick tomorrow's date so time slots are guaranteed in the future
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    await tester.tap(find.text('${tomorrow.day}').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('04:00 PM'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Outdoor Patio'));
    await tester.pumpAndSettle();

    final confirmBtn = find.widgetWithText(ElevatedButton, 'Confirm Reservation');
    await tester.ensureVisible(confirmBtn);
    await tester.tap(confirmBtn);
    await tester.pumpAndSettle();

    expect(find.text('Table Reserved!'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    // 3. Verify Outdoor Patio & event_seat icon render on CustomerProfileScreen
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: AppTheme.lightTheme,
        home: const Scaffold(body: CustomerProfileScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.event_seat_rounded), findsAtLeastNWidgets(1));
    expect(find.text('Outdoor Patio'), findsAtLeastNWidgets(1));

    // 4. Verify Outdoor Patio & event_seat icon render on OwnerPassesBookingsScreen
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: OwnerPassesBookingsScreen(
            cafeId: cafe.id,
            cafeName: cafe.name,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.event_seat_rounded), findsAtLeastNWidgets(1));
    expect(find.text('Outdoor Patio'), findsAtLeastNWidgets(1));
  });

  testWidgets('Audit Polish: BHD 3-decimal rounding, order walk-in revenue sync, and null lookup', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    // 1. Safe null lookup in MockCoffeeData
    expect(MockCoffeeData.getCafeById('non_existent_cafe_id'), isNull);
    expect(MockCoffeeData.getCafeById('cafe_seef_01'), isNotNull);

    // 2. Cart 3-decimal rounding (2.400 * 1.10 = 2.640 exact, not 2.6400000000000006)
    final orderService = OrderService();
    orderService.clearCart();
    final cafe = MockCoffeeData.mockCafes.first;
    const sampleItem = CafeMenuItem(
      id: 'audit_item_01',
      name: 'Audit Pour-Over',
      category: 'Pour-Over (V60)',
      priceBHD: 2.400,
      description: 'Test brew',
      beanOrigin: 'Ethiopia',
      tastingNotes: ['Floral'],
      imageUrl: '',
    );
    orderService.addToCart(cafe: cafe, item: sampleItem, size: 'Small', quantity: 1);

    expect(orderService.cartSubtotalBHD, 2.400);
    expect(orderService.cartVatBHD, 0.240);
    expect(orderService.cartTotalBHD, 2.640);

    // 3. Placing an order on a fresh branch updates FinancialAnalyticsScreen Walk-ins revenue
    await orderService.placeOrder(
      CafeOrder(
        id: 'ord_audit_01',
        cafeId: 'cafe_audit_new',
        cafeName: 'Audit Cafe',
        customerName: 'Salem Al-Haddad',
        customerPhone: '39123456',
        items: orderService.cartItems,
        totalAmountBHD: 2.6399999999999997,
        paymentMethod: 'Online Payment',
        createdAt: DateTime.now(),
      ),
    );
    expect(orderService.getLocalOrdersForCafe('cafe_audit_new').first.totalAmountBHD, 2.640);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const FinancialAnalyticsScreen(
          cafeId: 'cafe_audit_new',
          cafeName: 'Audit Cafe',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Walk-ins'), findsOneWidget);
    expect(find.text('2.640 BHD'), findsAtLeastNWidgets(2));
  });

  testWidgets('Role Switcher Visibility: visible for demo accounts, hidden for real users', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    // 1. Demo Customer (Salem) sees role switcher and can toggle to Demo Owner (Noor)
    await tester.pumpWidget(const RoastRadarApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Quick Login as Customer (Salem)'));
    await tester.pumpAndSettle();

    expect(AuthService().isDemoAccount, isTrue);
    expect(find.byIcon(Icons.swap_horiz_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.swap_horiz_rounded));
    await tester.pumpAndSettle();
    expect(AuthService().isDemoAccount, isTrue);
    expect(find.byIcon(Icons.swap_horiz_rounded), findsOneWidget);

    // 2. Real registered customer does NOT see role switcher
    await AuthService().register(
      const UserProfile(
        id: 'real_cust_01',
        name: 'Real Customer',
        email: 'real@coffee.bh',
        phone: '39000001',
        role: UserRole.customer,
        profileImageUrl: '',
      ),
      'strongPass123',
    );
    await tester.pumpAndSettle();

    expect(AuthService().isDemoAccount, isFalse);
    expect(find.byIcon(Icons.swap_horiz_rounded), findsNothing);

    // 3. Real registered cafe owner does NOT see role switcher
    await AuthService().register(
      const UserProfile(
        id: 'real_owner_01',
        name: 'Mohsen Ali',
        email: 'mohsen@668cafe.bh',
        phone: '39000002',
        role: UserRole.cafeOwner,
        profileImageUrl: '',
        managedCafeId: 'cafe_668_real',
        managedCafeName: '668 Cafe',
        managedNeighborhood: 'Seef',
      ),
      'strongPass123',
    );
    await tester.pumpAndSettle();

    expect(AuthService().isDemoAccount, isFalse);
    expect(find.byIcon(Icons.swap_horiz_rounded), findsNothing);
  });
}
