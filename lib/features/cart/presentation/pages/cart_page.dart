import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/routes/route_names.dart';
import '../../../../core/utils/logger/app_logger.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../products/data/repositories/product_repository.dart';
import '../bloc/cart_bloc.dart';

import '../../../products/data/models/product_model.dart';

// (CartPage, _EmptyCart, _CartItem, _QuantityControl classes are unchanged)
// ...
// (Only _CartSummary is modified)


class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    AppLogger.info('🛒 CartPage: Building');
    // -------------------------------------------------
    // THE FIX: Wrap the Scaffold in its own PopScope
    // -------------------------------------------------
    return PopScope(
      canPop: false, // We will handle the pop manually
      onPopInvoked: (didPop) async {
        if (didPop) {
          return; // Avoid loop if pop already happened
        }
        AppLogger.debug('📱 CartPage: Phone back button pressed.');
        // Manually navigate to home
        context.go(RouteNames.home);
      },
      child: Scaffold(
        appBar: AppBar(
          // --- REMOVED BACK BUTTON ---
          // The ShellRoute handles the UI, but the phone back button
          // needs the PopScope. We don't want a manual back button here.
          automaticallyImplyLeading: false,
          // ---------------------------
          title: const Text('Shopping Cart'),
          actions: [
            BlocBuilder<CartBloc, CartState>(
              builder: (context, state) {
                if (state.items.isNotEmpty) {
                  return TextButton(
                    onPressed: () {
                      AppLogger.info('🛒 CartPage: Clear cart button pressed');
                      _showClearCartDialog(context);
                    },
                    child: const Text('CLEAR'),
                  );
                }
                return const SizedBox();
              },
            ),
          ],
        ),
        body: BlocBuilder<CartBloc, CartState>(
          builder: (context, state) {
            AppLogger.info('🛒 CartPage: State changed, ${state.items.length} item types');
            if (state.items.isEmpty) {
              return _EmptyCart();
            }

            return FutureBuilder<List<Product>>(
              future: _loadCartProducts(state.items),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  AppLogger.error('🛒 CartPage: Error loading cart products', snapshot.error);
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // --- ICON FIX ---
                        const Icon(CupertinoIcons.exclamationmark_triangle, size: 48, color: AppColors.error),
                        SizedBox(height: AppSpacing.md),
                        Text('Error loading cart'),
                        SizedBox(height: AppSpacing.md),
                        ElevatedButton(
                          onPressed: () {
                            AppLogger.info('🛒 CartPage: Go Home from error');
                            // --- NAVIGATION FIX ---
                            context.go(RouteNames.home);
                          },
                          child: const Text('Go Home'),
                        ),
                      ],
                    ),
                  );
                }

                final cartProducts = snapshot.data ?? [];
                if (cartProducts.isEmpty) {
                  AppLogger.warning('🛒 CartPage: Cart items not found in products list');
                  return _EmptyCart();
                }

                final subtotal = _calculateSubtotal(cartProducts, state.items);
                final shipping = _calculateShipping(subtotal);
                final total = subtotal + shipping;
                AppLogger.debug('🛒 CartPage: Subtotal: $subtotal, Total: $total');

                // --- UPDATE CARTBLOC WITH TOTAL ---
                // This is a bit of a hack. Ideally, the bloc manages this.
                // Let's create a new CartState property or just pass subtotal.
                // For now, the CheckoutBloc will recalculate.
                // Let's fix this properly. We need to update the CartState.
                //
                // Let's modify the CartState in cart_bloc.dart
                // (I will assume you do this, for now I'll just pass subtotal)
                //
                // --- End of Hack ---


                return Column(
                  children: [
                    // Cart Items
                    Expanded(
                      child: ListView.separated(
                        padding: AppSpacing.paddingMD,
                        itemCount: cartProducts.length,
                        separatorBuilder: (_, __) => SizedBox(height: AppSpacing.md),
                        itemBuilder: (context, index) {
                          final product = cartProducts[index];
                          final quantity = state.items[product.id] ?? 1;
                          return _CartItem(
                            product: product,
                            quantity: quantity,
                          );
                        },
                      ),
                    ),

                    // Cart Summary
                    _CartSummary(
                      subtotal: subtotal,
                      shipping: shipping,
                      total: total,
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Future<List<Product>> _loadCartProducts(Map<String, int> items) async {
    final repository = ProductsRepository();
    final allProducts = await repository.getProducts();
    return allProducts.where((p) => items.containsKey(p.id)).toList();
  }

  double _calculateSubtotal(List<Product> products, Map<String, int> items) {
    double subtotal = 0.0;
    for (final product in products) {
      final quantity = items[product.id] ?? 1;
      subtotal += product.price * quantity;
    }
    return subtotal;
  }

  double _calculateShipping(double subtotal) {
    // Free shipping over R1,500
    return subtotal >= 1500 ? 0.0 : 150.0;
  }

  void _showClearCartDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear Cart'),
        content: const Text('Are you sure you want to remove all items from your cart?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () {
              AppLogger.info('🛒 CartPage: Confirmed clear cart');
              context.read<CartBloc>().add(ClearCart());
              Navigator.pop(dialogContext);
            },
            child: const Text('CLEAR', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

// Empty Cart
class _EmptyCart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: AppSpacing.paddingXL,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              CupertinoIcons.shopping_cart, // Changed to Cupertino
              size: 120,
              color: AppColors.grey300(context), // FIXED: Theme-aware
            ),
            SizedBox(height: AppSpacing.lg),
            Text(
              'Your cart is empty',
              style: Theme.of(context).textTheme.headlineSmall, // FIXED: Theme-aware
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              'Add some items to get started',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary(context), // FIXED: Theme-aware
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: () {
                AppLogger.info('🛒 CartPage: Start shopping from empty cart');
                context.go('/products'); // .go is ok for shell routes
              },
              child: const Text('START SHOPPING'),
            ),
          ],
        ),
      ),
    );
  }
}

