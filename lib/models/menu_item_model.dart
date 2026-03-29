class MenuItemModel {
  final String  id;
  final String  restaurantId;
  final String  name;
  final String  description;
  final String  category;
  final double  price;
  final String  portionSize;
  final bool    isAvailable;
  final String? imageUrl;
  final DateTime createdAt;

  MenuItemModel({
    required this.id,
    required this.restaurantId,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    this.portionSize  = '1 Plate',
    required this.isAvailable,
    this.imageUrl,
    required this.createdAt,
  });

  factory MenuItemModel.fromMap(Map<String, dynamic> map) =>
      MenuItemModel(
        id:           map['id'] ?? '',
        restaurantId: map['restaurantId'] ?? '',
        name:         map['name'] ?? '',
        description:  map['description'] ?? '',
        category:     map['category'] ?? '',
        price:        (map['price'] ?? 0).toDouble(),
        portionSize:  map['portionSize'] ?? '1 Plate',
        isAvailable:  map['isAvailable'] ?? true,
        imageUrl:     map['imageUrl'],
        createdAt:    map['createdAt'] != null
            ? DateTime.parse(map['createdAt'])
            : DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
    'id':           id,
    'restaurantId': restaurantId,
    'name':         name,
    'description':  description,
    'category':     category,
    'price':        price,
    'portionSize':  portionSize,
    'isAvailable':  isAvailable,
    'imageUrl':     imageUrl,
    'createdAt':    createdAt.toIso8601String(),
  };
}