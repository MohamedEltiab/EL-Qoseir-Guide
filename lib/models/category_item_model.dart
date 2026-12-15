import 'package:flutter/material.dart';
import '../categories/doctor.dart';
import '../categories/education.dart';
import '../categories/hotels.dart';
import '../categories/pharmacies.dart';
import '../categories/real_estate.dart';
import '../categories/resturants.dart';
import '../categories/services.dart';
import '../categories/shops.dart';
import '../categories/transport.dart';

class LocalizedText {
  final String ar;
  final String en;
  final String fr;

  LocalizedText({required this.ar, required this.en, required this.fr});

  String get(String locale) {
    if (locale == 'en') return en;
    if (locale == 'fr') return fr;
    return ar;
  }

  Map<String, String> toMap() => {
        'ar': ar,
        'en': en,
        'fr': fr,
      };

  factory LocalizedText.fromMap(dynamic map) {
    if (map is Map) {
      return LocalizedText(
        ar: map['ar']?.toString() ?? '',
        en: map['en']?.toString() ?? map['ar']?.toString() ?? '',
        fr: map['fr']?.toString() ?? map['ar']?.toString() ?? '',
      );
    }
    return LocalizedText(ar: map?.toString() ?? '', en: map?.toString() ?? '', fr: map?.toString() ?? '');
  }
}

class CategoryItemModel {
  final String? id;
  final LocalizedText name;
  final LocalizedText sub;
  final LocalizedText desc;
  final LocalizedText address;
  final LocalizedText hours;
  final String image;
  final String phone;
  final String whatsapp;
  final double rating;
  final LocalizedText? clinic;
  final String categoryKey;
  final Widget page;

  CategoryItemModel({
    this.id,
    required this.name,
    required this.sub,
    required this.desc,
    required this.address,
    required this.hours,
    required this.image,
    required this.phone,
    required this.whatsapp,
    this.rating = 0.0,
    this.clinic,
    required this.categoryKey,
    required this.page,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name.toMap(),
      'sub': sub.toMap(),
      'desc': desc.toMap(),
      'address': address.toMap(),
      'hours': hours.toMap(),
      'image': image,
      'phone': phone,
      'whatsapp': whatsapp,
      'rating': rating,
      if (clinic != null) 'clinic': clinic!.toMap(),
      'categoryKey': categoryKey,
    };
  }

  factory CategoryItemModel.fromFirestore(Map<String, dynamic> doc, String docId) {
    final catKey = doc['categoryKey']?.toString() ?? 'restaurants';
    return CategoryItemModel(
      id: docId,
      name: LocalizedText.fromMap(doc['name']),
      sub: LocalizedText.fromMap(doc['sub']),
      desc: LocalizedText.fromMap(doc['desc']),
      address: LocalizedText.fromMap(doc['address']),
      hours: LocalizedText.fromMap(doc['hours']),
      image: doc['image']?.toString() ?? '',
      phone: doc['phone']?.toString() ?? '',
      whatsapp: doc['whatsapp']?.toString() ?? '',
      rating: (doc['rating'] as num?)?.toDouble() ?? 0.0,
      clinic: doc['clinic'] != null ? LocalizedText.fromMap(doc['clinic']) : null,
      categoryKey: catKey,
      page: getCategoryPage(catKey),
    );
  }

  static Widget getCategoryPage(String key) {
    switch (key) {
      case 'restaurants':
        return const RestaurantPage();
      case 'doctors':
        return const DoctorPage();
      case 'pharmacies':
        return const PharmaciesPage();
      case 'shops':
        return const ShopsPage();
      case 'hotels':
        return const HotelsPage();
      case 'education':
        return const EducationPage();
      case 'transport':
        return const TransportPage();
      case 'services':
        return const ServicesPage();
      case 'real_estate':
        return const RealEstatePage();
      default:
        return const RestaurantPage();
    }
  }
}
