class RestaurantModel {
  final String id;
  final String ownerId;
  final String name;
  final String description;
  final String category;   // desi, chinese, fastfood, pizza, bbq, etc.
  final String type;       // restaurant or home_kitchen
  final String city;
  final String country;
  final String address;
  final double latitude;
  final double longitude;
  final double rating;
  final int totalRatings;
  final bool isOpen;
  final String phone;
  final int deliveryTimeMinutes;
  final String? imageUrl;
  final DateTime createdAt;

  RestaurantModel({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.description,
    required this.category,
    required this.type,
    required this.city,
    required this.country,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.rating,
    required this.totalRatings,
    required this.isOpen,
    required this.phone,
    required this.deliveryTimeMinutes,
    this.imageUrl,
    required this.createdAt,
  });

  factory RestaurantModel.fromMap(Map<String, dynamic> map) => RestaurantModel(
    id: map['id'] ?? '',
    ownerId: map['ownerId'] ?? '',
    name: map['name'] ?? '',
    description: map['description'] ?? '',
    category: map['category'] ?? 'desi',
    type: map['type'] ?? 'restaurant',
    city: map['city'] ?? '',
    country: map['country'] ?? '',
    address: map['address'] ?? '',
    latitude: (map['latitude'] ?? 0).toDouble(),
    longitude: (map['longitude'] ?? 0).toDouble(),
    rating: (map['rating'] ?? 0.0).toDouble(),
    totalRatings: map['totalRatings'] ?? 0,
    isOpen: map['isOpen'] ?? false,
    phone: map['phone'] ?? '',
    deliveryTimeMinutes: map['deliveryTimeMinutes'] ?? 30,
    imageUrl: map['imageUrl'],
    createdAt: map['createdAt'] != null
        ? DateTime.parse(map['createdAt'])
        : DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'ownerId': ownerId,
    'name': name,
    'description': description,
    'category': category,
    'type': type,
    'city': city,
    'country': country,
    'address': address,
    'latitude': latitude,
    'longitude': longitude,
    'rating': rating,
    'totalRatings': totalRatings,
    'isOpen': isOpen,
    'phone': phone,
    'deliveryTimeMinutes': deliveryTimeMinutes,
    'imageUrl': imageUrl,
    'createdAt': createdAt.toIso8601String(),
  };
}