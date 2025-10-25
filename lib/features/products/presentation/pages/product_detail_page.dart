import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/utils/logger/app_logger.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/routes/route_names.dart'; // <-- ADDED IMPORT
import '../../data/repositories/product_repository.dart';
import '../bloc/product_detail_bloc.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';


class ProductDetailPage extends StatelessWidget {
  final String productId;

  const ProductDetailPage({
    super.key,
    required this.productId,
  });

  @override
  Widget build(BuildContext context) {
    AppLogger.info('📦 ProductDetail: Building for productId: $productId');
    return BlocProvider(
      create: (context) {
        AppLogger.info('📦 ProductDetail: Creating ProductDetailBloc');
        return ProductDetailBloc(repository: ProductsRepository())
          ..add(LoadProductDetail(productId));
      },
      child: const _ProductDetailContent(),
    );
  }
}

class _ProductDetailContent extends StatelessWidget {
  const _ProductDetailContent();

  // This function is correct. It handles both popping and deep-link fallbacks.
  void _handleBackButton(BuildContext context) {
    if (context.canPop()) {
      AppLogger.debug('📦 ProductDetail: Popping navigation');
      context.pop();
    } else {
      AppLogger.debug('📦 ProductDetail: No history, going to home');
      // --- NAVIGATION FIX ---
      context.go(RouteNames.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    // -------------------------------------------------
    // THE FIX: Wrap the Scaffold in its own PopScope
    // -------------------------------------------------
    return PopScope(
      canPop: false, // We will handle the pop manually
      onPopInvoked: (didPop) async {
        if (didPop) {
          return; // Avoid loop if pop already happened
        }
        AppLogger.debug('📱 ProductDetail: Phone back button pressed.');
        _handleBackButton(context); // Call the *same* logic as the app bar icon
      },
      child: Scaffold(
        body: BlocBuilder<ProductDetailBloc, ProductDetailState>(
          builder: (context, state) {
            AppLogger.info('📦 ProductDetail: State changed to ${state.runtimeType}');

            if (state is ProductDetailLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is ProductDetailError) {
              AppLogger.error('📦 ProductDetail: Error state', state.message);
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // --- ICON FIX ---
                    const Icon(CupertinoIcons.exclamationmark_triangle, size: 48, color: AppColors.error),
                    SizedBox(height: AppSpacing.md),
                    Text(state.message),
                    SizedBox(height: AppSpacing.md),
                    ElevatedButton(
                      onPressed: () {
                        AppLogger.info('📦 ProductDetail: Go Back from error pressed');
                        _handleBackButton(context); // Use helper
                      },
                      child: const Text('Go Back'),
                    ),
                  ],
                ),
              );
            }

            if (state is ProductDetailLoaded) {
              final product = state.product;
              AppLogger.info('📦 ProductDetail: Loaded product ${product.name}');

              return CustomScrollView(
                slivers: [
                  // App Bar with Back Button
                  SliverAppBar(
                    pinned: true,
                    backgroundColor: AppColors.surface(context), // FIXED: Theme-aware
                    elevation: 0,
                    leading: IconButton(
                      // --- ICON FIX ---
                      icon: Icon(CupertinoIcons.back, color: AppColors.textPrimary(context)), // FIXED: Theme-aware
                      onPressed: () {
                        AppLogger.info('📦 ProductDetail: App bar back icon pressed');
                        _handleBackButton(context); // This already works
                      },
                    ),
                    actions: [
                      IconButton(
                        // --- ICON FIX ---
                        icon: Icon(CupertinoIcons.heart, color: AppColors.textPrimary(context)), // FIXED: Theme-aware
                        onPressed: () {
                          AppLogger.info('📦 ProductDetail: Favorite button pressed');
                        },
                      ),
                      IconButton(
                        // --- ICON FIX ---
                        icon: Icon(CupertinoIcons.share, color: AppColors.textPrimary(context)), // FIXED: Theme-aware
                        onPressed: () {
                          AppLogger.info('📦 ProductDetail: Share button pressed');
                        },
                      ),
                    ],
                  ),

                  // Content
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Image Carousel
                        _ImageCarousel(images: product.images),

                        Padding(
                          padding: AppSpacing.paddingH_MD,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: AppSpacing.lg),

                              // Product Name
                              Text(
                                product.name,
                                style: Theme.of(context).textTheme.headlineSmall, // FIXED: Theme-aware
                              ),

                              SizedBox(height: AppSpacing.sm),

                              // Price
                              Text(
                                'R ${product.price.toStringAsFixed(2)}',
                                style: AppTypography.priceTag.copyWith(fontSize: 28),
                              ),

                              SizedBox(height: AppSpacing.xs),

                              // Rating & Reviews
                              _RatingSection(
                                rating: product.rating,
                                reviewCount: product.reviewCount,
                              ),

                              SizedBox(height: AppSpacing.lg),

                              // Stock Status
                              _StockStatus(
                                inStock: product.inStock,
                                quantity: product.stockQuantity,
                              ),

                              SizedBox(height: AppSpacing.lg),

                              // Size Selector
                              _SizeSelector(
                                sizes: product.sizes,
                                selectedSize: state.selectedSize,
                              ),

                              SizedBox(height: AppSpacing.lg),

                              // Color Selector
                              _ColorSelector(
                                colors: product.colors,
                                selectedColor: state.selectedColor,
                              ),

                              SizedBox(height: AppSpacing.lg),

                              // Description
                              Text(
                                'Description',
                                style: Theme.of(context).textTheme.titleMedium, // FIXED: Theme-aware
                              ),
                              SizedBox(height: AppSpacing.sm),
                              Text(
                                product.description,
                                style: AppTypography.bodyMedium.copyWith(
                                  color: AppColors.textSecondary(context), // FIXED: Theme-aware
                                  height: 1.6,
                                ),
                              ),

                              SizedBox(height: AppSpacing.lg),

                              // Material
                              if (product.material != null) ...[
                                _InfoRow(
                                  label: 'Material',
                                  value: product.material!,
                                ),
                                SizedBox(height: AppSpacing.sm),
                              ],

                              // Care Instructions
                              if (product.careInstructions != null) ...[
                                _InfoRow(
                                  label: 'Care',
                                  value: product.careInstructions!,
                                ),
                                SizedBox(height: AppSpacing.sm),
                              ],

                              SizedBox(height: AppSpacing.xxl),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }

            return const SizedBox();
          },
        ),
        bottomNavigationBar: BlocBuilder<ProductDetailBloc, ProductDetailState>(
          builder: (context, state) {
            if (state is ProductDetailLoaded) {
              return _BottomBar(
                product: state.product,
                selectedSize: state.selectedSize,
                selectedColor: state.selectedColor,
              );
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }
}

// Image Carousel
class _ImageCarousel extends StatelessWidget {
  final List<String> images;

  const _ImageCarousel({required this.images});

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) {
      AppLogger.warning('📦 ProductDetail: No images provided for carousel');
      return Container(
        height: 400,
        width: double.infinity,
        color: AppColors.surfaceVariant(context),
        child: Center(
          child: Icon(
            CupertinoIcons.photo,
            size: 120,
            color: AppColors.textTertiary(context),
          ),
        ),
      );
    }

    return CarouselSlider.builder(
      itemCount: images.length,
      itemBuilder: (context, index, realIndex) {
        final imageUrl = images[index];
        AppLogger.debug('📦 ProductDetail: Loading carousel image: $imageUrl');

        return Container(
          width: double.infinity,
          color: AppColors.surfaceVariant(context), // FIXED: Theme-aware
          child: CachedNetworkImage(
            imageUrl: imageUrl,
            fit: BoxFit.contain, // Use 'contain' to show the whole item
            placeholder: (context, url) => Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.primary,
                ),
              ),
            ),
            errorWidget: (context, url, error) {
              AppLogger.error(
                '📦 ProductDetail: Failed to load carousel image',
                error,
              );
              return Center(
                child: Icon(
                  CupertinoIcons.photo,
                  size: 120,
                  color: AppColors.textTertiary(context),
                ),
              );
            },
          ),
        );
      },
      options: CarouselOptions(
        height: 400,
        viewportFraction: 1.0,
        enableInfiniteScroll: images.length > 1,
        autoPlay: images.length > 1,
        autoPlayInterval: const Duration(seconds: 4),
      ),
    );
  }
}

// Rating Section
class _RatingSection extends StatelessWidget {
  final double rating;
  final int reviewCount;

