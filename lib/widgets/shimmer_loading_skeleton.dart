import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// Pulsating shimmer loading skeleton for cafe cards on the Explore feed.
class ShimmerCafeListSkeleton extends StatefulWidget {
  final int itemCount;

  const ShimmerCafeListSkeleton({
    super.key,
    this.itemCount = 2,
  });

  @override
  State<ShimmerCafeListSkeleton> createState() => _ShimmerCafeListSkeletonState();
}

class _ShimmerCafeListSkeletonState extends State<ShimmerCafeListSkeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);
    _opacityAnim = Tween<double>(begin: 0.35, end: 0.85).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? const Color(0xFF2D1F17) : AppTheme.warmBorder;

    return AnimatedBuilder(
      animation: _opacityAnim,
      builder: (context, _) {
        final color = baseColor.withValues(alpha: _opacityAnim.value);

        return Column(
          children: List.generate(widget.itemCount, (index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image placeholder
                    AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Container(color: color),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title bar
                          Container(
                            height: 18,
                            width: 190,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Subtitle bar
                          Container(
                            height: 12,
                            width: 130,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 14),
                          // Metric pills row
                          Row(
                            children: List.generate(4, (_) {
                              return Expanded(
                                child: Container(
                                  height: 44,
                                  margin: const EdgeInsets.symmetric(horizontal: 4),
                                  decoration: BoxDecoration(
                                    color: color,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
