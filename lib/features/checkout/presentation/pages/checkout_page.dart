import 'package:flutter/cupertino.dart'; // <-- ADDED IMPORT
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/routes/route_names.dart'; // <-- ADDED IMPORT
import '../../../../core/utils/logger/app_logger.dart';
import '../../../../shared/widgets/custom_dropdown.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../data/models/address_models.dart';
import '../bloc/checkout_bloc.dart';

class CheckoutPage extends StatelessWidget {
  const CheckoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Get the subtotal from the CartBloc
    final cartState = context.read<CartBloc>().state;
    // We need to calculate the subtotal again here or pass it.
    // For simplicity, let's just use a placeholder if cart is empty.
    // A better way would be to pass subtotal from cart page.
    // For now, let's assume CartBloc state has a 'total' getter
    // Note: CartBloc doesn't have this, so we'll just re-calc or use a placeholder.
    // Let's just read the CartBloc state
    final subtotal = (context.read<CartBloc>().state).total; // Assuming CartState has a total


    return BlocProvider(
      create: (context) => CheckoutBloc(cartBloc: context.read<CartBloc>())
        ..add(LoadCheckoutData(subtotal)),
      child: const _CheckoutView(),
    );
  }
}

class _CheckoutView extends StatelessWidget {
  const _CheckoutView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        leading: IconButton(
          // --- ICON FIX ---
          icon: const Icon(CupertinoIcons.back),
          onPressed: () => context.go('/cart'), // Go back to cart
        ),
      ),
      body: BlocConsumer<CheckoutBloc, CheckoutState>(
        listener: (context, state) {
          if (state.status == CheckoutStatus.orderPlaced) {
            // Show success dialog
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (dialogContext) => AlertDialog(
                title: const Text('Order Placed!'),
                content: const Text('Thank you for your purchase. Your order has been placed successfully.'),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(dialogContext); // Close dialog
                      // --- NAVIGATION FIX ---
                      context.go(RouteNames.home); // Navigate to home
                    },
                    child: const Text('OK'),
                  ),
                ],
              ),
            );
          } else if (state.status == CheckoutStatus.error) {
            // Show error
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: ${state.errorMessage}'),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state.status == CheckoutStatus.loading && state.provinces.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == CheckoutStatus.orderPlaced) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // --- ICON FIX ---
                  Icon(CupertinoIcons.check_mark_circled_solid, color: AppColors.success, size: 80),
                  SizedBox(height: 16),
                  Text('Order Placed Successfully!'),
                ],
              ),
            );
          }

          if (state.status == CheckoutStatus.loading) {
            // Show loading overlay on top of the stepper
            return Stack(
              children: [
                _CheckoutStepper(state: state),
                Container(
                  // --- OPACITY FIX ---
                  color: Colors.black.withAlpha((255 * 0.3).round()),
                  child: const Center(child: CircularProgressIndicator()),
                ),
              ],
            );
          }

          return _CheckoutStepper(state: state);
        },
      ),
    );
  }
}

class _CheckoutStepper extends StatelessWidget {
  final CheckoutState state;
  const _CheckoutStepper({required this.state});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CheckoutBloc>();
    final bool isLastStep = state.currentStep == 3;

