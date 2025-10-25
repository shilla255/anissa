import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/logger/app_logger.dart';
import 'enhanced_product_card.dart';
// Note: You might need to add `carousel_slider: ^4.2.1` to your pubspec.yaml
// import 'package:carousel_slider/carousel_slider.dart'; // Using Timer+ScrollController instead

class FeaturedProductsSection extends StatefulWidget {
  final List products;

  const FeaturedProductsSection({
    super.key,
    required this.products,
  });

  @override
  State<FeaturedProductsSection> createState() =>
      _FeaturedProductsSectionState();
}

class _FeaturedProductsSectionState extends State<FeaturedProductsSection> {
  late final ScrollController _scrollController;
  Timer? _timer;
  bool _isDisposed = false;

  // Define card width and spacing
  final double _cardWidth = 180.0;
  final double _spacing = AppSpacing.md;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _startAutoScroll();
  }

  void _startAutoScroll() {
    if (widget.products.isEmpty || _isDisposed) return;

    _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!_scrollController.hasClients || _isDisposed) {
        timer.cancel();
        return;
      }

      double maxScroll = _scrollController.position.maxScrollExtent;
      double currentScroll = _scrollController.offset;
      double targetScroll = currentScroll + _cardWidth + _spacing;

      if (targetScroll > maxScroll) {
        // If near the end, animate to start
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
        );
      } else {
        // Animate to the next card
        _scrollController.animateTo(
          targetScroll,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _isDisposed = true;
    _timer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.products.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Padding(
          padding: AppSpacing.paddingH_MD,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'FEATURED',
                    style: AppTypography.titleLarge.copyWith(
                      fontFamily: AppTypography.headingFont,
                      letterSpacing: 1.0, // Reduced from 1.5
                      fontWeight: FontWeight.w700, // Reduced from w900
                      color: AppColors.textPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Our top picks for you',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary(context),
                    ),
                  ),
                ],
              ),
              // View All Button
              TextButton(
                onPressed: () {
                  AppLogger.info('👁️ View All pressed');
                  context.go('/products');
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View All',
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 14,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.md),

        // Horizontal Product List
        SizedBox(
          height: 320,
          child: ListView.separated(
            controller: _scrollController, // Added controller
            scrollDirection: Axis.horizontal,
            padding: AppSpacing.paddingH_MD,
            itemCount:
            widget.products.length > 8 ? 8 : widget.products.length,
            separatorBuilder: (_, __) => SizedBox(width: _spacing),
            itemBuilder: (context, index) {
              return SizedBox(
                width: _cardWidth,
                child: EnhancedProductCard(product: widget.products[index]),
              );
            },
          ),
        ),
        SizedBox(height: AppSpacing.lg), // Reduced section gap
      ],
    );
  }
}