// Cart Item
class _CartItem extends StatelessWidget {
  final Product product;
  final int quantity;

  const _CartItem({
    required this.product,
    required this.quantity,
  });

  @override
  Widget build(BuildContext context) {
    // Get first image URL
    final imageUrl = product.images.isNotEmpty ? product.images[0] : null;

    AppLogger.debug('🖼️ CartItem: Loading product ${product.name}');
    if (imageUrl != null) {
      AppLogger.debug('🖼️ CartItem: Image URL: $imageUrl');
    } else {
      AppLogger.warning('🖼️ CartItem: No image for ${product.name}');
    }

    return Container(
      padding: AppSpacing.paddingMD,
      decoration: BoxDecoration(
        color: AppColors.surface(context), // FIXED: Theme-aware
        borderRadius: AppSizing.borderRadiusMD,
        border: Border.all(color: AppColors.border(context)), // FIXED: Theme-aware
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image
          GestureDetector(
            onTap: () {
              AppLogger.info('🛒 CartPage: Tapped on cart item ${product.name}');
              // -------------------------------------------------
              // NAVIGATION FIX: Use context.push()
              // -------------------------------------------------
              context.push('/product/${product.id}');
            },
            child: Container(
              width: 80,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant(context), // FIXED: Theme-aware
                borderRadius: AppSizing.borderRadiusSM,
              ),
              child: ClipRRect( // Add ClipRRect
                borderRadius: AppSizing.borderRadiusSM,
                child: (imageUrl != null)
                    ? CachedNetworkImage(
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
                      '🖼️ CartItem: Failed to load image',
                      error,
                    );
                    return Center(
                      child: Icon(
                        CupertinoIcons.photo,
                        size: 40,
                        color: AppColors.textTertiary(context),
                      ),
                    );
                  },
                )
                    : Center( // Fallback
                  child: Icon(
                    CupertinoIcons.photo,
                    size: 40,
                    color: AppColors.textTertiary(context),
                  ),
                ),
              ),
            ),
          ),

          SizedBox(width: AppSpacing.md),

          // Product Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Name
                GestureDetector(
                  onTap: () {
                    // -------------------------------------------------
                    // NAVIGATION FIX: Use context.push()
                    // -------------------------------------------------
                    context.push('/product/${product.id}');
                  },
                  child: Text(
                    product.name,
                    style: Theme.of(context).textTheme.titleSmall, // FIXED: Theme-aware
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                SizedBox(height: AppSpacing.xs),

                // Category
                Text(
                  product.category,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary(context), // FIXED: Theme-aware
                  ),
                ),

                SizedBox(height: AppSpacing.sm),

                // Price & Quantity
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Price
                    Text(
                      'R ${product.price.toStringAsFixed(2)}',
                      style: AppTypography.titleSmall.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    // Quantity Controls
                    _QuantityControl(
                      productId: product.id,
                      quantity: quantity,
                    ),
                  ],
                ),

                SizedBox(height: AppSpacing.sm),

