import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_typography.dart';
import '../../data/repositories/product_repository.dart';
import '../bloc/products_bloc.dart';

import 'package:flutter/cupertino.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/utils/logger/app_logger.dart';

// --- ADDED IMPORT ---
import '../../../../core/routes/route_names.dart';
// --------------------


class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    AppLogger.info('🛍️ ProductsPage: Building');
    return BlocProvider(
      create: (context) {
        AppLogger.info('🛍️ ProductsPage: Creating ProductsBloc');
        return ProductsBloc(repository: ProductsRepository())
          ..add(LoadProducts());
      },
      child: const _ProductsPageContent(),
    );
  }
}

class _ProductsPageContent extends StatefulWidget {
  const _ProductsPageContent();

  @override
  State<_ProductsPageContent> createState() => _ProductsPageContentState();
}

class _ProductsPageContentState extends State<_ProductsPageContent> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
        AppLogger.debug('📱 ProductsPage: Phone back button pressed.');
        // Manually navigate to home
        context.go(RouteNames.home);
      },
      child: Scaffold(
        body: BlocBuilder<ProductsBloc, ProductsState>(
          builder: (context, state) {
            AppLogger.info('🛍️ ProductsPage: State changed to ${state.runtimeType}');

            if (state is ProductsLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is ProductsError) {
              AppLogger.error('🛍️ ProductsPage: Error state', state.message);
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // --- ICON FIX ---
                    const Icon(CupertinoIcons.exclamationmark_triangle, size: 48, color: AppColors.error),
                    SizedBox(height: AppSpacing.md),
                    Text('Error: ${state.message}'),
                    SizedBox(height: AppSpacing.md),
                    ElevatedButton(
                      onPressed: () {
                        AppLogger.info('🛍️ ProductsPage: Retry button pressed');
                        context.read<ProductsBloc>().add(LoadProducts());
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            if (state is ProductsLoaded) {
              AppLogger.info('🛍️ ProductsPage: Loaded with ${state.displayedProducts.length} products');
              return CustomScrollView(
                slivers: [
                  // App Bar
                  SliverAppBar(
                    floating: true,
                    pinned: true,
                    backgroundColor: Theme.of(context).colorScheme.surface, // FIXED: Theme-aware
                    elevation: 0,
                    title: _isSearching
                        ? TextField(
                      controller: _searchController,
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: 'Search products...',
                        border: InputBorder.none,
                        hintStyle: TextStyle(color: AppColors.textSecondary(context)), // FIXED: Theme-aware
                      ),
                      style: TextStyle(color: AppColors.textPrimary(context)), // FIXED: Theme-aware
                      onChanged: (query) {
                        AppLogger.debug('🛍️ ProductsPage: Search query: $query');
                        context.read<ProductsBloc>().add(SearchProducts(query));
                      },
                    )
                        : Text(
                      'SHOP',
                      style: AppTypography.headlineSmall.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                        color: AppColors.textPrimary(context), // FIXED: Theme-aware
                      ),
                    ),
                    actions: [
                      IconButton(
                        // --- ICON FIX ---
                        icon: Icon(_isSearching ? CupertinoIcons.xmark : CupertinoIcons.search),
                        onPressed: () {
                          AppLogger.info('🛍️ ProductsPage: Search button toggled (isSearching: ${!_isSearching})');
                          setState(() {
                            _isSearching = !_isSearching;
                            if (!_isSearching) {
                              _searchController.clear();
                              context.read<ProductsBloc>().add(SearchProducts(''));
                            }
                          });
                        },
                      ),
                      IconButton(
                        // --- ICON FIX ---
                        icon: const Icon(CupertinoIcons.sort_down),
                        onPressed: () {
                          AppLogger.info('🛍️ ProductsPage: Sort button pressed');
                          _showSortBottomSheet(context);
                        },
                      ),
                    ],
                  ),

                  // Categories
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        SizedBox(height: AppSpacing.md),
                        _CategoriesSection(
                          categories: state.categories,
                          selectedCategory: state.selectedCategory,
                        ),
                        SizedBox(height: AppSpacing.md),

                        // Results Count
                        Padding(
                          padding: AppSpacing.paddingH_MD,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${state.displayedProducts.length} Products',
                                style: AppTypography.bodyMedium.copyWith(
                                  color: AppColors.textSecondary(context), // FIXED: Theme-aware
                                ),
                              ),
                              Text(
                                _getSortLabel(state.sortBy),
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textSecondary(context), // FIXED: Theme-aware
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: AppSpacing.md),
                      ],
                    ),
                  ),

                  // Products Grid
                  state.displayedProducts.isEmpty
                      ? SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // --- ICON FIX ---
                          Icon(
                            CupertinoIcons.bag,
                            size: 64,
                            color: AppColors.textTertiary(context), // FIXED: Theme-aware
                          ),
                          SizedBox(height: AppSpacing.md),
                          Text(
                            'No products found',
                            style: AppTypography.titleMedium.copyWith(
                              color: AppColors.textSecondary(context), // FIXED: Theme-aware
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                      : SliverPadding(
                    padding: AppSpacing.paddingH_MD,
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.65, // Adjusted ratio slightly for consistency
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      delegate: SliverChildBuilderDelegate(
                            (context, index) {
                          final product = state.displayedProducts[index];
                          return _ProductCard(product: product);
                        },
                        childCount: state.displayedProducts.length,
                      ),
                    ),
                  ),

                  // Bottom Spacing
                  SliverToBoxAdapter(
                    child: SizedBox(height: AppSpacing.xxl),
                  ),
                ],
              );
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }

  String _getSortLabel(String sortBy) {
    switch (sortBy) {
      case 'price_low':
        return 'Price: Low to High';
      case 'price_high':
        return 'Price: High to Low';
      case 'rating':
        return 'Highest Rated';
      case 'newest':
        return 'Newest First';
      case 'name':
      default:
        return 'Alphabetical';
    }
  }

  void _showSortBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        // Get the current sort state from the BLoC
        final currentSortBy = (context.read<ProductsBloc>().state as ProductsLoaded).sortBy;

        return Container(
          padding: AppSpacing.paddingLG,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sort By',
                style: AppTypography.titleLarge,
              ),
              SizedBox(height: AppSpacing.md),
              _SortOption(
                label: 'Alphabetical',
                value: 'name',
                isSelected: currentSortBy == 'name',
                onTap: () {
                  AppLogger.info('🛍️ ProductsPage: Sort by: name');
                  context.read<ProductsBloc>().add(SortProducts('name'));
                  Navigator.pop(sheetContext);
                },
              ),
              _SortOption(
                label: 'Price: Low to High',
                value: 'price_low',
                isSelected: currentSortBy == 'price_low',
                onTap: () {
                  AppLogger.info('🛍️ ProductsPage: Sort by: price_low');
                  context.read<ProductsBloc>().add(SortProducts('price_low'));
                  Navigator.pop(sheetContext);
                },
              ),
              _SortOption(
                label: 'Price: High to Low',
                value: 'price_high',
                isSelected: currentSortBy == 'price_high',
                onTap: () {
                  AppLogger.info('🛍️ ProductsPage: Sort by: price_high');
                  context.read<ProductsBloc>().add(SortProducts('price_high'));
                  Navigator.pop(sheetContext);
                },
              ),
              _SortOption(
                label: 'Highest Rated',
                value: 'rating',
                isSelected: currentSortBy == 'rating',
                onTap: () {
                  AppLogger.info('🛍️ ProductsPage: Sort by: rating');
                  context.read<ProductsBloc>().add(SortProducts('rating'));
                  Navigator.pop(sheetContext);
                },
              ),
              _SortOption(
                label: 'Newest First',
                value: 'newest',
                isSelected: currentSortBy == 'newest',
                onTap: () {
                  AppLogger.info('🛍️ ProductsPage: Sort by: newest');
                  context.read<ProductsBloc>().add(SortProducts('newest'));
                  Navigator.pop(sheetContext);
                },
              ),
              SizedBox(height: AppSpacing.md),
            ],
          ),
        );
      },
    );
  }
}

