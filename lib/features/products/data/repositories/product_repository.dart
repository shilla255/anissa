import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';

class ProductsRepository {
  // Load products from JSON
  Future<List<Product>> getProducts() async {
    try {
      final String response = await rootBundle.loadString('assets/mock_data/products.json');
      final data = json.decode(response);

      // FIXED: Handle both formats - array directly OR wrapped in object
      final List<dynamic> productsJson;

      if (data is List) {
        // Format: [{...}, {...}]
        productsJson = data;
      } else if (data is Map && data.containsKey('products')) {
        // Format: {"products": [{...}, {...}]}
        productsJson = data['products'];
      } else {
        throw Exception('Invalid JSON format');
      }

      return productsJson.map((json) => Product.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load products: $e');
    }
  }

  // Load categories from JSON
  Future<List<Category>> getCategories() async {
    try {
      final String response = await rootBundle.loadString('assets/mock_data/categories.json');
      final data = json.decode(response);

      // FIXED: Handle both formats
      final List<dynamic> categoriesJson;

      if (data is List) {
        categoriesJson = data;
      } else if (data is Map && data.containsKey('categories')) {
        categoriesJson = data['categories'];
      } else {
        throw Exception('Invalid JSON format');
      }

      return categoriesJson.map((json) => Category.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load categories: $e');
    }
  }

  // Get featured products
  Future<List<Product>> getFeaturedProducts() async {
    final products = await getProducts();
    return products.where((p) => p.isFeatured).toList();
  }

  // Get new arrivals
  Future<List<Product>> getNewArrivals() async {
    final products = await getProducts();
    return products.where((p) => p.isNew).toList();
  }

  // Get products by category
  Future<List<Product>> getProductsByCategory(String category) async {
    final products = await getProducts();
    if (category.toLowerCase() == 'all') return products;
    return products.where((p) => p.category.toLowerCase() == category.toLowerCase()).toList();
  }

  // Get single product by ID
  Future<Product?> getProductById(String id) async {
    final products = await getProducts();
    try {
      return products.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  // Search products
  Future<List<Product>> searchProducts(String query) async {
    final products = await getProducts();
    final searchQuery = query.toLowerCase();

    return products.where((p) {
      return p.name.toLowerCase().contains(searchQuery) ||
          p.description.toLowerCase().contains(searchQuery) ||
          p.category.toLowerCase().contains(searchQuery);
    }).toList();
  }

  // Get products by subcategory
  Future<List<Product>> getProductsBySubcategory(String subcategory) async {
    final products = await getProducts();
    return products.where((p) =>
    p.category.toLowerCase() == subcategory.toLowerCase()
    ).toList();
  }

  // Filter products by multiple criteria
  Future<List<Product>> filterProducts({
    String? category,
    List<String>? sizes,
    List<String>? colors,
    double? minPrice,
    double? maxPrice,
    bool? inStock,
  }) async {
    var products = await getProducts();

    if (category != null && category.toLowerCase() != 'all') {
      products = products.where((p) =>
      p.category.toLowerCase() == category.toLowerCase()
      ).toList();
    }

    if (sizes != null && sizes.isNotEmpty) {
      products = products.where((p) =>
          p.sizes.any((size) => sizes.contains(size))
      ).toList();
    }

    if (colors != null && colors.isNotEmpty) {
      products = products.where((p) =>
          p.colors.any((color) => colors.contains(color))
      ).toList();
    }

    if (minPrice != null) {
      products = products.where((p) => p.price >= minPrice).toList();
    }

    if (maxPrice != null) {
      products = products.where((p) => p.price <= maxPrice).toList();
    }

    if (inStock == true) {
      products = products.where((p) => p.inStockComputed).toList();
    }

    return products;
  }

  // Sort products
  List<Product> sortProducts(List<Product> products, String sortBy) {
    final sorted = List<Product>.from(products);

    switch (sortBy.toLowerCase()) {
      case 'price_low':
        sorted.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_high':
        sorted.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'name_asc':
        sorted.sort((a, b) => a.name.compareTo(b.name));
        break;
      case 'name_desc':
        sorted.sort((a, b) => b.name.compareTo(a.name));
        break;
      case 'rating':
        sorted.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'newest':
        sorted.sort((a, b) => (b.isNew ? 1 : 0).compareTo(a.isNew ? 1 : 0));
        break;
      default:
      // Keep original order
        break;
    }

    return sorted;
  }
}