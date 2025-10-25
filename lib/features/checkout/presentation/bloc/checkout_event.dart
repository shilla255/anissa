part of 'checkout_bloc.dart';

abstract class CheckoutEvent extends Equatable {
  const CheckoutEvent();

  @override
  List<Object?> get props => [];
}

// 1. Triggered when the page is first loaded
class LoadCheckoutData extends CheckoutEvent {
  final double subtotal;
  const LoadCheckoutData(this.subtotal);
}

// 2. Triggered when user selects a province
class ProvinceSelected extends CheckoutEvent {
  final Province province;
  const ProvinceSelected(this.province);

  @override
  List<Object?> get props => [province];
}

// 3. Triggered when user selects a municipality
class MunicipalitySelected extends CheckoutEvent {
  final Municipality municipality;
  const MunicipalitySelected(this.municipality);

  @override
  List<Object?> get props => [municipality];
}

// 4. Triggered when user selects a suburb
class SuburbSelected extends CheckoutEvent {
  final String suburb;
  const SuburbSelected(this.suburb);

  @override
  List<Object?> get props => [suburb];
}

// 5. Triggered when any text field changes
class AddressFormChanged extends CheckoutEvent {
  final String fullName;
  final String contactNumber;
  final String streetAddress;
  final String complexOrUnit;
  final String postalCode;

  const AddressFormChanged({
    required this.fullName,
    required this.contactNumber,
    required this.streetAddress,
    required this.complexOrUnit,
    required this.postalCode,
  });
}

// 6. Triggered when user selects a delivery method
class DeliveryMethodSelected extends CheckoutEvent {
  final double shippingFee;
  final String methodName;
  const DeliveryMethodSelected(this.shippingFee, this.methodName);

  @override
  List<Object?> get props => [shippingFee, methodName];
}

// 7. Triggered when user selects a payment method
class PaymentMethodSelected extends CheckoutEvent {
  final String paymentMethod;
  const PaymentMethodSelected(this.paymentMethod);

  @override
  List<Object?> get props => [paymentMethod];
}

// 8. Triggered when user clicks "Continue"
class StepContinued extends CheckoutEvent {}

// 9. Triggered when user clicks "Back"
class StepCancelled extends CheckoutEvent {}

// 10. Triggered on the final "Place Order" button
class PlaceOrder extends CheckoutEvent {}
