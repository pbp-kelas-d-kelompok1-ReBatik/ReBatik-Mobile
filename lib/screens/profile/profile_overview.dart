class ProfileOverview {
  const ProfileOverview({
    required this.user,
    required this.summary,
    required this.recentDonations,
    required this.recentUpcycling,
    required this.recentTransactions,
    required this.recentCustomOrders,
    this.profile,
  });

  factory ProfileOverview.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('Format profil tidak valid.');
    }

    return ProfileOverview(
      user: ProfileUser.fromJson(_asMap(json['user'])),
      profile: json['profile'] == null
          ? null
          : ProfileData.fromJson(_asMap(json['profile'])),
      summary: ProfileSummary.fromJson(_asMap(json['summary'])),
      recentDonations: _asList(
        json['recent_donations'],
        ProfileDonation.fromJson,
      ),
      recentUpcycling: _asList(
        json['recent_upcycling'],
        ProfileUpcycling.fromJson,
      ),
      recentTransactions: _asList(
        json['recent_transactions'],
        ProfileTransaction.fromJson,
      ),
      recentCustomOrders: _asList(
        json['recent_custom_orders'],
        ProfileCustomOrder.fromJson,
      ),
    );
  }

  final ProfileUser user;
  final ProfileData? profile;
  final ProfileSummary summary;
  final List<ProfileDonation> recentDonations;
  final List<ProfileUpcycling> recentUpcycling;
  final List<ProfileTransaction> recentTransactions;
  final List<ProfileCustomOrder> recentCustomOrders;

  String get displayName {
    final name = profile?.displayName.trim() ?? '';
    return name.isEmpty ? user.username : name;
  }
}

class ProfileUser {
  const ProfileUser({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
  });

  factory ProfileUser.fromJson(Map<String, dynamic> json) => ProfileUser(
    id: _intValue(json['id']),
    username: json['username']?.toString() ?? '',
    email: json['email']?.toString() ?? '',
    role: json['role']?.toString() ?? '',
  );

  final int id;
  final String username;
  final String email;
  final String role;
}

class ProfileData {
  const ProfileData({
    required this.id,
    required this.displayName,
    required this.phoneNumber,
    required this.address,
    required this.bio,
    this.avatarUrl,
  });

  factory ProfileData.fromJson(Map<String, dynamic> json) => ProfileData(
    id: _intValue(json['id']),
    displayName: json['display_name']?.toString() ?? '',
    phoneNumber: json['phone_number']?.toString() ?? '',
    address: json['address']?.toString() ?? '',
    bio: json['bio']?.toString() ?? '',
    avatarUrl: json['avatar_url']?.toString(),
  );

  final int id;
  final String displayName;
  final String phoneNumber;
  final String address;
  final String bio;
  final String? avatarUrl;
}

class ProfileSummary {
  const ProfileSummary({
    required this.donationCount,
    required this.upcyclingCount,
    required this.completedUpcyclingCount,
    required this.savedWeightKg,
    required this.availablePoints,
    required this.lifetimePoints,
    required this.orderCount,
  });

  factory ProfileSummary.fromJson(Map<String, dynamic> json) => ProfileSummary(
    donationCount: _intValue(json['donation_count']),
    upcyclingCount: _intValue(json['upcycling_count']),
    completedUpcyclingCount: _intValue(json['completed_upcycling_count']),
    savedWeightKg: _doubleValue(json['saved_weight_kg']),
    availablePoints: _intValue(json['available_points']),
    lifetimePoints: _intValue(json['lifetime_points']),
    orderCount: _intValue(json['order_count']),
  );

  final int donationCount;
  final int upcyclingCount;
  final int completedUpcyclingCount;
  final double savedWeightKg;
  final int availablePoints;
  final int lifetimePoints;
  final int orderCount;
}

class ProfileDonation {
  const ProfileDonation({
    required this.id,
    required this.itemName,
    required this.donationTypeDisplay,
    required this.quantity,
    required this.statusDisplay,
    required this.createdAt,
    this.verifiedWeightKg,
  });

