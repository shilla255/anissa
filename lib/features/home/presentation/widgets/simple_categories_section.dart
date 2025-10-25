import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/logger/app_logger.dart';

class SimpleCategoriesSection extends StatelessWidget {
  final List categories;

  const SimpleCategoriesSection({
    super.key,
    required this.categories,
  });

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title
        Padding(
          padding: AppSpacing.paddingH_MD,
          child: Text(
            'SHOP BY CATEGORY',
            style: AppTypography.titleLarge.copyWith(
              fontFamily: AppTypography.headingFont,
              letterSpacing: 1.0, // Reduced from 1.5
              fontWeight: FontWeight.w700, // Reduced from w900
              color: AppColors.textPrimary(context),
            ),
          ),
        ),
        SizedBox(height: AppSpacing.md),

        // Categories Chips - Simple & Elegant
        SizedBox(
          height: 50,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: AppSpacing.paddingH_MD,
            itemCount: categories.length,
            separatorBuilder: (_, __) => SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) {
              final category = categories[index];
              return _CategoryChip(
                name: category.name,
                onTap: () {
                  AppLogger.info('🛍️ Category: ${category.name} tapped');
                  context.go('/products?category=${category.name}');
                },
              );
            },
          ),
        ),
        SizedBox(height: AppSpacing.lg), // Reduced section gap
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String name;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.name,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface(context),
          border: Border.all(
            color: AppColors.border(context),
            width: 1.5,
          ),
          borderRadius: AppSizing.borderRadiusMD,
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).colorScheme.shadow.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            name.toUpperCase(),
            style: AppTypography.labelLarge.copyWith(
              fontFamily: AppTypography.bodyFont,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary(context),
            ),
          ),
        ),
      ),
    );
  }
}
