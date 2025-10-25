part of 'cart_bloc.dart';

class CartState extends Equatable {
  final Map<String, int> items; // productId -> quantity
  final List<dynamic> products; // Actual product objects
  final double subtotal;
  final double shipping;
  final double total;

  const CartState({
    this.items = const {},
    this.products = const [],
    this.subtotal = 0.0,
    this.shipping = 0.0,
    this.total = 0.0,
  });

  int get itemCount => items.values.fold(0, (sum, qty) => sum + qty);

  bool get isEmpty => items.isEmpty;
  bool get isNotEmpty => items.isNotEmpty;

  bool get hasFreeShipping => subtotal >= 1500.0;

  @override
  List<Object?> get props => [items, products, subtotal, shipping, total];

  CartState copyWith({
    Map<String, int>? items,
    List<dynamic>? products,
    double? subtotal,
    double? shipping,
    double? total,
  }) {
    return CartState(
      items: items ?? this.items,
      products: products ?? this.products,
      subtotal: subtotal ?? this.subtotal,
      shipping: shipping ?? this.shipping,
      total: total ?? this.total,
    );
  }

  Map<String, dynamic> toJson() {
    // We only save the items. Products and totals are recalculated on load.
    return {
      'items': items,
    };
  }

  factory CartState.fromJson(Map<String, dynamic> json) {
    // We only load the items. Products and totals will be recalculated.
    return CartState(
      items: Map<String, int>.from(json['items'] ?? {}),
      products: [], // Will be loaded by LoadCartProducts event
      subtotal: 0.0, // Will be recalculated
      shipping: 0.0, // Will be recalculated
      total: 0.0, // Will be recalculated
    );
  }
}