import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_typography.dart';

class PhoneInputField extends StatefulWidget {
  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final String initialCountryCode;

  const PhoneInputField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.errorText,
    this.onChanged,
    this.initialCountryCode = '+27', // South Africa default
  });

  @override
  State<PhoneInputField> createState() => _PhoneInputFieldState();
}

class _PhoneInputFieldState extends State<PhoneInputField> {
  late String _countryCode;

  @override
  void initState() {
    super.initState();
    _countryCode = widget.initialCountryCode;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.grey800(context), // FIXED: Used theme-aware color
            ),
          ),
          SizedBox(height: AppSpacing.sm),
        ],
        Row(
          children: [
            // Country Code Selector
            Container(
              height: AppSizing.buttonHeightMD,
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.grey50(context), // FIXED: Used theme-aware color
                border: Border.all(color: AppColors.grey300(context)), // FIXED: Used theme-aware color
                borderRadius: AppSizing.borderRadiusMD,
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _countryCode,
                  icon: const Icon(Icons.arrow_drop_down, size: 20),
                  style: AppTypography.bodyLarge.copyWith(
                      color: AppColors.textPrimary(context) // FIXED: Added theme-aware text color
                  ),
                  items: [
                    DropdownMenuItem(
                      value: '+27',
                      child: Row(
                        children: [
                          Text('🇿🇦', style: TextStyle(fontSize: 20)),
                          SizedBox(width: AppSpacing.xs),
                          const Text('+27'),
                        ],
                      ),
                    ),
                    DropdownMenuItem(
                      value: '+255',
                      child: Row(
                        children: [
                          Text('🇹🇿', style: TextStyle(fontSize: 20)),
                          SizedBox(width: AppSpacing.xs),
                          const Text('+255'),
                        ],
                      ),
                    ),
                    DropdownMenuItem(
                      value: '+1',
                      child: Row(
                        children: [
                          Text('🇺🇸', style: TextStyle(fontSize: 20)),
                          SizedBox(width: AppSpacing.xs),
                          const Text('+1'),
                        ],
                      ),
                    ),
                    DropdownMenuItem(
                      value: '+44',
                      child: Row(
                        children: [
                          Text('🇬🇧', style: TextStyle(fontSize: 20)),
                          SizedBox(width: AppSpacing.xs),
                          const Text('+44'),
                        ],
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _countryCode = value;
                      });
                    }
                  },
                ),
              ),
            ),

            SizedBox(width: AppSpacing.sm),

            // Phone Number Field
            Expanded(
              child: TextFormField(
                controller: widget.controller,
                keyboardType: TextInputType.phone,
                onChanged: widget.onChanged,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                style: AppTypography.bodyLarge.copyWith(
                    color: AppColors.textPrimary(context) // FIXED: Added theme-aware text color
                ),
                decoration: InputDecoration(
                  hintText: widget.hint ?? '123 456 7890',
                  hintStyle: AppTypography.bodyLarge.copyWith(
                    color: AppColors.grey400(context), // FIXED: Used theme-aware color
                  ),
                  errorText: widget.errorText,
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
              ),
            ),
          ],
        ),
      ],
    );
  }

  String get fullPhoneNumber => '$_countryCode${widget.controller?.text ?? ''}';
}
