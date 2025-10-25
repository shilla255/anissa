import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/logger/app_logger.dart';

class CustomHomeAppBar extends StatelessWidget {
  const CustomHomeAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    // Redesigned SliverAppBar for an eye-catching, minimalistic look.
    return SliverAppBar(
      floating: true,
      pinned: true, // Pinning it makes the actions always visible, enhancing usability.
      snap: true, // Works with floating: true for a better user experience.
      backgroundColor: AppColors.surface(context).withOpacity(0.95), // Slight opacity for a modern effect
      elevation: 1, // Add a subtle shadow

      // The default height for a standard AppBar is 56, which keeps actions visible.
      // We are removing FlexibleSpaceBar and expandedHeight for a compact look.

      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Elegant Logo Mark (A) - Smaller
          Container(
            width: 24, // Smaller logo
            height: 24,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  AppColors.primary,
                  AppColors.primaryDark,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(6), // Slightly smaller radius
            ),
            child: const Center(
              child: Text(
                'A',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14, // Smaller text
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Brand Name: 'Anissa' only, smaller font
          Text(
            'Anissa',
            style: AppTypography.titleLarge.copyWith( // Using a prominent style but reducing size
              fontFamily: AppTypography.headingFont,
              fontSize: 22, // Reduced font size
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
              color: AppColors.textPrimary(context),
            ),
          ),
        ],
      ),

      centerTitle: false, // Align title to the start for a modern layout

      actions: [
        // Search Button (disabled navigation)
        IconButton(
          icon: Icon(
            CupertinoIcons.search,
            color: AppColors.textPrimary(context),
          ),
          onPressed: () {
            AppLogger.info('🔍 AppBar: Search pressed (disabled)');
            // Navigation disabled intentionally
          },
          tooltip: 'Search',
        ),

        // Wishlist Button (disabled navigation)
        IconButton(
          icon: Icon(
            CupertinoIcons.heart,
            color: AppColors.textPrimary(context),
          ),
          onPressed: () {
            AppLogger.info('❤️ AppBar: Wishlist pressed (disabled)');
            // Navigation disabled intentionally
          },
          tooltip: 'Wishlist',
        ),

        // Cart Button with Badge (still active)
        Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              icon: Icon(
                CupertinoIcons.bag,
                color: AppColors.textPrimary(context),
              ),
              onPressed: () {
                AppLogger.info('🛒 AppBar: Cart pressed');
                context.go('/cart');
              },
              tooltip: 'Cart',
            ),
            // Badge
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(
                  minWidth: 16,
                  minHeight: 16,
                ),
                child: const Center(
                  child: Text(
                    '2',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 8),
      ],

    );
  }
}
