import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_typography.dart';

class CustomDropdown<T> extends StatelessWidget {
  final String? label;
  final String? hint;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String? errorText;
  final Widget? prefixIcon;

  const CustomDropdown({
    super.key,
    this.label,
    this.hint,
    this.value,
    required this.items,
    this.onChanged,
    this.errorText,
    this.prefixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.grey800(context), // FIXED: Used theme-aware color
            ),
          ),
          SizedBox(height: AppSpacing.sm),
        ],
        DropdownButtonFormField<T>(
          initialValue: value,
          items: items,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTypography.bodyLarge.copyWith(
              color: AppColors.grey400(context), // FIXED: Used theme-aware color
            ),
            errorText: errorText,
            prefixIcon: prefixIcon,
            filled: true,
            fillColor: AppColors.grey50(context), // FIXED: Used theme-aware color
            contentPadding: AppSpacing.paddingMD,
            border: OutlineInputBorder(
              borderRadius: AppSizing.borderRadiusMD,
              borderSide: BorderSide(color: AppColors.grey300(context)), // FIXED: Used theme-aware color
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppSizing.borderRadiusMD,
              borderSide: BorderSide(color: AppColors.grey300(context)), // FIXED: Used theme-aware color
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: AppSizing.borderRadiusMD,
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: AppSizing.borderRadiusMD,
              borderSide: const BorderSide(color: AppColors.error),
            ),
          ),
          style: AppTypography.bodyLarge.copyWith(
              color: AppColors.textPrimary(context) // FIXED: Added theme-aware text color
          ),
          icon: Icon(Icons.keyboard_arrow_down, color: AppColors.grey500(context)), // FIXED: Used theme-aware color
          dropdownColor: AppColors.surface(context), // FIXED: Used theme-aware color
        ),
      ],
    );
  }
}