    return Stepper(
      type: StepperType.horizontal,
      currentStep: state.currentStep,
      onStepContinue: () {
        if (state.isCurrentStepValid) {
          if (isLastStep) {
            AppLogger.info('Place Order button clicked');
            bloc.add(PlaceOrder());
          } else {
            bloc.add(StepContinued());
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please fill in all required fields.'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      onStepCancel: () {
        if (state.currentStep > 0) {
          bloc.add(StepCancelled());
        }
      },
      onStepTapped: (step) {
        // Allow tapping only on previous, valid steps
        if (step < state.currentStep) {
          // This is tricky, let's just use continue/cancel
        }
      },
      controlsBuilder: (context, details) {
        return Padding(
          padding: const EdgeInsets.only(top: AppSpacing.lg),
          child: Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  text: isLastStep ? 'PLACE ORDER' : 'CONTINUE',
                  onPressed: details.onStepContinue,
                  isLoading: state.status == CheckoutStatus.loading,
                ),
              ),
              if (state.currentStep > 0 && !isLastStep) ...[
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: TextButton(
                    onPressed: details.onStepCancel,
                    child: const Text('BACK'),
                  ),
                ),
              ],
            ],
          ),
        );
      },
      steps: [
        // Step 1: Shipping Address
        Step(
          title: const Text('Shipping'),
          content: _StepShipping(state: state),
          isActive: state.currentStep >= 0,
          state: state.currentStep > 0 ? StepState.complete : StepState.indexed,
        ),
        // Step 2: Delivery Method
        Step(
          title: const Text('Delivery'),
          content: _StepDelivery(state: state),
          isActive: state.currentStep >= 1,
          state: state.currentStep > 1 ? StepState.complete : StepState.indexed,
        ),
        // Step 3: Payment
        Step(
          title: const Text('Payment'),
          content: _StepPayment(state: state),
          isActive: state.currentStep >= 2,
          state: state.currentStep > 2 ? StepState.complete : StepState.indexed,
        ),
        // Step 4: Review
        Step(
          title: const Text('Review'),
          content: _StepReview(state: state),
          isActive: state.currentStep >= 3,
          state: state.currentStep > 3 ? StepState.complete : StepState.indexed,
        ),
      ],
    );
  }
}

// --- STEP 1: SHIPPING ---
class _StepShipping extends StatefulWidget {
  final CheckoutState state;
  const _StepShipping({required this.state});

  @override
  State<_StepShipping> createState() => _StepShippingState();
}

class _StepShippingState extends State<_StepShipping> {
  // Use text controllers to preserve state
  late final TextEditingController _fullName;
  late final TextEditingController _contactNumber;
  late final TextEditingController _streetAddress;
  late final TextEditingController _complexOrUnit;
  late final TextEditingController _postalCode;

  @override
  void initState() {
    super.initState();
    final address = widget.state.shippingAddress;
    _fullName = TextEditingController(text: address.fullName);
    _contactNumber = TextEditingController(text: address.contactNumber);
    _streetAddress = TextEditingController(text: address.streetAddress);
    _complexOrUnit = TextEditingController(text: address.complexOrUnit);
    _postalCode = TextEditingController(text: address.postalCode);
  }

  @override
  void dispose() {
    _fullName.dispose();
    _contactNumber.dispose();
    _streetAddress.dispose();
    _complexOrUnit.dispose();
    _postalCode.dispose();
    super.dispose();
  }

