import 'package:flutter/cupertino.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_typography.dart';

class SustainabilityBanner extends StatelessWidget {
  const SustainabilityBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: AppSpacing.paddingH_MD,
      padding: AppSpacing.paddingXL,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withOpacity(0.1),
            AppColors.primaryDark.withOpacity(0.05),
          ],
        ),
        borderRadius: AppSizing.borderRadiusLG,
        border: Border.all(
          color: AppColors.primary.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Icon
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              CupertinoIcons.leaf_arrow_circlepath,
              size: 32,
              color: AppColors.primary,
            ),
          ),
          SizedBox(height: AppSpacing.lg),

          // Title
          Text(
            'Sustainable Fashion',
            style: AppTypography.headlineSmall.copyWith(
              fontFamily: AppTypography.headingFont,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary(context),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: AppSpacing.sm),

          // Description
          Text(
            'Everything in our collection is made with longevity in mind. '
                'We want to make your pieces last as long as they were designed to.',
            style: AppTypography.bodyMedium.copyWith(
              fontFamily: AppTypography.bodyFont,
              color: AppColors.textSecondary(context),
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: AppSpacing.lg),

          // Features
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _SustainabilityFeature(
                icon: CupertinoIcons.tree,
                label: 'Eco-Friendly',
              ),
              _SustainabilityFeature(
                icon: CupertinoIcons.heart_fill,
                label: 'Ethically Made',
              ),
              _SustainabilityFeature(
                icon: CupertinoIcons.checkmark_seal_fill,
                label: 'Quality First',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SustainabilityFeature extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SustainabilityFeature({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(
          icon,
          color: AppColors.primary,
          size: 24,
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: AppColors.textSecondary(context),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}