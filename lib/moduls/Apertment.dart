import 'package:sakan/moduls/feature.dart';

class Apartment {
  final int id;
  final String title;
  final String imageUrl;
  final double price;
  final int bedrooms;
  final int bathrooms;
  final int sqft;
  final String description;
  final String category;
  final bool isAvailable;
  final double averageRating;
  final String covariantArea;
  final String city;

  final List<Feature> features = [];

  Apartment({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.price,
    required this.bedrooms,
    required this.bathrooms,
    required this.sqft,
    required this.category,
    required this.isAvailable,
    required this.averageRating,
    required this.covariantArea,
    required this.city,
    // required this.features, // ✨ 2. إضافة الميزات إلى الباني (Constructor)
  });

  factory Apartment.fromJson(Map<String, dynamic> json) {
    // 1. معالجة مصفوفة الميزات:
    // نستخدم '?? []' لضمان التعامل مع الحالات التي قد يكون فيها الحقل مفقودًا أو null
    final List<dynamic> featuresJsonList =
        json['features'] as List<dynamic>? ?? [];

    // 2. تحويل مصفوفة JSON إلى List<Feature>
    final List<Feature> apartmentFeatures = featuresJsonList
        .map(
          (featureJson) =>
              Feature.fromJson(featureJson as Map<String, dynamic>),
        )
        .toList();

    return Apartment(
      // id (int)
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      // title (String)
      title: json['title'] ?? 'No Title',
      // price (String -> double)
      price: double.tryParse(json['price']?.toString() ?? '0.0') ?? 0.0,
      // imageUrl (String)
      imageUrl: json['image_url'] ?? '',
      // bedrooms (int)
      bedrooms: int.tryParse(json['number_of_beds']?.toString() ?? '0') ?? 0,
      // bathrooms (int)
      bathrooms: int.tryParse(json['number_of_paths']?.toString() ?? '0') ?? 0,
      // sqft (int)
      sqft: int.tryParse(json['sqft']?.toString() ?? '0') ?? 0,

      category: json['category'] ?? '',
      description: json['description'] ?? '',
      isAvailable: json['is_available'] ?? false,

      covariantArea: json['district'] ?? 'Syria',
      city: json['city'] ?? '/n/a',

      // تعيين التقييم
      averageRating:
          double.tryParse(json['reviews_avg_rating']?.toString() ?? '0.0') ??
          0.0,

      // ✨ 3. تمرير قائمة الميزات المُعالجة مباشرة إلى الباني
      // features: apartmentFeatures,
    )..features.addAll(apartmentFeatures);
  }
}