// Categories Section
class _CategoriesSection extends StatelessWidget {
  final List categories;
  final String selectedCategory;

  const _CategoriesSection({
    required this.categories,
    required this.selectedCategory,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: AppSpacing.paddingH_MD,
        itemCount: categories.length,
        separatorBuilder: (_, __) => SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = selectedCategory == category.name;

          return GestureDetector(
            onTap: () {
              AppLogger.info('🛍️ ProductsPage: Category filter tapped: ${category.name}');
              context.read<ProductsBloc>().add(FilterByCategory(category.name));
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? Theme.of(context).colorScheme.onSurface : AppColors.surface(context), // FIXED: Theme-aware
                border: Border.all(
                  color: isSelected ? Theme.of(context).colorScheme.onSurface : AppColors.border(context), // FIXED: Theme-aware
                ),
                borderRadius: AppSizing.borderRadiusFull,
              ),
              child: Text(
                category.name,
                style: AppTypography.labelMedium.copyWith(
                  color: isSelected ? Theme.of(context).colorScheme.surface : AppColors.textPrimary(context), // FIXED: Color inversion
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// Sort Option
class _SortOption extends StatelessWidget {
  final String label;
  final String value;
  final bool isSelected;
  final VoidCallback onTap;

  const _SortOption({
    required this.label,
    required this.value,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: AppSpacing.paddingV_MD,
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTypography.bodyLarge.copyWith(
                  color: isSelected ? AppColors.primary : AppColors.textPrimary(context),
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.normal,
                ),
              ),
            ),
            if (isSelected)
            // --- ICON FIX ---
              Icon(CupertinoIcons.check_mark, color: AppColors.primary)
            else
            // --- ICON FIX ---
              const Icon(CupertinoIcons.chevron_right),
          ],
        ),
      ),
    );
  }
}

// Product Card
class _ProductCard extends StatelessWidget {
  final dynamic product;

  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    // Get first image URL
    final imageUrl = product.images != null && product.images.isNotEmpty
        ? product.images[0]
        : null;

