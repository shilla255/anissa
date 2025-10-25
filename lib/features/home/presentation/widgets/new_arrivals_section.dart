import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_typography.dart';
import 'enhanced_product_card.dart';

class NewArrivalsSection extends StatelessWidget {
  final List products;

  const NewArrivalsSection({
    super.key,
    required this.products,
  });

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Padding(
          padding: AppSpacing.paddingH_MD,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'NEW ARRIVALS',
                style: AppTypography.titleLarge.copyWith(
                  fontFamily: AppTypography.headingFont,
                  letterSpacing: 1.0, // Reduced from 1.5
                  fontWeight: FontWeight.w700, // Reduced from w900
                  color: AppColors.textPrimary(context),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Fresh styles, just for you',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary(context),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.md),

        // Product Grid
        Padding(
          padding: AppSpacing.paddingH_MD,
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.65,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: products.length > 6 ? 6 : products.length,
            itemBuilder: (context, index) {
              return EnhancedProductCard(product: products[index]);
            },
          ),
        ),
        SizedBox(height: AppSpacing.lg), // Reduced section gap
      ],
    );
  }
}
