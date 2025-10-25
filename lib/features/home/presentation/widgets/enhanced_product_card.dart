import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/logger/app_logger.dart';

class EnhancedProductCard extends StatelessWidget {
  final dynamic product;
  final double? width;

  const EnhancedProductCard({
    super.key,
    required this.product,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = product.images != null && product.images.isNotEmpty
        ? product.images[0]
        : null;

    AppLogger.debug('🎨 ProductCard: ${product.name}');

    return GestureDetector(
      onTap: () {
        AppLogger.info('📦 Product: ${product.name} tapped');
        context.go('/product/${product.id}');
      },
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: AppColors.surface(context),
          borderRadius: AppSizing.borderRadiusMD,
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).colorScheme.shadow.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Section
            Expanded(
              child: Stack(
                children: [
                  // Product Image
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(AppSizing.radiusMD),
                      ),
                      child: imageUrl != null
                          ? CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: AppColors.grey100(context),
                          child: Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) {
                          AppLogger.error('🎨 ProductCard: Image failed', error);
                          return Container(
                            color: AppColors.grey100(context),
                            child: Center(
                              child: Icon(
                                CupertinoIcons.photo,
                                size: 48,
                                color: AppColors.grey400(context),
                              ),
                            ),
                          );
                        },
                      )
                          : Container(
                        color: AppColors.grey100(context),
                        child: Center(
                          child: Icon(
                            CupertinoIcons.photo,
                            size: 48,
                            color: AppColors.grey400(context),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Favorite Button
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface(context).withOpacity(0.9),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: const Icon(
                          CupertinoIcons.heart,
                          size: 20,
                        ),
                        color: AppColors.textPrimary(context),
                        onPressed: () {
                          AppLogger.info('💝 Wishlist: ${product.name}');
                          // TODO: Add to wishlist
                        },
                      ),
                    ),
                  ),

                  // NEW Badge
                  if (product.isNew)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: AppSizing.borderRadiusSM,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          'NEW',
                          style: AppTypography.labelSmall.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Product Info
            Padding(
              padding: AppSpacing.paddingMD,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Name
                  Text(
                    product.name,
                    style: AppTypography.titleSmall.copyWith(
                      fontFamily: AppTypography.bodyFont,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary(context),
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: AppSpacing.xs),

                  // Rating (if available)
                  if (product.rating > 0)
                    Row(
                      children: [
                        Icon(
                          CupertinoIcons.star_fill,
                          size: 14,
                          color: Colors.amber[700],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          product.rating.toStringAsFixed(1),
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.textSecondary(context),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '(${product.reviewCount})',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.textTertiary(context),
                          ),
                        ),
                      ],
                    ),
                  SizedBox(height: AppSpacing.sm),

                  // Price
                  Text(
                    'R ${product.price.toStringAsFixed(2)}',
                    style: AppTypography.titleMedium.copyWith(
                      fontFamily: AppTypography.bodyFont,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}