  const _RatingSection({
    required this.rating,
    required this.reviewCount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // --- ICON FIX ---
        Icon(CupertinoIcons.star_fill, size: 20, color: AppColors.warning),
        SizedBox(width: AppSpacing.xs),
        Text(
          rating.toStringAsFixed(1),
          style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w600),
        ),
        SizedBox(width: AppSpacing.xs),
        Text(
          '($reviewCount reviews)',
          style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary(context)), // FIXED: Theme-aware
        ),
      ],
    );
  }
}

// Stock Status
class _StockStatus extends StatelessWidget {
  final bool inStock;
  final int quantity;

  const _StockStatus({
    required this.inStock,
    required this.quantity,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        // --- OPACITY FIX ---
        color: inStock ? AppColors.success.withAlpha((255 * 0.1).round()) : AppColors.error.withAlpha((255 * 0.1).round()),
        borderRadius: AppSizing.borderRadiusSM,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            // --- ICON FIX ---
            inStock ? CupertinoIcons.check_mark_circled_solid : CupertinoIcons.xmark_circle_fill,
            size: 16,
            color: inStock ? AppColors.success : AppColors.error,
          ),
          SizedBox(width: AppSpacing.xs),
          Text(
            inStock ? 'In Stock ($quantity available)' : 'Out of Stock',
            style: AppTypography.labelMedium.copyWith(
              color: inStock ? AppColors.success : AppColors.error,
            ),
          ),
        ],
      ),
    );
  }
}

