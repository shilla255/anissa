import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/logger/app_logger.dart';

class HeroCarousel extends StatefulWidget {
  const HeroCarousel({super.key});

  @override
  State<HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<HeroCarousel> {
  int _currentIndex = 0;

  // Fashion images from Unsplash (free to use)
  final List<_SlideData> slides = const [
    _SlideData(
      title: 'Contemporary\nDesign', // Updated text
      subtitle: 'Timeless elegance, crafted with purpose',
      imageUrl:
      'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?w=800&q=80',
      buttonText: 'SHOP NOW',
    ),
    _SlideData(
      title: 'New Collection\n2025',
      subtitle: 'Discover our latest pieces',
      imageUrl:
      'https://images.unsplash.com/photo-1558769132-cb1aea458c5e?ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&q=80&w=774',
      buttonText: 'SEE MORE',
    ),
    _SlideData(
      title: 'Sustainable\nStyle',
      subtitle: 'Consciously made, ethically sourced',
      imageUrl:
      'https://plus.unsplash.com/premium_photo-1675367606564-5bcc5922680f?ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&q=80&w=923',
      buttonText: 'LEARN MORE',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    AppLogger.debug('🎠 HeroCarousel: Building');

    // Adjusted height as requested to be less long
    final double carouselHeight = 380.0;

    return Column(
      children: [
        CarouselSlider.builder(
          itemCount: slides.length,
          itemBuilder: (context, index, realIndex) {
            final slide = slides[index];
            return _CarouselSlide(
              data: slide,
              onTap: () => context.go('/products'),
            );
          },
          options: CarouselOptions(
            height: carouselHeight, // Adjusted height
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 5),
            enlargeCenterPage: false,
            viewportFraction: 1.0,
            onPageChanged: (index, reason) {
              setState(() {
                _currentIndex = index;
              });
            },
          ),
        ),

        // Dots Indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: slides.map((slide) {
            int index = slides.indexOf(slide);
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: _currentIndex == index ? 24.0 : 8.0,
              height: 8.0,
              margin:
              const EdgeInsets.symmetric(vertical: 10.0, horizontal: 4.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: _currentIndex == index
                    ? AppColors.primary
                    : AppColors.textTertiary(context).withOpacity(0.5),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _CarouselSlide extends StatelessWidget {
  final _SlideData data;
  final VoidCallback onTap;

  const _CarouselSlide({required this.data, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      margin: EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: AppSizing.borderRadiusLG,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: AppSizing.borderRadiusLG,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background Image
            CachedNetworkImage(
              imageUrl: data.imageUrl,
              fit: BoxFit.cover,
              placeholder: (context, url) =>
                  Container(color: AppColors.primary.withOpacity(0.1)),
              errorWidget: (context, url, error) => Icon(Icons.error),
            ),

            // Gradient Overlay for readability
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.1), // Darken top slightly
                    Colors.black.withOpacity(0.7), // Made gradient stronger
                  ],
                  stops: const [0.4, 1.0], // Start gradient higher
                ),
              ),
            ),

            // Content
            Padding(
              padding: EdgeInsets.all(AppSpacing.xl),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      data.title,
                      style: AppTypography.headlineLarge.copyWith(
                        fontFamily: AppTypography.headingFont,
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                        // Added text shadow for contrast
                        shadows: [
                          Shadow(
                            offset: Offset(0, 2),
                            blurRadius: 6.0,
                            color: Colors.black.withOpacity(0.7),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: AppSpacing.sm),

                    // Subtitle
                    Text(
                      data.subtitle,
                      style: AppTypography.titleMedium.copyWith(
                        color: Colors.white.withOpacity(0.95), // Brighter
                        fontWeight: FontWeight.w500,
                        // Added text shadow for contrast
                        shadows: [
                          Shadow(
                            offset: Offset(0, 1),
                            blurRadius: 4.0,
                            color: Colors.black.withOpacity(0.7),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: AppSpacing.lg),

                    // Call to Action Button
                    ElevatedButton(
                      onPressed: onTap,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.xl,
                          vertical: AppSpacing.md,
                        ),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppSizing.borderRadiusMD,
                        ),
                      ),
                      child: Text(
                        data.buttonText,
                        style: AppTypography.button.copyWith(
                          fontFamily: AppTypography.primaryFont,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Slide Data Model
class _SlideData {
  final String title;
  final String subtitle;
  final String imageUrl;
  final String buttonText;

  const _SlideData({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.buttonText,
  });
}
