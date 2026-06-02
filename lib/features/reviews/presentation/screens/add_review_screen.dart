import 'package:barberpro/core/config/app_theme.dart';
import 'package:barberpro/data/models/booking_model.dart';
import 'package:barberpro/features/reviews/presentation/providers/reviews_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddReviewScreen extends ConsumerStatefulWidget {
  final BookingModel booking;
  const AddReviewScreen({super.key, required this.booking});

  @override
  ConsumerState<AddReviewScreen> createState() => _AddReviewScreenState();
}

class _AddReviewScreenState extends ConsumerState<AddReviewScreen> {
  double _rating = 4.0;
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    await ref.read(reviewSubmitProvider.notifier).submitReview(
      barberId: widget.booking.barberId,
      rating: _rating,
      comment: _commentController.text.trim(),
    );

    final state = ref.read(reviewSubmitProvider);
    if (state is! AsyncError && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final reviewState = ref.watch(reviewSubmitProvider);

    ref.listen<AsyncValue<void>>(reviewSubmitProvider, (_, state) {
      if (state is AsyncError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("common_error".tr())),
        );
      }
    });

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
        title: Text("addReview_title".tr(),
            style: const TextStyle(fontWeight: FontWeight.w700)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    gradient: AppColors.goldGradient,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.gold.withOpacity(0.3),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.rate_review_rounded,
                      color: Colors.black87, size: 34),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                widget.booking.barberShopName ?? widget.booking.barberName ?? "",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: isDark ? AppColors.darkText : AppColors.lightText,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                "addReview_title".tr(),
                style: TextStyle(
                  fontSize: 14,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              Center(
                child: RatingBar.builder(
                  initialRating: _rating,
                  minRating: 1,
                  direction: Axis.horizontal,
                  allowHalfRating: true,
                  itemCount: 5,
                  glow: false,
                  itemSize: 42,
                  itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                  itemBuilder: (context, _) =>
                      const Icon(Icons.star_rounded, color: AppColors.gold),
                  onRatingUpdate: (rating) => setState(() => _rating = rating),
                ),
              ),
              const SizedBox(height: 28),
              TextField(
                controller: _commentController,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: "addReview_commentHint".tr(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 28),
              GradientButton(
                text: "addReview_submit".tr(),
                icon: Icons.send_rounded,
                isLoading: reviewState.isLoading,
                onTap: reviewState.isLoading ? null : _submitReview,
              ),
            ],
          ),
        ),
      ),
    );
  }
}