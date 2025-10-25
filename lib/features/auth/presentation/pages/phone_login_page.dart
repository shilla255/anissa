import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/routes/route_names.dart'; // <-- Added Import
import '../../../../core/utils/validators/validators.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/phone_input_field.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../bloc/auth_bloc.dart';
import '../../data/repositories/auth_repository.dart';

class PhoneLoginPage extends StatefulWidget {
  const PhoneLoginPage({super.key});

  @override
  State<PhoneLoginPage> createState() => _PhoneLoginPageState();
}

class _PhoneLoginPageState extends State<PhoneLoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  String? _verificationId;
  String? _phoneNumber;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _sendOTP() {
    // TODO: Get full phone number correctly from PhoneInputField
    if (_formKey.currentState?.validate() ?? false) {
      final fullPhone = '+27${_phoneController.text}'; // Placeholder
      setState(() {
        _phoneNumber = fullPhone;
      });
      context.read<AuthBloc>().add(SendPhoneOTP(fullPhone));
    }
  }

  void _verifyOTP() {
    if (_otpController.text.length == 6 && _verificationId != null && _phoneNumber != null) {
      context.read<AuthBloc>().add(
        VerifyPhoneOTP(
          verificationId: _verificationId!,
          otp: _otpController.text,
          phoneNumber: _phoneNumber!,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthBloc(repository: AuthRepository()),
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
        ),
        body: BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthOTPSent) {
              setState(() {
                _verificationId = state.verificationId;
                _phoneNumber = state.phoneNumber; // Get phone number from state
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('OTP sent successfully!'),
                  backgroundColor: AppColors.success,
                ),
              );
            } else if (state is AuthAuthenticated) {
              // --- NAVIGATION FIX ---
              context.go(RouteNames.home);
            } else if (state is AuthError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.error,
                ),
              );
            }
          },
          child: SafeArea(
            child: SingleChildScrollView(
              padding: AppSpacing.paddingXL,
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: AppSpacing.xl),

                    // Icon
                    Center(
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.phone_android,
                          size: 48,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),

                    SizedBox(height: AppSpacing.xxl),

                    // Title
                    Text(
                      _verificationId == null
                          ? 'Phone Sign In'
                          : 'Verify OTP',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),

                    SizedBox(height: AppSpacing.sm),

                    Text(
                      _verificationId == null
                          ? 'Enter your phone number to receive a verification code'
                          : 'Enter the 6-digit code sent to $_phoneNumber',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.textSecondary(context),
                        height: 1.5,
                      ),
                    ),

                    SizedBox(height: AppSpacing.xxl),

                    // Phone Number or OTP Field
                    if (_verificationId == null) ...[
                      // Phone Input Field
                      // Note: Need to integrate PhoneInputField's value properly in _sendOTP
                      PhoneInputField(
                        label: 'Phone Number',
                        hint: '123 456 7890',
                        controller: _phoneController,
                        initialCountryCode: '+27',
                        // Add validator if needed
                      ),

                      SizedBox(height: AppSpacing.xxl),

                      // Send OTP Button
                      BlocBuilder<AuthBloc, AuthState>(
                        builder: (context, state) {
                          return PrimaryButton(
                            text: 'Send Code',
                            onPressed: _sendOTP,
                            isLoading: state is AuthLoading,
                          );
                        },
                      ),
                    ] else ...[
                      // OTP Input Field
                      CustomTextField(
                        label: 'Verification Code',
                        hint: '123456',
                        controller: _otpController,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        validator: Validators.otp,
                        onChanged: (value) {
                          if (value.length == 6) {
                            _verifyOTP();
                          }
                        },
                      ),

                      SizedBox(height: AppSpacing.md),

                      // Resend Code
                      Center(
                        child: TextButton(
                          onPressed: () {
                            // Optionally resend OTP logic here if needed,
                            // or just allow going back to enter phone again.
                            setState(() {
                              _verificationId = null;
                              _otpController.clear();
                              // _phoneController.clear(); // Optionally clear phone too
                            });
                          },
                          child: Text(
                            'Enter different number?', // Changed text slightly
                            style: AppTypography.bodyMedium.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: AppSpacing.xl),

                      // Verify Button
                      BlocBuilder<AuthBloc, AuthState>(
                        builder: (context, state) {
                          return PrimaryButton(
                            text: 'Verify & Sign In',
                            onPressed: _verifyOTP,
                            isLoading: state is AuthLoading,
                          );
                        },
                      ),
                    ],

                    SizedBox(height: AppSpacing.xl),

                    // Back to Sign In
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.arrow_back,
                          size: 16,
                          color: AppColors.textSecondary(context),
                        ),
                        TextButton(
                          onPressed: () => context.pop(),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.only(left: AppSpacing.xs),
                          ),
                          child: Text(
                            'Back to Sign In options', // Changed text slightly
                            style: AppTypography.bodyMedium.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: AppSpacing.xxl),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
