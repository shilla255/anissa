import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_typography.dart';

class DividerWithText extends StatelessWidget {
  final String text;

  const DividerWithText({
    super.key,
    this.text = 'OR',
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.paddingV_LG,
      child: Row(
        children: [
          Expanded(
            child: Divider(
              color: AppColors.divider(context), // FIXED: Used theme-aware color
              thickness: 1,
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Text(
              text,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary(context), // FIXED: Used theme-aware color
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Divider(
              color: AppColors.divider(context), // FIXED: Used theme-aware color
              thickness: 1,
            ),
          ),
        ],
      ),
    );
  }
}