// Size Selector
class _SizeSelector extends StatelessWidget {
  final List<String> sizes;
  final String? selectedSize;

  const _SizeSelector({
    required this.sizes,
    required this.selectedSize,
  });

  @override
  Widget build(BuildContext context) {
    if (sizes.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Size', style: Theme.of(context).textTheme.titleMedium), // FIXED: Theme-aware
        SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: sizes.map((size) {
            final isSelected = size == selectedSize;
            return GestureDetector(
              onTap: () {
                AppLogger.info('📦 ProductDetail: Size selected: $size');
                context.read<ProductDetailBloc>().add(SelectSize(size));
              },
              child: Container(
                width: 60,
                height: 40,
                decoration: BoxDecoration(
                  color: isSelected ? Theme.of(context).colorScheme.onSurface : AppColors.surface(context), // FIXED: Theme-aware
                  border: Border.all(
                    color: isSelected ? Theme.of(context).colorScheme.onSurface : AppColors.border(context), // FIXED: Theme-aware
                    width: 1.5,
                  ),
                  borderRadius: AppSizing.borderRadiusSM,
                ),
                child: Center(
                  child: Text(
                    size,
                    style: AppTypography.labelLarge.copyWith(
                      color: isSelected ? Theme.of(context).colorScheme.surface : AppColors.textPrimary(context), // FIXED: Theme-aware
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// Color Selector
class _ColorSelector extends StatelessWidget {
  final List<String> colors;
  final String? selectedColor;

  const _ColorSelector({
    required this.colors,
    required this.selectedColor,
  });

  @override
  Widget build(BuildContext context) {
    if (colors.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Color', style: Theme.of(context).textTheme.titleMedium), // FIXED: Theme-aware
        SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: colors.map((color) {
            final isSelected = color == selectedColor;
            return GestureDetector(
              onTap: () {
                AppLogger.info('📦 ProductDetail: Color selected: $color');
                context.read<ProductDetailBloc>().add(SelectColor(color));
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? Theme.of(context).colorScheme.onSurface : AppColors.surface(context), // FIXED: Theme-aware
                  border: Border.all(
                    color: isSelected ? Theme.of(context).colorScheme.onSurface : AppColors.border(context), // FIXED: Theme-aware
                    width: 1.5,
                  ),
                  borderRadius: AppSizing.borderRadiusFull,
                ),
                child: Text(
                  color,
                  style: AppTypography.labelMedium.copyWith(
                    color: isSelected ? Theme.of(context).colorScheme.surface : AppColors.textPrimary(context), // FIXED: Theme-aware
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// Info Row
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary(context), // FIXED: Theme-aware
            ),
          ),
        ),
      ],
    );
  }
}

// Bottom Bar
class _BottomBar extends StatelessWidget {
  final dynamic product;
  final String? selectedSize;
  final String? selectedColor;

  const _BottomBar({
    required this.product,
    required this.selectedSize,
    required this.selectedColor,
  });

  @override
  Widget build(BuildContext context) {
    final bool canAddToCart = product.inStock && selectedSize != null && selectedColor != null;
    String buttonText = 'ADD TO CART';
    if (!product.inStock) {
      buttonText = 'OUT OF STOCK';
    } else if (selectedSize == null) {
      buttonText = 'SELECT A SIZE';
    } else if (selectedColor == null) {
      buttonText = 'SELECT A COLOR';
    }

    return Container(
      padding: AppSpacing.paddingMD,
      decoration: BoxDecoration(
        color: AppColors.surface(context), // FIXED: Theme-aware
        boxShadow: [
          BoxShadow(
            // --- OPACITY FIX ---
            color: Theme.of(context).colorScheme.onSurface.withAlpha((255 * 0.05).round()), // FIXED: Theme-aware
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: canAddToCart
                    ? () {
                  AppLogger.info('📦 ProductDetail: Add to cart tapped for ${product.name}');
                  context.read<CartBloc>().add(AddToCart(product.id));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${product.name} added to cart'),
                      duration: const Duration(seconds: 2),
                      action: SnackBarAction(
                        label: 'VIEW CART',
                        onPressed: () {
                          AppLogger.info('📦 ProductDetail: View Cart from snackbar');
                          context.go('/cart');
                        },
                      ),
                    ),
                  );
                }
                    : null,
                child: Text(buttonText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
