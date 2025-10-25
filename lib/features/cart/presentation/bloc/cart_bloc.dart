import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import '../../../../core/utils/logger/app_logger.dart';
import '../../../products/data/repositories/product_repository.dart';

part 'cart_event.dart';
part 'cart_state.dart';

// Bloc
class CartBloc extends HydratedBloc<CartEvent, CartState> {
  final ProductsRepository productsRepository;

  CartBloc({required this.productsRepository}) : super(const CartState()) {
    on<AddToCart>(_onAddToCart);
    on<RemoveFromCart>(_onRemoveFromCart);
    on<UpdateQuantity>(_onUpdateQuantity);
    on<ClearCart>(_onClearCart);
    on<LoadCartProducts>(_onLoadCartProducts);
  }

  Future<void> _onAddToCart(AddToCart event, Emitter<CartState> emit) async {
    AppLogger.info('🛒 Cart: Adding product ${event.productId}');

    final updatedItems = Map<String, int>.from(state.items);
    updatedItems[event.productId] = (updatedItems[event.productId] ?? 0) + event.quantity;

    emit(state.copyWith(items: updatedItems));

    // Recalculate totals
    add(const LoadCartProducts());
  }

  Future<void> _onRemoveFromCart(RemoveFromCart event, Emitter<CartState> emit) async {
    AppLogger.info('🛒 Cart: Removing product ${event.productId}');

    final updatedItems = Map<String, int>.from(state.items);
    updatedItems.remove(event.productId);

    emit(state.copyWith(items: updatedItems));

    // Recalculate totals
    add(const LoadCartProducts());
  }

  Future<void> _onUpdateQuantity(UpdateQuantity event, Emitter<CartState> emit) async {
    AppLogger.info('🛒 Cart: Updating ${event.productId} to ${event.quantity}');

    final updatedItems = Map<String, int>.from(state.items);

    if (event.quantity <= 0) {
      updatedItems.remove(event.productId);
    } else {
      updatedItems[event.productId] = event.quantity;
    }

    emit(state.copyWith(items: updatedItems));

    // Recalculate totals
    add(const LoadCartProducts());
  }

  Future<void> _onClearCart(ClearCart event, Emitter<CartState> emit) async {
    AppLogger.info('🛒 Cart: Clearing cart');
    emit(const CartState());
  }

  Future<void> _onLoadCartProducts(LoadCartProducts event, Emitter<CartState> emit) async {
    try {
      if (state.items.isEmpty) {
        emit(state.copyWith(
          products: [],
          subtotal: 0.0,
          shipping: 0.0,
          total: 0.0,
        ));
        return;
      }

      // Load all products
      final allProducts = await productsRepository.getProducts();

      // Filter to only products in cart
      final cartProducts = allProducts
          .where((product) => state.items.containsKey(product.id))
          .toList();

      // Calculate subtotal
      double subtotal = 0.0;
      for (var product in cartProducts) {
        final quantity = state.items[product.id] ?? 0;
        subtotal += product.price * quantity;
      }

      // Calculate shipping (free over R1500)
      final shipping = subtotal >= 1500.0 ? 0.0 : 99.0;

      // Calculate total
      final total = subtotal + shipping;

      AppLogger.debug('🛒 Cart: Subtotal=R$subtotal, Shipping=R$shipping, Total=R$total');

      emit(state.copyWith(
        products: cartProducts,
        subtotal: subtotal,
        shipping: shipping,
        total: total,
      ));
    } catch (e) {
      AppLogger.error('🛒 Cart: Failed to load products', e);
    }
  }

  @override
  CartState? fromJson(Map<String, dynamic> json) {
    final state = CartState.fromJson(json);
    // Trigger product loading after hydration
    Future.microtask(() => add(const LoadCartProducts()));
    return state;
  }

  @override
  Map<String, dynamic>? toJson(CartState state) {
    return state.toJson();
  }
}