import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/cafe_branch.dart';
import '../../models/financial_and_review_models.dart';
import '../../services/auth_service.dart';
import '../../services/financial_and_review_service.dart';
import '../../widgets/animated_success_dialog.dart';

/// Opens an interactive modal bottom sheet allowing customers to rate all 4
/// specialty cafe attributes, attach photos, and submit a review.
void showWriteReviewModal(BuildContext context, CafeBranch cafe) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: isDark ? AppTheme.darkMocha : Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (ctx) {
      return _WriteReviewModalContent(cafe: cafe);
    },
  );
}

class _WriteReviewModalContent extends StatefulWidget {
  final CafeBranch cafe;

  const _WriteReviewModalContent({required this.cafe});

  @override
  State<_WriteReviewModalContent> createState() => _WriteReviewModalContentState();
}

class _WriteReviewModalContentState extends State<_WriteReviewModalContent> {
  final TextEditingController _commentController = TextEditingController();
  double _coffeeQuality = 5.0;
  double _wifiReliability = 5.0;
  double _studyVibe = 4.0;
  double _valueForMoney = 4.0;
  // Photos are opt-in: nothing is attached until the user explicitly taps one.
  final Set<String> _selectedPhotos = <String>{};

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  double get _computedOverall =>
      (_coffeeQuality + _wifiReliability + _studyVibe + _valueForMoney) / 4.0;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: 16 + bottomInset,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Write a Specialty Review',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.deepEspresso,
                          ),
                        ),
                        Text(
                          widget.cafe.name,
                          style: const TextStyle(fontSize: 12, color: AppTheme.primaryCaramel),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.creamOatMilk,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.warmBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star_rounded, color: AppTheme.starGold, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          _computedOverall.toStringAsFixed(1),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.deepEspresso,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 8),

              // 4 Individual Attribute Star Pickers
              _buildStarPickerRow(
                label: 'Coffee Quality',
                value: _coffeeQuality,
                onChanged: (v) => setState(() => _coffeeQuality = v),
              ),
              _buildStarPickerRow(
                label: 'Wi-Fi Reliability',
                value: _wifiReliability,
                onChanged: (v) => setState(() => _wifiReliability = v),
              ),
              _buildStarPickerRow(
                label: 'Study Vibe & Comfort',
                value: _studyVibe,
                onChanged: (v) => setState(() => _studyVibe = v),
              ),
              _buildStarPickerRow(
                label: 'Value for Money',
                value: _valueForMoney,
                onChanged: (v) => setState(() => _valueForMoney = v),
              ),

              const SizedBox(height: 12),

              // Review Comment Input
              TextField(
                controller: _commentController,
                maxLines: 3,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Share your experience',
                  hintText: 'How was the pour-over, seating outlets, and study atmosphere?',
                ),
              ),
              const SizedBox(height: 14),

              // Photo Preset Selector
              const Text(
                'Attach Drink & Workspace Photos',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.deepEspresso),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: FinancialAndReviewService.reviewPhotoPresets.map((preset) {
                  final url = preset['url']!;
                  final isSelected = _selectedPhotos.contains(url);
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          _selectedPhotos.remove(url);
                        } else {
                          _selectedPhotos.add(url);
                        }
                      });
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected ? AppTheme.primaryCaramel : AppTheme.warmBorder,
                              width: isSelected ? 2.5 : 1,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.network(url, fit: BoxFit.cover),
                              if (isSelected)
                                Container(
                                  color: AppTheme.primaryCaramel.withValues(alpha: 0.35),
                                  child: const Center(
                                    child: Icon(Icons.check_circle, color: Colors.white, size: 22),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          preset['title']!,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? AppTheme.primaryCaramel : AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),

              // Submit Button
              ElevatedButton.icon(
                icon: const Icon(Icons.rate_review_rounded, size: 18),
                label: const Text('Submit Review'),
                onPressed: _commentController.text.trim().isEmpty ? null : _submitReview,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStarPickerRow({
    required String label,
    required double value,
    required ValueChanged<double> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.darkRoast),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(5, (index) {
              final starValue = (index + 1).toDouble();
              final isFilled = starValue <= value;
              return IconButton(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                constraints: const BoxConstraints(),
                icon: Icon(
                  isFilled ? Icons.star_rounded : Icons.star_border_rounded,
                  color: AppTheme.starGold,
                  size: 24,
                ),
                onPressed: () => onChanged(starValue),
              );
            }),
          ),
        ],
      ),
    );
  }

  void _submitReview() {
    final user = AuthService().currentUser;
    final commentText = _commentController.text.trim();
    if (commentText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please write a short comment before submitting.'),
          backgroundColor: AppTheme.alertRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final newReview = CafeReview(
      id: 'rev_${DateTime.now().millisecondsSinceEpoch}',
      cafeId: widget.cafe.id,
      customerName: user?.name ?? 'Anonymous Explorer',
      customerAvatar: user?.profileImageUrl.isNotEmpty == true
          ? user!.profileImageUrl
          : '',
      date: DateTime.now(),
      overallRating: double.parse(_computedOverall.toStringAsFixed(1)),
      coffeeQualityRating: _coffeeQuality,
      wifiRating: _wifiReliability,
      studyVibeRating: _studyVibe,
      valueForMoneyRating: _valueForMoney,
      comment: commentText,
      photoUrls: _selectedPhotos.toList(),
    );

    FinancialAndReviewService().addReview(newReview);
    final rootContext = context;
    Navigator.pop(context);

    showAnimatedSuccessDialog(
      rootContext,
      title: 'Review Published!',
      message: 'Thanks for sharing your experience at ${widget.cafe.name}. Ratings updated!',
      autoDismiss: true,
    );
  }
}
