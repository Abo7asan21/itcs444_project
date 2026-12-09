import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:itcs444_project/core/theme/app_theme.dart';
import 'package:itcs444_project/screens/customer/cafe_comparison_screen.dart';
import 'package:itcs444_project/screens/customer/customer_profile_screen.dart';

Widget _app(Widget home, {required bool dark}) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    darkTheme: AppTheme.darkTheme,
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    home: Scaffold(body: home),
  );
}

void main() {
  setUp(() {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first.physicalSize = const Size(1400, 2400);
    binding.platformDispatcher.views.first.devicePixelRatio = 1.0;
  });

  tearDown(() {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first.resetPhysicalSize();
    binding.platformDispatcher.views.first.resetDevicePixelRatio();
  });

  testWidgets('profile text follows Midnight Espresso and light mode', (tester) async {
    await tester.pumpWidget(_app(const CustomerProfileScreen(), dark: true));
    await tester.pump();

    Text section(String label) => tester.widget<Text>(find.text(label));

    expect(section('Personal Information').style?.color, AppTheme.creamOatMilk);
    expect(section('Coffee Taster Preferences').style?.color, AppTheme.creamOatMilk);
    expect(section('Favorite Specialty Drinks').style?.color, AppTheme.creamOatMilk);
    expect(section('My Table Reservations').style?.color, AppTheme.creamOatMilk);
    expect(
      section('Used to calculate taste match scores with Bahrain roasteries.').style?.color,
      Colors.white60,
    );

    final darkRoast = tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Dark Roast'));
    expect(darkRoast.backgroundColor, const Color(0xFF261B14));
    expect(darkRoast.labelStyle?.color, const Color(0xFFF9F6F0));
    expect(darkRoast.side?.color, Colors.white24);

    expect(section('MY COFFEE PASSES & WALLET').style?.color, AppTheme.creamOatMilk);
    expect(section('MY ORDERS & LIVE TRACKER').style?.color, AppTheme.creamOatMilk);

    await tester.pumpWidget(_app(const CustomerProfileScreen(), dark: false));
    await tester.pumpAndSettle();

    expect(section('Personal Information').style?.color, AppTheme.deepEspresso);
    expect(section('Coffee Taster Preferences').style?.color, AppTheme.deepEspresso);
    expect(
      section('Used to calculate taste match scores with Bahrain roasteries.').style?.color,
      AppTheme.textMuted,
    );

    final lightRoast = tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Dark Roast'));
    expect(lightRoast.backgroundColor, const Color(0xFFF5EFEA));
    expect(lightRoast.labelStyle?.color, const Color(0xFF2B1704));
    expect(lightRoast.side?.color, Colors.black12);
    expect(section('MY COFFEE PASSES & WALLET').style?.color, AppTheme.deepEspresso);
  });

  testWidgets('comparison sheets and category headers follow the theme', (tester) async {
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exceptionAsString().contains('HTTP request failed')) return;
      previousOnError?.call(details);
    };
    addTearDown(() => FlutterError.onError = previousOnError);

    await tester.pumpWidget(_app(const CafeComparisonScreen(), dark: true));
    await tester.pump();

    expect(
      tester.widget<Text>(find.text('Work & Study Environment')).style?.color,
      AppTheme.amberCaramel,
    );
    expect(
      tester.widget<Text>(find.text('Seating & Comfort')).style?.color,
      AppTheme.amberCaramel,
    );

    await tester.tap(find.text('Add Cafe'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<BottomSheet>(find.byType(BottomSheet)).backgroundColor,
      AppTheme.darkMocha,
    );
    expect(
      tester.widget<Text>(find.text('Add Cafe to Compare')).style?.color,
      AppTheme.creamOatMilk,
    );

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    await tester.tap(find.text('My Saved Lists'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<BottomSheet>(find.byType(BottomSheet)).backgroundColor,
      AppTheme.darkMocha,
    );
    expect(
      tester.widget<Text>(find.textContaining('My Saved Lists (')).style?.color,
      AppTheme.creamOatMilk,
    );

    await tester.tap(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byIcon(Icons.close),
      ),
    );
    await tester.pumpAndSettle();

    await tester.pumpWidget(_app(const CafeComparisonScreen(), dark: false));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.text('Work & Study Environment')).style?.color,
      AppTheme.deepEspresso,
    );

    await tester.tap(find.text('Add Cafe'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<BottomSheet>(find.byType(BottomSheet)).backgroundColor,
      Colors.white,
    );
    expect(
      tester.widget<Text>(find.text('Add Cafe to Compare')).style?.color,
      AppTheme.deepEspresso,
    );
  });
}
