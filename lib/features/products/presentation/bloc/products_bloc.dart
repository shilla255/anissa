import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/models/product_model.dart';
import '../../data/models/category_model.dart';
import '../../data/repositories/product_repository.dart';


// Events
abstract class ProductsEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadProducts extends ProductsEvent {}

class FilterByCategory extends ProductsEvent {
  final String categoryName;
  FilterByCategory(this.categoryName);

  @override
  List<Object?> get props => [categoryName];
}

class SearchProducts extends ProductsEvent {
  final String query;
  SearchProducts(this.query);

  @override
  List<Object?> get props => [query];
}

class SortProducts extends ProductsEvent {
  final String sortBy;
  SortProducts(this.sortBy);

  @override
  List<Object?> get props => [sortBy];
}

// States
abstract class ProductsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ProductsInitial extends ProductsState {}

class ProductsLoading extends ProductsState {}

class ProductsLoaded extends ProductsState {
  final List<Product> products;
  final List<Product> displayedProducts;
  final List<Category> categories;
  final String selectedCategory;
  final String searchQuery;
  final String sortBy;

  ProductsLoaded({
    required this.products,
    required this.displayedProducts,
    required this.categories,
    this.selectedCategory = 'All',
    this.searchQuery = '',
    this.sortBy = 'name',
  });

  @override
  List<Object?> get props => [
    products,
    displayedProducts,
    categories,
    selectedCategory,
    searchQuery,
    sortBy,
  ];

  ProductsLoaded copyWith({
    List<Product>? products,
    List<Product>? displayedProducts,
    List<Category>? categories,
    String? selectedCategory,
    String? searchQuery,
    String? sortBy,
  }) {
    return ProductsLoaded(
      products: products ?? this.products,
      displayedProducts: displayedProducts ?? this.displayedProducts,
      categories: categories ?? this.categories,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      sortBy: sortBy ?? this.sortBy,
    );
  }
}

class ProductsError extends ProductsState {
  final String message;
  ProductsError(this.message);

  @override
  List<Object?> get props => [message];
}

// Bloc
class ProductsBloc extends Bloc<ProductsEvent, ProductsState> {
  final ProductsRepository repository;

  ProductsBloc({required this.repository}) : super(ProductsInitial()) {
    on<LoadProducts>(_onLoadProducts);
    on<FilterByCategory>(_onFilterByCategory);
    on<SearchProducts>(_onSearchProducts);
    on<SortProducts>(_onSortProducts);
  }

  Future<void> _onLoadProducts(LoadProducts event, Emitter<ProductsState> emit) async {
    emit(ProductsLoading());

    try {
      final products = await repository.getProducts();
      final categories = await repository.getCategories();

      emit(ProductsLoaded(
        products: products,
        displayedProducts: products,
        categories: categories,
      ));
    } catch (e) {
      emit(ProductsError(e.toString()));
    }
  }

  Future<void> _onFilterByCategory(
      FilterByCategory event,
      Emitter<ProductsState> emit,
      ) async {
    if (state is ProductsLoaded) {
      final currentState = state as ProductsLoaded;

      try {
        final filtered = await repository.getProductsByCategory(event.categoryName);
        final sorted = _sortProducts(filtered, currentState.sortBy);

        emit(currentState.copyWith(
          selectedCategory: event.categoryName,
          displayedProducts: sorted,
          searchQuery: '',
        ));
      } catch (e) {
        emit(ProductsError(e.toString()));
      }
    }
  }

  Future<void> _onSearchProducts(SearchProducts event, Emitter<ProductsState> emit) async {
    if (state is ProductsLoaded) {
      final currentState = state as ProductsLoaded;

      try {
        if (event.query.isEmpty) {
          final filtered = await repository.getProductsByCategory(currentState.selectedCategory);
          final sorted = _sortProducts(filtered, currentState.sortBy);

          emit(currentState.copyWith(
            displayedProducts: sorted,
            searchQuery: '',
          ));
        } else {
          final results = await repository.searchProducts(event.query);
          final sorted = _sortProducts(results, currentState.sortBy);

          emit(currentState.copyWith(
            displayedProducts: sorted,
            searchQuery: event.query,
          ));
        }
      } catch (e) {
        emit(ProductsError(e.toString()));
      }
    }
  }

  void _onSortProducts(SortProducts event, Emitter<ProductsState> emit) {
    if (state is ProductsLoaded) {
      final currentState = state as ProductsLoaded;
      final sorted = _sortProducts(currentState.displayedProducts, event.sortBy);

      emit(currentState.copyWith(
        displayedProducts: sorted,
        sortBy: event.sortBy,
      ));
    }
  }

  List<Product> _sortProducts(List<Product> products, String sortBy) {
    final sorted = List<Product>.from(products);

    switch (sortBy) {
      case 'price_low':
        sorted.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_high':
        sorted.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'rating':
        sorted.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'newest':
        sorted.sort((a, b) => b.isNew ? 1 : -1);
        break;
      case 'name':
      default:
        sorted.sort((a, b) => a.name.compareTo(b.name));
        break;
    }

    return sorted;
  }
}