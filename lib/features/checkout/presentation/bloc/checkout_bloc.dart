import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/utils/logger/app_logger.dart';
import '../../data/models/address_models.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';

part 'checkout_event.dart';
part 'checkout_state.dart';

class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  final CartBloc cartBloc;

  CheckoutBloc({required this.cartBloc}) : super(CheckoutState.initial()) {
    on<LoadCheckoutData>(_onLoadCheckoutData);
    on<ProvinceSelected>(_onProvinceSelected);
    on<MunicipalitySelected>(_onMunicipalitySelected);
    on<SuburbSelected>(_onSuburbSelected);
    on<AddressFormChanged>(_onAddressFormChanged);
    on<DeliveryMethodSelected>(_onDeliveryMethodSelected);
    on<PaymentMethodSelected>(_onPaymentMethodSelected);
    on<StepContinued>(_onStepContinued);
    on<StepCancelled>(_onStepCancelled);
    on<PlaceOrder>(_onPlaceOrder);
  }

  Future<void> _onLoadCheckoutData(
      LoadCheckoutData event,
      Emitter<CheckoutState> emit,
      ) async {
    AppLogger.info('💳 Checkout: Loading checkout data');
    emit(state.copyWith(status: CheckoutStatus.loading));

    try {
      final addressData = await AddressData.loadFromAsset();
      AppLogger.info('💳 Checkout: Loaded ${addressData.provinces.length} provinces');

      // Check for free shipping
      final double subtotal = event.subtotal;
      final double shippingFee = (subtotal >= 1500) ? 0.0 : -1; // -1 = not selected
      final String deliveryMethodName = (subtotal >= 1500) ? 'Standard Delivery (FREE)' : '';
      final double total = (subtotal >= 1500) ? subtotal : subtotal;

      emit(state.copyWith(
        status: CheckoutStatus.loaded,
        provinces: addressData.provinces,
        subtotal: subtotal,
        shippingFee: shippingFee,
        deliveryMethodName: deliveryMethodName,
        total: total,
      ));

      AppLogger.debug('💳 Checkout: Subtotal=R$subtotal, Free shipping=${subtotal >= 1500}');
    } catch (e) {
      AppLogger.error('💳 Checkout: Failed to load address data', e);
      emit(state.copyWith(
        status: CheckoutStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  void _onProvinceSelected(
      ProvinceSelected event,
      Emitter<CheckoutState> emit,
      ) {
    AppLogger.info('💳 Checkout: Province selected: ${event.province.name}');
    emit(state.copyWith(
      shippingAddress: state.shippingAddress.copyWith(
        province: event.province,
        municipality: null,
        suburb: null,
      ),
      availableMunicipalities: event.province.municipalities,
      availableSuburbs: const [],
    ));
  }

  void _onMunicipalitySelected(
      MunicipalitySelected event,
      Emitter<CheckoutState> emit,
      ) {
    AppLogger.info('💳 Checkout: Municipality selected: ${event.municipality.name}');
    emit(state.copyWith(
      shippingAddress: state.shippingAddress.copyWith(
        municipality: event.municipality,
        suburb: null,
      ),
      availableSuburbs: event.municipality.suburbs,
    ));
  }

  void _onSuburbSelected(
      SuburbSelected event,
      Emitter<CheckoutState> emit,
      ) {
    AppLogger.info('💳 Checkout: Suburb selected: ${event.suburb}');
    emit(state.copyWith(
      shippingAddress: state.shippingAddress.copyWith(suburb: event.suburb),
    ));
  }

  void _onAddressFormChanged(
      AddressFormChanged event,
      Emitter<CheckoutState> emit,
      ) {
    emit(state.copyWith(
      shippingAddress: state.shippingAddress.copyWith(
        fullName: event.fullName,
        contactNumber: event.contactNumber,
        streetAddress: event.streetAddress,
        complexOrUnit: event.complexOrUnit,
        postalCode: event.postalCode,
      ),
    ));
  }

  void _onDeliveryMethodSelected(
      DeliveryMethodSelected event,
      Emitter<CheckoutState> emit,
      ) {
    AppLogger.info('💳 Checkout: Delivery method: ${event.methodName} (R${event.shippingFee})');
    emit(state.copyWith(
      shippingFee: event.shippingFee,
      deliveryMethodName: event.methodName,
      total: state.subtotal + event.shippingFee,
    ));
  }

  void _onPaymentMethodSelected(
      PaymentMethodSelected event,
      Emitter<CheckoutState> emit,
      ) {
    AppLogger.info('💳 Checkout: Payment method: ${event.paymentMethod}');
    emit(state.copyWith(paymentMethod: event.paymentMethod));
  }

  void _onStepContinued(
      StepContinued event,
      Emitter<CheckoutState> emit,
      ) {
    if (state.isCurrentStepValid && state.currentStep < 3) {
      AppLogger.info('💳 Checkout: Moving to step ${state.currentStep + 1}');
      emit(state.copyWith(currentStep: state.currentStep + 1));
    } else {
      AppLogger.warning('💳 Checkout: Cannot continue - step validation failed');
    }
  }

  void _onStepCancelled(
      StepCancelled event,
      Emitter<CheckoutState> emit,
      ) {
    if (state.currentStep > 0) {
      AppLogger.info('💳 Checkout: Going back to step ${state.currentStep - 1}');
      emit(state.copyWith(currentStep: state.currentStep - 1));
    }
  }

  Future<void> _onPlaceOrder(
      PlaceOrder event,
      Emitter<CheckoutState> emit,
      ) async {
    emit(state.copyWith(status: CheckoutStatus.loading));
    AppLogger.info('💳 Checkout: Placing order...');
    AppLogger.debug('💳 Address: ${state.shippingAddress.streetAddress}, ${state.shippingAddress.suburb}');
    AppLogger.debug('💳 Total: R ${state.total.toStringAsFixed(2)}');
    AppLogger.debug('💳 Payment: ${state.paymentMethod}');

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      // Clear the cart
      cartBloc.add(const ClearCart());

      // Emit success state
      emit(state.copyWith(status: CheckoutStatus.orderPlaced));
      AppLogger.info('💳 Checkout: Order placed successfully! 🎉');
    } catch (e) {
      AppLogger.error('💳 Checkout: Failed to place order', e);
      emit(state.copyWith(
        status: CheckoutStatus.error,
        errorMessage: 'Failed to place order: ${e.toString()}',
      ));
    }
  }
}