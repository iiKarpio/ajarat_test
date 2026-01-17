import '../../../core/constants/app_urls.dart';

class Apartment {
  final int id;
  final String description;
  final String governorate;
  final String city;
  final double price;
  final String? photoPath;
  final bool isAvailable;
  final int? ownerId;
  final int? rating; // <--- للتقييم

  Apartment({
    required this.id,
    required this.description,
    required this.governorate,
    required this.city,
    required this.price,
    this.photoPath,
    required this.isAvailable,
    this.ownerId,
    this.rating,
  });

  factory Apartment.fromJson(Map<String, dynamic> json) {
    return Apartment(
      id: json['id'],
      description: json['description'] ?? '',
      governorate: json['governorate'] ?? '',
      city: json['city'] ?? '',
      price: (json['price'] as num).toDouble(),
      photoPath: json['photo_path'],
      isAvailable: json['is_available'] == 1 || json['is_available'] == true,
      ownerId: json['owner_id'],
      rating: json['rating'], // Backend returns rating if exists
    );
  }

  String get imageUrl {
    if (photoPath != null) {
      if (photoPath!.startsWith('http')) return photoPath!;
      return '${AppUrls.storageUrl}/$photoPath';
    }
    return 'https://via.placeholder.com/400x300.png?text=No+Image';
  }
}
