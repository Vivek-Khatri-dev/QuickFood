enum OrderStatus {
  pending,
  accepted,
  preparing,
  picked_up,
  delivered,
  cancelled
}

class CartItem {
  final String menuItemId;
  final String name;
  final double price;
  int quantity;

  CartItem({
    required this.menuItemId,
    required this.name,
    required this.price,
    required this.quantity,
  });

  double get total => price * quantity;

  Map<String, dynamic> toMap() => {
    'menuItemId': menuItemId,
    'name':       name,
    'price':      price,
    'quantity':   quantity,
    'total':      total,
  };

  factory CartItem.fromMap(Map<String, dynamic> map) => CartItem(
    menuItemId: map['menuItemId'] ?? '',
    name:       map['name'] ?? '',
    price:      (map['price'] ?? 0).toDouble(),
    quantity:   map['quantity'] ?? 1,
  );
}

class OrderModel {
  final String id;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String deliveryAddress;
  final String restaurantId;
  final String restaurantName;
  final String city;
  final List<CartItem> items;
  final double subtotal;
  final double deliveryCharge;
  final double total;
  final OrderStatus status;
  final String? riderId;
  final String? riderName;
  final double sellerDeliveryCharge;
  final DateTime createdAt;

  OrderModel({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.deliveryAddress,
    required this.restaurantId,
    required this.restaurantName,
    required this.city,
    required this.items,
    required this.subtotal,
    required this.deliveryCharge,
    required this.total,
    required this.status,
    this.riderId,
    this.riderName,
    required this.sellerDeliveryCharge,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id':                  id,
    'customerId':          customerId,
    'customerName':        customerName,
    'customerPhone':       customerPhone,
    'deliveryAddress':     deliveryAddress,
    'restaurantId':        restaurantId,
    'restaurantName':      restaurantName,
    'city':                city,
    'items':               items.map((i) => i.toMap()).toList(),
    'subtotal':            subtotal,
    'deliveryCharge':      deliveryCharge,
    'total':               total,
    'status':              status.name,
    'riderId':             riderId,
    'riderName':           riderName,
    'sellerDeliveryCharge': sellerDeliveryCharge,
    'createdAt':           createdAt.toIso8601String(),
  };

  factory OrderModel.fromMap(Map<String, dynamic> map) => OrderModel(
    id:                  map['id'] ?? '',
    customerId:          map['customerId'] ?? '',
    customerName:        map['customerName'] ?? '',
    customerPhone:       map['customerPhone'] ?? '',
    deliveryAddress:     map['deliveryAddress'] ?? '',
    restaurantId:        map['restaurantId'] ?? '',
    restaurantName:      map['restaurantName'] ?? '',
    city:                map['city'] ?? '',
    items:               (map['items'] as List? ?? [])
        .map((i) => CartItem.fromMap(Map<String, dynamic>.from(i)))
        .toList(),
    subtotal:            (map['subtotal'] ?? 0).toDouble(),
    deliveryCharge:      (map['deliveryCharge'] ?? 0).toDouble(),
    total:               (map['total'] ?? 0).toDouble(),
    status:              OrderStatus.values.firstWhere(
          (s) => s.name == map['status'],
      orElse: () => OrderStatus.pending,
    ),
    riderId:             map['riderId'],
    riderName:           map['riderName'],
    sellerDeliveryCharge: (map['sellerDeliveryCharge'] ?? 0).toDouble(),
    createdAt:           map['createdAt'] != null
        ? DateTime.parse(map['createdAt'])
        : DateTime.now(),
  );
}