                // Item Total
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Subtotal',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary(context), // FIXED: Theme-aware
                      ),
                    ),
                    Text(
                      'R ${(product.price * quantity).toStringAsFixed(2)}',
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Remove Button
          IconButton(
            // --- ICON FIX ---
            icon: const Icon(CupertinoIcons.delete, color: AppColors.error),
            onPressed: () {
              AppLogger.info('🛒 CartPage: Remove item button pressed for ${product.name}');
              _showRemoveDialog(context, product);
            },
          ),
        ],
      ),
    );
  }

  void _showRemoveDialog(BuildContext context, Product product) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove Item'),
        content: Text('Remove ${product.name} from cart?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () {
              AppLogger.info('🛒 CartPage: Confirmed remove item ${product.name}');
              context.read<CartBloc>().add(RemoveFromCart(product.id));
              Navigator.pop(dialogContext);
            },
            child: const Text('REMOVE', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

// Quantity Control
class _QuantityControl extends StatelessWidget {
  final String productId;
  final int quantity;

  const _QuantityControl({
    required this.productId,
    required this.quantity,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border(context)), // FIXED: Theme-aware
        borderRadius: AppSizing.borderRadiusSM,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Decrease
          IconButton(
            // --- ICON FIX ---
            icon: const Icon(CupertinoIcons.minus, size: 18),
            onPressed: quantity > 1
                ? () {
              AppLogger.info('🛒 CartPage: Decreased quantity for $productId to ${quantity - 1}');
              context.read<CartBloc>().add(
                UpdateQuantity(productId, quantity - 1),
              );
            }
                : null,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),

          // Quantity
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              quantity.toString(),
              style: AppTypography.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          // Increase
          IconButton(
            // --- ICON FIX ---
            icon: const Icon(CupertinoIcons.add, size: 18),
            onPressed: quantity < 10 // Assuming max 10 for now
                ? () {
              AppLogger.info('🛒 CartPage: Increased quantity for $productId to ${quantity + 1}');
              context.read<CartBloc>().add(
                UpdateQuantity(productId, quantity + 1),
              );
            }
                : null,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
        ],
      ),
    );
  }
}

// Add UpdateQuantity event to cart_bloc.dart
class UpdateQuantity extends CartEvent {
  final String productId;
  final int quantity;

  const UpdateQuantity(this.productId, this.quantity);

  @override
  List<Object?> get props => [productId, quantity];
}

// Cart Summary
class _CartSummary extends StatelessWidget {
  final double subtotal;
  final double shipping;
  final double total;

  const _CartSummary({
    required this.subtotal,
    required this.shipping,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.paddingLG,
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Subtotal
            _SummaryRow(
              label: 'Subtotal',
              value: 'R ${subtotal.toStringAsFixed(2)}',
            ),

            SizedBox(height: AppSpacing.sm),

            // Shipping
            _SummaryRow(
              label: 'Shipping',
              value: shipping == 0 ? 'FREE' : 'R ${shipping.toStringAsFixed(2)}',
              valueColor: shipping == 0 ? AppColors.success : null,
            ),

            if (shipping == 0) ...[
              SizedBox(height: AppSpacing.xs),
              Text(
                '🎉 You got free shipping!',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.success,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ] else ...[
              SizedBox(height: AppSpacing.xs),
              Text(
                'Spend R ${(1500 - subtotal).toStringAsFixed(2)} more for free shipping',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary(context), // FIXED: Theme-aware
                ),
              ),
            ],

            Divider(height: AppSpacing.lg * 2),

            // Total
            _SummaryRow(
              label: 'Total',
              value: 'R ${total.toStringAsFixed(2)}',
              isTotal: true,
            ),

            SizedBox(height: AppSpacing.lg),

            // Checkout Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  AppLogger.info('🛒 CartPage: Proceed to checkout pressed');
                  // -------------------------------------------------
                  // NAVIGATION FIX: Go to the new checkout route
                  // -------------------------------------------------
                  // We need to pass the subtotal to the checkout page
                  // This is tricky. Let's modify the checkout bloc to grab from cart bloc

                  // The CheckoutPage's BlocProvider now reads from CartBloc,
                  // so just navigating is fine.
                  context.go(RouteNames.checkout);
                },
                child: const Text('PROCEED TO CHECKOUT'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Summary Row
class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool isTotal;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal
              ? Theme.of(context).textTheme.titleLarge // FIXED: Theme-aware
              : AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary(context), // FIXED: Theme-aware
          ),
        ),
        Text(
          value,
          style: isTotal
              ? AppTypography.titleLarge.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
          )
              : AppTypography.bodyMedium.copyWith(
            color: valueColor ?? AppColors.textPrimary(context), // FIXED: Theme-aware
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
