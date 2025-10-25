import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_model.freezed.dart';
part 'product_model.g.dart';

@freezed
class Product with _$Product {
  const factory Product({
    required String id,
    required String name,
    required String description,
    required double price,

    // FIXED: Made currency nullable and gave it a default
    // (since it's not in your products.json)
    @Default('R') String? currency,

    required String category,
    required List<String> images,
    required List<String> sizes,
    required List<String> colors,

    // FIXED: Told 'fromJson' to ignore this field for now.
    // We will let the getter below handle the logic.
    @Default(true) @JsonKey(includeFromJson: false) bool inStock,

    // FIXED: Mapped this field to the "stock" key from your JSON
    @Default(0) @JsonKey(name: 'stock') int stockQuantity,

    @Default(false) bool isFeatured,
    @Default(false) bool isNew,
    @Default(0.0) double rating,
    @Default(0) int reviewCount,
    String? material,
    String? careInstructions,
  }) = _Product;

  // This private constructor is needed to add the custom getter below
  const Product._();

  // ADDED: A custom getter to correctly determine if the item is in stock
  bool get inStockComputed => stockQuantity > 0;

  factory Product.fromJson(Map<String, dynamic> json) => _$ProductFromJson(json);
}