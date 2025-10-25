import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/models/product_model.dart';
import '../../data/repositories/product_repository.dart';


// Events
abstract class ProductDetailEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadProductDetail extends ProductDetailEvent {
  final String productId;
  LoadProductDetail(this.productId);

  @override
  List<Object?> get props => [productId];
}

class SelectSize extends ProductDetailEvent {
  final String size;
  SelectSize(this.size);

  @override
  List<Object?> get props => [size];
}

class SelectColor extends ProductDetailEvent {
  final String color;
  SelectColor(this.color);

  @override
  List<Object?> get props => [color];
}

// States
abstract class ProductDetailState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ProductDetailInitial extends ProductDetailState {}

class ProductDetailLoading extends ProductDetailState {}

class ProductDetailLoaded extends ProductDetailState {
  final Product product;
  final String? selectedSize;
  final String? selectedColor;

  ProductDetailLoaded({
    required this.product,
    this.selectedSize,
    this.selectedColor,
  });

  @override
  List<Object?> get props => [product, selectedSize, selectedColor];

  ProductDetailLoaded copyWith({
    Product? product,
    String? selectedSize,
    String? selectedColor,
  }) {
    return ProductDetailLoaded(
      product: product ?? this.product,
      selectedSize: selectedSize ?? this.selectedSize,
      selectedColor: selectedColor ?? this.selectedColor,
    );
  }
}

class ProductDetailError extends ProductDetailState {
  final String message;
  ProductDetailError(this.message);

  @override
  List<Object?> get props => [message];
}

// Bloc
class ProductDetailBloc extends Bloc<ProductDetailEvent, ProductDetailState> {
  final ProductsRepository repository;

  ProductDetailBloc({required this.repository}) : super(ProductDetailInitial()) {
    on<LoadProductDetail>(_onLoadProductDetail);
    on<SelectSize>(_onSelectSize);
    on<SelectColor>(_onSelectColor);
  }

  Future<void> _onLoadProductDetail(
      LoadProductDetail event,
      Emitter<ProductDetailState> emit,
      ) async {
    emit(ProductDetailLoading());

    try {
      final product = await repository.getProductById(event.productId);

      if (product == null) {
        emit(ProductDetailError('Product not found'));
        return;
      }

      emit(ProductDetailLoaded(
        product: product,
        selectedSize: product.sizes.isNotEmpty ? product.sizes.first : null,
        selectedColor: product.colors.isNotEmpty ? product.colors.first : null,
      ));
    } catch (e) {
      emit(ProductDetailError(e.toString()));
    }
  }

  void _onSelectSize(SelectSize event, Emitter<ProductDetailState> emit) {
    if (state is ProductDetailLoaded) {
      final currentState = state as ProductDetailLoaded;
      emit(currentState.copyWith(selectedSize: event.size));
    }
  }

  void _onSelectColor(SelectColor event, Emitter<ProductDetailState> emit) {
    if (state is ProductDetailLoaded) {
      final currentState = state as ProductDetailLoaded;
      emit(currentState.copyWith(selectedColor: event.color));
    }
  }
}