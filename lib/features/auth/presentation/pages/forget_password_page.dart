import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_typography.dart';

import '../../../../core/utils/validators/validators.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../bloc/auth_bloc.dart';
import '../../data/repositories/auth_repository.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _sendResetLink() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthBloc>().add(
        ResetPassword(_emailController.text.trim()),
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
            if (state is AuthPasswordResetSent) {
              // Show success dialog
              showDialog(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: Row(
                    children: [
                      Icon(Icons.check_circle, color: AppColors.success, size: 28),
                      SizedBox(width: AppSpacing.sm),
                      const Text('Email Sent'),
                    ],
                  ),
                  content: Text(
                    'We have sent a password reset link to ${state.email}. Please check your email.',
                    style: AppTypography.bodyMedium,
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        context.pop(); // Go back to login
                      },
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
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
                          Icons.lock_reset,
                          size: 48,
                          color: Theme.of(context).colorScheme.primary, // FIXED: Used theme color
                        ),
                      ),
                    ),

                    SizedBox(height: AppSpacing.xxl),

                    // Title
                    Text(
                      'Forgot Password?',
                      style: Theme.of(context).textTheme.displaySmall, // FIXED: Used theme text
                    ),

                    SizedBox(height: AppSpacing.sm),

                    Text(
                      'Enter your email address and we\'ll send you a link to reset your password.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.textSecondary(context), // FIXED: Used theme-aware color
                        height: 1.5,
                      ),
                    ),

                    SizedBox(height: AppSpacing.xxl),

                    // Email Field
                    CustomTextField(
                      label: 'Email Address',
                      hint: 'Enter your email',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: Icon(Icons.email_outlined), // FIXED: Removed const
                      validator: Validators.email,
                    ),

                    SizedBox(height: AppSpacing.xxl),

                    // Send Button
                    BlocBuilder<AuthBloc, AuthState>(
                      builder: (context, state) {
                        return PrimaryButton(
                          text: 'Send Reset Link',
                          onPressed: _sendResetLink,
                          isLoading: state is AuthLoading,
                        );
                      },
                    ),

                    SizedBox(height: AppSpacing.xl),

                    // Back to Sign In
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.arrow_back,
                          size: 16,
                          color: AppColors.textSecondary(context), // FIXED: Used theme-aware color
                        ),
                        TextButton(
                          onPressed: () => context.pop(),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.only(left: AppSpacing.xs),
                          ),
                          child: Text(
                            'Back to Sign In',
                            style: AppTypography.bodyMedium.copyWith(
                              color: Theme.of(context).colorScheme.primary, // FIXED: Used theme color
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
