part of 'checkout_bloc.dart';

enum CheckoutStatus { initial, loading, loaded, error, orderPlaced }

class CheckoutState extends Equatable {
  final CheckoutStatus status;
  final int currentStep;
  final String errorMessage;

  // Address data
  final List<Province> provinces;
  final List<Municipality> availableMunicipalities;
  final List<String> availableSuburbs;

  // Form data
  final ShippingAddress shippingAddress;
  final String deliveryMethodName;
  final String paymentMethod;

  // Order totals
  final double subtotal;
  final double shippingFee;
  final double total;

  const CheckoutState({
    required this.status,
    required this.currentStep,
    required this.errorMessage,
    required this.provinces,
    required this.availableMunicipalities,
    required this.availableSuburbs,
    required this.shippingAddress,
    required this.deliveryMethodName,
    required this.paymentMethod,
    required this.subtotal,
    required this.shippingFee,
    required this.total,
  });

  // Factory for initial state
  factory CheckoutState.initial() {
    return CheckoutState(
      status: CheckoutStatus.initial,
      currentStep: 0,
      errorMessage: '',
      provinces: const [],
      availableMunicipalities: const [],
      availableSuburbs: const [],
      shippingAddress: ShippingAddress(),
      deliveryMethodName: '',
      paymentMethod: '',
      subtotal: 0.0,
      shippingFee: -1,
      total: 0.0,
    );
  }

  // Helper to check if current step's form is valid
  bool get isCurrentStepValid {
    switch (currentStep) {
      case 0: // Shipping Address
        return shippingAddress.fullName.isNotEmpty &&
            shippingAddress.contactNumber.isNotEmpty &&
            shippingAddress.streetAddress.isNotEmpty &&
            shippingAddress.postalCode.isNotEmpty &&
            shippingAddress.province != null &&
            shippingAddress.municipality != null &&
            shippingAddress.suburb != null;
      case 1: // Delivery Method
        return shippingFee != -1;
      case 2: // Payment Method
        return paymentMethod.isNotEmpty;
      case 3: // Review
        return true;
      default:
        return false;
    }
  }

  CheckoutState copyWith({
    CheckoutStatus? status,
    int? currentStep,
    String? errorMessage,
    List<Province>? provinces,
    List<Municipality>? availableMunicipalities,
    List<String>? availableSuburbs,
    ShippingAddress? shippingAddress,
    String? deliveryMethodName,
    String? paymentMethod,
    double? subtotal,
    double? shippingFee,
    double? total,
  }) {
    return CheckoutState(
      status: status ?? this.status,
      currentStep: currentStep ?? this.currentStep,
      errorMessage: errorMessage ?? this.errorMessage,
      provinces: provinces ?? this.provinces,
      availableMunicipalities: availableMunicipalities ?? this.availableMunicipalities,
      availableSuburbs: availableSuburbs ?? this.availableSuburbs,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      deliveryMethodName: deliveryMethodName ?? this.deliveryMethodName,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      subtotal: subtotal ?? this.subtotal,
      shippingFee: shippingFee ?? this.shippingFee,
      total: total ?? this.total,
    );
  }

  @override
  List<Object?> get props => [
    status,
    currentStep,
    errorMessage,
    provinces,
    availableMunicipalities,
    availableSuburbs,
    shippingAddress,
    deliveryMethodName,
    paymentMethod,
    subtotal,
    shippingFee,
    total,
  ];
}