import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../products/data/models/category_model.dart';
import '../../../products/data/models/product_model.dart';
import '../../../products/data/repositories/product_repository.dart';


// Events
abstract class HomeEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadHomeData extends HomeEvent {}

class SelectCategory extends HomeEvent {
  final String categoryName;
  SelectCategory(this.categoryName);

  @override
  List<Object?> get props => [categoryName];
}

// States
abstract class HomeState extends Equatable {
  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final List<Product> featuredProducts;
  final List<Product> newArrivals;
  final List<Category> categories;
  final String selectedCategory;
  final List<Product> filteredProducts;

  HomeLoaded({
    required this.featuredProducts,
    required this.newArrivals,
    required this.categories,
    required this.selectedCategory,
    required this.filteredProducts,
  });

  @override
  List<Object?> get props => [
    featuredProducts,
    newArrivals,
    categories,
    selectedCategory,
    filteredProducts,
  ];

  HomeLoaded copyWith({
    List<Product>? featuredProducts,
    List<Product>? newArrivals,
    List<Category>? categories,
    String? selectedCategory,
    List<Product>? filteredProducts,
  }) {
    return HomeLoaded(
      featuredProducts: featuredProducts ?? this.featuredProducts,
      newArrivals: newArrivals ?? this.newArrivals,
      categories: categories ?? this.categories,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      filteredProducts: filteredProducts ?? this.filteredProducts,
    );
  }
}

class HomeError extends HomeState {
  final String message;
  HomeError(this.message);

  @override
  List<Object?> get props => [message];
}

// Bloc
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final ProductsRepository repository;

  HomeBloc({required this.repository}) : super(HomeInitial()) {
    on<LoadHomeData>(_onLoadHomeData);
    on<SelectCategory>(_onSelectCategory);
  }

  Future<void> _onLoadHomeData(LoadHomeData event, Emitter<HomeState> emit) async {
    emit(HomeLoading());

    try {
      final featured = await repository.getFeaturedProducts();
      final newArrivals = await repository.getNewArrivals();
      final categories = await repository.getCategories();
      final allProducts = await repository.getProducts();

      emit(HomeLoaded(
        featuredProducts: featured,
        newArrivals: newArrivals,
        categories: categories,
        selectedCategory: 'All',
        filteredProducts: allProducts,
      ));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  Future<void> _onSelectCategory(SelectCategory event, Emitter<HomeState> emit) async {
    if (state is HomeLoaded) {
      final currentState = state as HomeLoaded;

      try {
        final filtered = await repository.getProductsByCategory(event.categoryName);

        emit(currentState.copyWith(
          selectedCategory: event.categoryName,
          filteredProducts: filtered,
        ));
      } catch (e) {
        emit(HomeError(e.toString()));
      }
    }
  }
}