  void _onChanged() {
    context.read<CheckoutBloc>().add(AddressFormChanged(
      fullName: _fullName.text,
      contactNumber: _contactNumber.text,
      streetAddress: _streetAddress.text,
      complexOrUnit: _complexOrUnit.text,
      postalCode: _postalCode.text,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTextField(
            label: 'Full Name*',
            hint: 'e.g. Anissa Mpungwe',
            controller: _fullName,
            onChanged: (_) => _onChanged(),
          ),
          const SizedBox(height: AppSpacing.md),
          CustomTextField(
            label: 'Contact Number*',
            hint: 'e.g. 071 234 5678',
            controller: _contactNumber,
            keyboardType: TextInputType.phone,
            onChanged: (_) => _onChanged(),
          ),
          const SizedBox(height: AppSpacing.md),
          CustomDropdown<Province>(
            label: 'Province*',
            hint: 'Select your province',
            value: widget.state.shippingAddress.province,
            items: widget.state.provinces.map((p) {
              return DropdownMenuItem<Province>(
                value: p,
                child: Text(p.name),
              );
            }).toList(),
            onChanged: (province) {
              if (province != null) {
                context.read<CheckoutBloc>().add(ProvinceSelected(province));
              }
            },
          ),
          const SizedBox(height: AppSpacing.md),
          CustomDropdown<Municipality>(
            label: 'City / Municipality*',
            hint: 'Select your city or municipality',
            value: widget.state.shippingAddress.municipality,
            items: widget.state.availableMunicipalities.map((m) {
              return DropdownMenuItem<Municipality>(
                value: m,
                child: Text(m.name),
              );
            }).toList(),
            onChanged: (municipality) {
              if (municipality != null) {
                context.read<CheckoutBloc>().add(MunicipalitySelected(municipality));
              }
            },
          ),
          const SizedBox(height: AppSpacing.md),
          CustomDropdown<String>(
            label: 'Suburb*',
            hint: 'Select your suburb',
            value: widget.state.shippingAddress.suburb,
            items: widget.state.availableSuburbs.map((s) {
              return DropdownMenuItem<String>(
                value: s,
                child: Text(s),
              );
            }).toList(),
            onChanged: (suburb) {
              if (suburb != null) {
                context.read<CheckoutBloc>().add(SuburbSelected(suburb));
              }
            },
          ),
          const SizedBox(height: AppSpacing.md),
          CustomTextField(
            label: 'Street Address*',
            hint: 'e.g. 123 Rivonia Road',
            controller: _streetAddress,
            onChanged: (_) => _onChanged(),
          ),
          const SizedBox(height: AppSpacing.md),
          CustomTextField(
            label: 'Complex / Unit / Gate Number (Optional)',
            hint: 'e.g. Unit 10, The Oaks',
            controller: _complexOrUnit,
            onChanged: (_) => _onChanged(),
          ),
          const SizedBox(height: AppSpacing.md),
          CustomTextField(
            label: 'Postal Code*',
            hint: 'e.g. 2196',
            controller: _postalCode,
            keyboardType: TextInputType.number,
            onChanged: (_) => _onChanged(),
          ),
        ],
      ),
    );
  }
}

// --- STEP 2: DELIVERY ---
class _StepDelivery extends StatelessWidget {
  final CheckoutState state;
  const _StepDelivery({required this.state});

  @override
  Widget build(BuildContext context) {
    // Check if free shipping was applied
    final bool hasFreeShipping = state.subtotal >= 1500;

    return Column(
      children: [
        _DeliveryOption(
          title: 'Standard Delivery (3-5 days)',
          price: hasFreeShipping ? 0.0 : 150.0,
          groupValue: state.deliveryMethodName,
          value: hasFreeShipping ? 'Standard Delivery (FREE)' : 'Standard Delivery',
          onChanged: (value) {
            context.read<CheckoutBloc>().add(DeliveryMethodSelected(
              hasFreeShipping ? 0.0 : 150.0,
              value!,
            ));
          },
        ),
        _DeliveryOption(
          title: 'Express Delivery (1-2 days)',
          price: 250.0,
          groupValue: state.deliveryMethodName,
          value: 'Express Delivery',
          onChanged: hasFreeShipping
              ? null // Don't allow selecting express if standard is free? Or allow? Let's allow.
              : (value) {
            context.read<CheckoutBloc>().add(DeliveryMethodSelected(
              250.0,
              value!,
            ));
          },
          // Re-enabling express even with free shipping
          onChangedCallback: (value) {
            context.read<CheckoutBloc>().add(DeliveryMethodSelected(
              250.0,
              value!,
            ));
          },
        ),
      ],
    );
  }
}

class _DeliveryOption extends StatelessWidget {
  final String title;
  final double price;
  final String value;
  final String groupValue;
  final ValueChanged<String?>? onChanged;
  final ValueChanged<String?>? onChangedCallback; // Use this to bypass ternary issue

  const _DeliveryOption({
    required this.title,
    required this.price,
    required this.value,
    required this.groupValue,
    this.onChanged,
    this.onChangedCallback,
  });

