import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/logger/app_logger.dart';
import '../../../products/data/repositories/product_repository.dart';
import '../bloc/home_bloc.dart';
import '../widgets/custom_home_app_bar.dart';
import '../widgets/hero_carousel.dart';
import '../widgets/simple_categories_section.dart';
import '../widgets/featured_products_section.dart';
import '../widgets/new_arrivals_section.dart';
import '../widgets/sustainability_banner.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    AppLogger.info('🏠 HomePage: Building');

    return BlocProvider(
      create: (context) {
        AppLogger.info('🏠 HomePage: Creating HomeBloc');
        return HomeBloc(repository: ProductsRepository())
          ..add(LoadHomeData());
      },
      child: const _HomePageContent(),
    );
  }
}

class _HomePageContent extends StatelessWidget {
  const _HomePageContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background(context),
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          AppLogger.info('🏠 HomePage: State = ${state.runtimeType}');

          // Loading State
          if (state is HomeLoading) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.primary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.md),
                  Text(
                    'Loading...',
                    style: TextStyle(
                      color: AppColors.textSecondary(context),
                    ),
                  ),
                ],
              ),
            );
          }

          // Error State
          if (state is HomeError) {
            AppLogger.error('🏠 HomePage: Error', state.message);
            return Center(
              child: Padding(
                padding: AppSpacing.paddingXL,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      CupertinoIcons.exclamationmark_triangle,
                      size: 64,
                      color: AppColors.error,
                    ),
                    SizedBox(height: AppSpacing.lg),
                    Text(
                      'Oops! Something went wrong',
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: AppSpacing.sm),
                    Text(
                      state.message,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary(context),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: AppSpacing.xl),
                    ElevatedButton.icon(
                      onPressed: () {
                        AppLogger.info('🏠 HomePage: Retry pressed');
                        context.read<HomeBloc>().add(LoadHomeData());
                      },
                      icon: const Icon(CupertinoIcons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          // Loaded State
          if (state is HomeLoaded) {
            AppLogger.info(
              '🏠 HomePage: Loaded - '
                  'Featured: ${state.featuredProducts.length}, '
                  'New: ${state.newArrivals.length}, '
                  'Categories: ${state.categories.length}',
            );

            return CustomScrollView(
              slivers: [
                // Custom App Bar with Logo
                const CustomHomeAppBar(),

                // Main Content
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: AppSpacing.md),

                      // Hero Carousel with Fashion Images
                      const HeroCarousel(),

                      // Simple Categories Section
                      SimpleCategoriesSection(
                        categories: state.categories,
                      ),

                      // Featured Products
                      FeaturedProductsSection(
                        products: state.featuredProducts,
                      ),

                      // New Arrivals Grid
                      NewArrivalsSection(
                        products: state.newArrivals,
                      ),

                      // Sustainability Banner
                      const SustainabilityBanner(),

                      SizedBox(height: AppSpacing.xxl),

                      // Footer Info
                      _FooterSection(),

                      SizedBox(height: AppSpacing.xxl),
                    ],
                  ),
                ),
              ],
            );
          }

          // Default empty state
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

// Footer Section
class _FooterSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.paddingXL,
      margin: AppSpacing.paddingH_MD,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant(context),
        borderRadius: AppSizing.borderRadiusLG,
      ),
      child: Column(
        children: [
          // Brand
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.primary,
                      AppColors.primaryDark,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: Text(
                    'A',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'ANISSA MPUNGWE',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.lg),

          // Tagline
          Text(
            'Contemporary Design', // Removed "Tanzanian"
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary(context),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: AppSpacing.md),

          // Social Links Placeholder
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _SocialButton(icon: CupertinoIcons.globe),
              SizedBox(width: AppSpacing.sm),
              _SocialButton(icon: CupertinoIcons.infinite),
              SizedBox(width: AppSpacing.sm),
              _SocialButton(icon: CupertinoIcons.calendar_badge_plus),
            ],
          ),
        ],
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final IconData icon;

  const _SocialButton({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.border(context),
        ),
      ),
      child: Icon(
        icon,
        size: 20,
        color: AppColors.textPrimary(context),
      ),
    );
  }
}
