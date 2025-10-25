import 'dart:convert';
import 'package:flutter/services.dart';

// 1. Root model to parse the entire JSON
class AddressData {
  final List<Province> provinces;

  AddressData({required this.provinces});

  factory AddressData.fromJson(Map<String, dynamic> json) {
    var list = json['provinces'] as List;
    List<Province> provincesList = list.map((i) => Province.fromJson(i)).toList();
    return AddressData(provinces: provincesList);
  }

  // Helper to load and parse the JSON from assets
  static Future<AddressData> loadFromAsset() async {
    final String jsonString = await rootBundle.loadString('assets/data/south_africa.json');
    final Map<String, dynamic> jsonMap = json.decode(jsonString);
    return AddressData.fromJson(jsonMap);
  }
}

// 2. Province Model
class Province {
  final String id;
  final String name;
  final List<Municipality> municipalities;

  Province({
    required this.id,
    required this.name,
    required this.municipalities,
  });

  factory Province.fromJson(Map<String, dynamic> json) {
    var list = json['municipalities'] as List;
    List<Municipality> municipalitiesList = list.map((i) => Municipality.fromJson(i)).toList();
    return Province(
      id: json['id'],
      name: json['name'],
      municipalities: municipalitiesList,
    );
  }
}

// 3. Municipality Model
class Municipality {
  final String id;
  final String name;
  final List<String> suburbs;

  Municipality({
    required this.id,
    required this.name,
    required this.suburbs,
  });

  factory Municipality.fromJson(Map<String, dynamic> json) {
    var list = json['suburbs'] as List;
    List<String> suburbsList = list.map((i) => i.toString()).toList();
    return Municipality(
      id: json['id'],
      name: json['name'],
      suburbs: suburbsList,
    );
  }
}

// 4. Our own ShippingAddress model to hold form data
class ShippingAddress {
  final String fullName;
  final String contactNumber;
  final String streetAddress;
  final String complexOrUnit;
  final String postalCode;
  final Province? province;
  final Municipality? municipality;
  final String? suburb;

  ShippingAddress({
    this.fullName = '',
    this.contactNumber = '',
    this.streetAddress = '',
    this.complexOrUnit = '',
    this.postalCode = '',
    this.province,
    this.municipality,
    this.suburb,
  });

  ShippingAddress copyWith({
    String? fullName,
    String? contactNumber,
    String? streetAddress,
    String? complexOrUnit,
    String? postalCode,
    Province? province,
    Municipality? municipality,
    String? suburb,
  }) {
    return ShippingAddress(
      fullName: fullName ?? this.fullName,
      contactNumber: contactNumber ?? this.contactNumber,
      streetAddress: streetAddress ?? this.streetAddress,
      complexOrUnit: complexOrUnit ?? this.complexOrUnit,
      postalCode: postalCode ?? this.postalCode,
      province: province ?? this.province,
      municipality: municipality ?? this.municipality,
      suburb: suburb ?? this.suburb,
    );
  }
}