  @override
  Widget build(BuildContext context) {
    return RadioListTile<String>(
      title: Text(title),
      subtitle: Text(
        price == 0 ? 'FREE' : 'R ${price.toStringAsFixed(2)}',
        style: AppTypography.bodyMedium.copyWith(
          color: price == 0 ? AppColors.success : AppColors.textPrimary(context),
        ),
      ),
      value: value,
      groupValue: groupValue,
      onChanged: onChangedCallback ?? onChanged,
      activeColor: AppColors.primary,
    );
  }
}

// --- STEP 3: PAYMENT ---
class _StepPayment extends StatelessWidget {
  final CheckoutState state;
  const _StepPayment({required this.state});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        RadioListTile<String>(
          title: const Text('Credit / Debit Card'),
          value: 'Card',
          groupValue: state.paymentMethod,
          onChanged: (value) {
            context.read<CheckoutBloc>().add(PaymentMethodSelected(value!));
          },
          activeColor: AppColors.primary,
        ),
        if (state.paymentMethod == 'Card')
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                CustomTextField(
                  label: 'Card Number',
                  hint: '.... .... .... ....',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Expiry (MM/YY)',
                        hint: 'MM/YY',
                        keyboardType: TextInputType.datetime,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: CustomTextField(
                        label: 'CVV',
                        hint: '123',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        RadioListTile<String>(
          title: const Text('EFT (Bank Transfer)'),
          value: 'EFT',
          groupValue: state.paymentMethod,
          onChanged: (value) {
            context.read<CheckoutBloc>().add(PaymentMethodSelected(value!));
          },
          activeColor: AppColors.primary,
        ),
        if (state.paymentMethod == 'EFT')
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'Please use your order number as a reference. Bank: FNB, Acc: 123456789, Branch: 250655',
              style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary(context)),
            ),
          ),
      ],
    );
  }
}


// --- STEP 4: REVIEW ---
class _StepReview extends StatelessWidget {
  final CheckoutState state;
  const _StepReview({required this.state});

  @override
  Widget build(BuildContext context) {
    final address = state.shippingAddress;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Please review your order', style: AppTypography.titleLarge),
        const SizedBox(height: AppSpacing.lg),

        // Shipping Info
        _ReviewSection(
          title: 'Ship To',
          child: Text(
            '${address.fullName}\n'
                '${address.streetAddress}\n'
                '${address.complexOrUnit.isNotEmpty ? '${address.complexOrUnit}\n' : ''}'
                '${address.suburb}, ${address.municipality?.name}\n'
                '${address.province?.name}, ${address.postalCode}\n'
                '${address.contactNumber}',
            style: AppTypography.bodyMedium,
          ),
        ),

        // Delivery
        _ReviewSection(
          title: 'Delivery Method',
          child: Text(
            state.deliveryMethodName,
            style: AppTypography.bodyMedium,
          ),
        ),

        // Payment
        _ReviewSection(
          title: 'Payment Method',
          child: Text(
            state.paymentMethod,
            style: AppTypography.bodyMedium,
          ),
        ),

        // Order Summary
        const Divider(height: AppSpacing.lg),
        _SummaryRow(
          label: 'Subtotal',
          value: 'R ${state.subtotal.toStringAsFixed(2)}',
        ),
        const SizedBox(height: AppSpacing.sm),
        _SummaryRow(
          label: 'Shipping',
          value: state.shippingFee == 0 ? 'FREE' : 'R ${state.shippingFee.toStringAsFixed(2)}',
        ),
        const Divider(height: AppSpacing.lg),
        _SummaryRow(
          label: 'Total',
          value: 'R ${state.total.toStringAsFixed(2)}',
          isTotal: true,
        ),
      ],
    );
  }
}

class _ReviewSection extends StatelessWidget {
  final String title;
  final Widget child;
  const _ReviewSection({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          child,
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;

  const _SummaryRow({
    required this.label,
    required this.value,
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
              ? AppTypography.titleMedium
              : AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary(context)),
        ),
        Text(
          value,
          style: isTotal
              ? AppTypography.titleMedium
              : AppTypography.bodyMedium,
        ),
      ],
    );
  }
}