  factory ProfileDonation.fromJson(Map<String, dynamic> json) =>
      ProfileDonation(
        id: _intValue(json['id']),
        itemName: json['item_name']?.toString() ?? '',
        donationTypeDisplay: json['donation_type_display']?.toString() ?? '',
        quantity: _intValue(json['quantity']),
        statusDisplay: json['status_display']?.toString() ?? '',
        createdAt: _dateValue(json['created_at']),
        verifiedWeightKg: _nullableDouble(json['verified_weight_kg']),
      );

  final int id;
  final String itemName;
  final String donationTypeDisplay;
  final int quantity;
  final String statusDisplay;
  final DateTime? createdAt;
  final double? verifiedWeightKg;
}

class ProfileUpcycling {
  const ProfileUpcycling({
    required this.id,
    required this.productName,
    required this.category,
    required this.quantity,
    required this.statusDisplay,
    required this.createdAt,
  });

  factory ProfileUpcycling.fromJson(Map<String, dynamic> json) =>
      ProfileUpcycling(
        id: _intValue(json['id']),
        productName: json['product_name']?.toString() ?? '',
        category: json['category']?.toString() ?? '',
        quantity: _intValue(json['quantity']),
        statusDisplay: json['status_display']?.toString() ?? '',
        createdAt: _dateValue(json['created_at']),
      );

  final int id;
  final String productName;
  final String category;
  final int quantity;
  final String statusDisplay;
  final DateTime? createdAt;
}

class ProfileTransaction {
  const ProfileTransaction({
    required this.id,
    required this.description,
    required this.kind,
    required this.points,
    required this.createdAt,
  });

  factory ProfileTransaction.fromJson(Map<String, dynamic> json) =>
      ProfileTransaction(
        id: _intValue(json['id']),
        description: json['description']?.toString() ?? '',
        kind: json['kind']?.toString() ?? '',
        points: _intValue(json['points']),
        createdAt: _dateValue(json['created_at']),
      );

  final int id;
  final String description;
  final String kind;
  final int points;
  final DateTime? createdAt;
}

class ProfileCustomOrder {
  const ProfileCustomOrder({
    required this.id,
    required this.motifName,
    required this.productTypeDisplay,
    required this.quantity,
    required this.statusDisplay,
    required this.totalPrice,
    required this.createdAt,
  });

  factory ProfileCustomOrder.fromJson(Map<String, dynamic> json) =>
      ProfileCustomOrder(
        id: _intValue(json['id']),
        motifName: json['motif_name']?.toString() ?? '',
        productTypeDisplay: json['product_type_display']?.toString() ?? '',
        quantity: _intValue(json['quantity']),
        statusDisplay: json['status_display']?.toString() ?? '',
        totalPrice: _intValue(json['total_price']),
        createdAt: _dateValue(json['created_at']),
      );

  final int id;
  final String motifName;
  final String productTypeDisplay;
  final int quantity;
  final String statusDisplay;
  final int totalPrice;
  final DateTime? createdAt;
}

class ProfileUpdate {
  const ProfileUpdate({
    required this.displayName,
    required this.phoneNumber,
    required this.address,
    required this.bio,
  });

  Map<String, dynamic> toJson() => {
    'display_name': displayName,
    'phone_number': phoneNumber,
    'address': address,
    'bio': bio,
  };

  final String displayName;
  final String phoneNumber;
  final String address;
  final String bio;
}

Map<String, dynamic> _asMap(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  throw const FormatException('Data profil tidak valid.');
}

List<T> _asList<T>(Object? value, T Function(Map<String, dynamic>) parser) {
  if (value == null) return [];
  if (value is! List)
    throw const FormatException('Data aktivitas tidak valid.');
  return value.map((item) => parser(_asMap(item))).toList();
}

int _intValue(Object? value) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double _doubleValue(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

double? _nullableDouble(Object? value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

DateTime? _dateValue(Object? value) {
  return DateTime.tryParse(value?.toString() ?? '');
}
