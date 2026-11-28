import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/cafe_branch.dart';
import '../../models/financial_and_review_models.dart';
import '../../services/financial_and_review_service.dart';
import 'write_review_modal.dart';

class CafeReviewsScreen extends StatelessWidget {
  final CafeBranch cafe;

  const CafeReviewsScreen({
    super.key,
    required this.cafe,
  });

  @override
  Widget build(BuildContext context) {
    final service = FinancialAndReviewService();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('${cafe.name} Reviews'),
        actions: [
          IconButton(
            tooltip: 'Write a Review',
            icon: const Icon(Icons.rate_review_outlined, color: AppTheme.primaryCaramel),
            onPressed: () => showWriteReviewModal(context, cafe),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primaryCaramel,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.edit_rounded),
        label: const Text('Write a Review'),
        onPressed: () => showWriteReviewModal(context, cafe),
      ),
      body: ListenableBuilder(
        listenable: service,
        builder: (context, _) {
          return StreamBuilder<List<CafeReview>>(
            stream: service.streamReviewsForCafe(cafe.id),
            initialData: service.getReviewsForCafe(cafe.id),
            builder: (context, snapshot) {
              final reviews = snapshot.data ?? const <CafeReview>[];
              final summary = FinancialAndReviewService.computeRatingSummary(cafe.id, reviews);

          return SingleChildScrollView(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 96),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Hero Cafe Banner Image
                Hero(
                  tag: 'cafe_image_${cafe.id}',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.network(
                        cafe.primaryImageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, error, stack) => Container(
                          color: AppTheme.accentFroth,
                          child: const Center(
                            child: Icon(Icons.coffee, size: 40, color: AppTheme.primaryCaramel),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 1. Overall & 4-Attribute Rating Header
                _buildAttributeHeaderCard(summary),
                const SizedBox(height: 20),

                // 2. Reviews Feed Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Explorer Reviews & Photos',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.deepEspresso,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${reviews.length} Review${reviews.length == 1 ? '' : 's'}',
                      style: const TextStyle(
                        color: AppTheme.primaryCaramel,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (reviews.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.warmBorder),
                    ),
                    child: const Column(
                      children: [
                        Icon(Icons.rate_review_outlined, size: 42, color: AppTheme.textMuted),
                        SizedBox(height: 8),
                        Text(
                          'No detailed reviews yet',
                          style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.deepEspresso),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Be the first Coffee Explorer to rate the brew, Wi-Fi, and study vibe!',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                        ),
                      ],
                    ),
                  )
                else
                  for (final review in reviews) ...[
                    _buildReviewCard(review),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          );
            },
          );
        },
      ),
    );
  }

  Widget _buildAttributeHeaderCard(CafeRatingSummary summary) {
    return Card(
      elevation: 1.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppTheme.warmBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Large overall badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.deepEspresso,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star_rounded, color: AppTheme.starGold, size: 22),
                          const SizedBox(width: 4),
                          Text(
                            summary.overall.toStringAsFixed(1),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const Text(
                        'out of 5.0',
                        style: TextStyle(color: Colors.white70, fontSize: 10),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cafe.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: AppTheme.deepEspresso,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${cafe.neighborhood} • Based on ${summary.reviewCount} verified reviews',
                        style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 14),

            // 4 Attribute Progress Bars
            _buildAttributeBar('Coffee Quality', summary.coffeeQuality),
            const SizedBox(height: 10),
            _buildAttributeBar('Wi-Fi Reliability', summary.wifiReliability),
            const SizedBox(height: 10),
            _buildAttributeBar('Study Vibe & Comfort', summary.studyVibe),
            const SizedBox(height: 10),
            _buildAttributeBar('Value for Money', summary.valueForMoney),
          ],
        ),
      ),
    );
  }

  Widget _buildAttributeBar(String label, double score) {
    final percentage = ((score / 5.0) * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.darkRoast),
              ),
            ),
            Text(
              '${score.toStringAsFixed(1)} ★ ($percentage%)',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryCaramel,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: (score / 5.0).clamp(0.0, 1.0),
            minHeight: 7,
            backgroundColor: AppTheme.creamOatMilk,
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryCaramel),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewCard(CafeReview review) {
    return Card(
      elevation: 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppTheme.warmBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Author & Overall Star Badge
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundImage: NetworkImage(review.customerAvatar),
                  backgroundColor: AppTheme.accentFroth,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.customerName,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      Text(
                        review.formattedDate,
                        style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.creamOatMilk,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.warmBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star_rounded, color: AppTheme.starGold, size: 15),
                      const SizedBox(width: 3),
                      Text(
                        review.overallRating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: AppTheme.deepEspresso,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Attribute Mini-Pills
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _buildMiniScore('Coffee', review.coffeeQualityRating),
                _buildMiniScore('Wi-Fi', review.wifiRating),
                _buildMiniScore('Vibe', review.studyVibeRating),
                _buildMiniScore('Value', review.valueForMoneyRating),
              ],
            ),
            const SizedBox(height: 10),

            Text(
              review.comment,
              style: const TextStyle(fontSize: 13, color: AppTheme.darkRoast, height: 1.35),
            ),

            // Uploaded Photos Row
            if (review.photoUrls.isNotEmpty) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 82,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: review.photoUrls.length,
                  separatorBuilder: (_, index) => const SizedBox(width: 8),
                  itemBuilder: (ctx, index) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        review.photoUrls[index],
                        width: 100,
                        height: 82,
                        fit: BoxFit.cover,
                        errorBuilder: (_, error, stack) => Container(
                          width: 100,
                          height: 82,
                          color: AppTheme.accentFroth,
                          child: const Icon(Icons.coffee, color: AppTheme.primaryCaramel),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMiniScore(String label, double score) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppTheme.creamOatMilk,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$label ${score.toStringAsFixed(1)}★',
        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppTheme.deepEspresso),
      ),
    );
  }
}