    AppLogger.debug('🖼️ ProductCard (Products): Loading product ${product.name}');
    if (imageUrl != null) {
      AppLogger.debug('🖼️ ProductCard (Products): Image URL: $imageUrl');
    } else {
      AppLogger.warning('🖼️ ProductCard (Products): No image for ${product.name}');
    }

    return GestureDetector(
      onTap: () {
        AppLogger.info('📦 Product (Products): ${product.name} (${product.id}) tapped');
        context.go('/product/${product.id}');
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface(context),
          borderRadius: AppSizing.borderRadiusMD,
          border: Border.all(color: AppColors.border(context), width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant(context), // FIXED: Theme-aware
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(AppSizing.radiusMD)),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // ACTUAL IMAGE LOADING
                    if (imageUrl != null)
                      ClipRRect( // Clip the image to the container's border radius
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppSizing.radiusMD)),
                        child: CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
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
                              '🖼️ ProductCard (Products): Failed to load image',
                              error,
                            );
                            return Center(
                              child: Icon(
                                CupertinoIcons.photo,
                                size: 48,
                                color: AppColors.textTertiary(context),
                              ),
                            );
                          },
                        ),
                      )
                    else
                    // Fallback if no image
                      Center(
                        child: Icon(
                          CupertinoIcons.photo,
                          size: 48,
                          color: AppColors.textTertiary(context),
                        ),
                      ),

                    // Favorite button
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          // --- OPACITY FIX ---
                          color: AppColors.surface(context).withAlpha((255 * 0.8).round()), // FIXED: Theme-aware
                          shape: BoxShape.circle,
                        ),
                        // --- ICON FIX ---
                        child: Icon(CupertinoIcons.heart, size: 18, color: AppColors.textPrimary(context)), // FIXED: Theme-aware
                      ),
                    ),
                    // New badge
                    if (product.isNew)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: AppSizing.borderRadiusSM,
                          ),
                          child: Text(
                            'NEW',
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.white, // This is onPrimary, so white is ok
                            ),
                          ),
                        ),
                      ),
                    // Out of stock overlay
                    if (!product.inStock)
                      Container(
                        decoration: BoxDecoration(
                          // --- OPACITY FIX ---
                          color: AppColors.black.withAlpha((255 * 0.6).round()), // This overlay is ok
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(AppSizing.radiusMD)),
                        ),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.surface(context), // FIXED: Theme-aware
                              borderRadius: AppSizing.borderRadiusSM,
                            ),
                            child: Text(
                              'OUT OF STOCK',
                              style: AppTypography.labelSmall.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary(context), // FIXED: Theme-aware
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            // Product name
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Text(
                product.name,
                style: AppTypography.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary(context) // FIXED: Theme-aware
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(height: AppSpacing.xs),
            // Rating
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Row(
                children: [
                  // --- ICON FIX ---
                  Icon(CupertinoIcons.star_fill, size: 14, color: AppColors.warning),
                  SizedBox(width: AppSpacing.xs),
                  Text(
                    product.rating.toStringAsFixed(1),
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary(context), // FIXED: Theme-aware
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.xs),
            // Price
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.sm, 0, AppSpacing.sm, AppSpacing.sm),
              child: Text(
                'R ${product.price.toStringAsFixed(2)}',
                style: AppTypography.bodyMedium.copyWith( // Made price slightly larger
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
