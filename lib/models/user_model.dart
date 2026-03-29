enum UserRole { customer, seller, rider }

class UserModel {
  final String uid;
  final String fullName;
  final String email;
  final String phone;
  final String city;
  final String country;
  final UserRole role;
  final String? profileImageUrl;
  final bool isVerified;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.city,
    required this.country,
    required this.role,
    this.profileImageUrl,
    this.isVerified = false,
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) =>
      UserModel(
        uid:             map['uid'] ?? '',
        fullName:        map['fullName'] ?? '',
        email:           map['email'] ?? '',
        phone:           map['phone'] ?? '',
        // Always normalize city to lowercase on read
        city:            (map['city'] ?? '').toString()
            .toLowerCase().trim(),
        country:         (map['country'] ?? '').toString()
            .toLowerCase().trim(),
        role: UserRole.values.firstWhere(
              (r) => r.name == map['role'],
          orElse: () => UserRole.customer,
        ),
        profileImageUrl: map['profileImageUrl'],
        isVerified:      map['isVerified'] ?? false,
        createdAt: map['createdAt'] != null
            ? DateTime.parse(map['createdAt'])
            : DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
    'uid':             uid,
    'fullName':        fullName,
    'email':           email,
    'phone':           phone,
    // Always save city as lowercase
    'city':            city.toLowerCase().trim(),
    'country':         country.toLowerCase().trim(),
    'role':            role.name,
    'profileImageUrl': profileImageUrl,
    'isVerified':      isVerified,
    'createdAt':       createdAt.toIso8601String(),
  };
}