// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ProductImpl _$$ProductImplFromJson(
  Map<String, dynamic> json,
) => _$ProductImpl(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String,
  price: (json['price'] as num).toDouble(),
  currency: json['currency'] as String? ?? 'R',
  category: json['category'] as String,
  images: (json['images'] as List<dynamic>).map((e) => e as String).toList(),
  sizes: (json['sizes'] as List<dynamic>).map((e) => e as String).toList(),
  colors: (json['colors'] as List<dynamic>).map((e) => e as String).toList(),
  stockQuantity: (json['stock'] as num?)?.toInt() ?? 0,
  isFeatured: json['isFeatured'] as bool? ?? false,
  isNew: json['isNew'] as bool? ?? false,
  rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
  reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
  material: json['material'] as String?,
  careInstructions: json['careInstructions'] as String?,
);

Map<String, dynamic> _$$ProductImplToJson(_$ProductImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'price': instance.price,
      'currency': instance.currency,
      'category': instance.category,
      'images': instance.images,
      'sizes': instance.sizes,
      'colors': instance.colors,
      'stock': instance.stockQuantity,
      'isFeatured': instance.isFeatured,
      'isNew': instance.isNew,
      'rating': instance.rating,
      'reviewCount': instance.reviewCount,
      'material': instance.material,
      'careInstructions': instance.careInstructions,
    };
