import 'package:flutter/material.dart';
import 'cafe_comparison_screen.dart';

/// Legacy export wrapper forwarding to the interactive [CafeComparisonScreen].
class CustomerCompareScreen extends StatelessWidget {
  const CustomerCompareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const CafeComparisonScreen();
  }
}
