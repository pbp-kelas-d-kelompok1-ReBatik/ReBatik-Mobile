class Donasi {
  final int id;
  final String itemName;
  final String donationType;
  final String donationTypeDisplay;
  final int quantity;
  final String conditionDisplay;
  final String description;
  final String city;
  final String status;
  final String statusDisplay;
  final String? photo;
  final DateTime createdAt;

  const Donasi({
    required this.id,
    required this.itemName,
    required this.donationType,
    required this.donationTypeDisplay,
    required this.quantity,
    required this.conditionDisplay,
    required this.description,
    required this.city,
    required this.status,
    required this.statusDisplay,
    required this.createdAt,
    this.photo,
  });

  factory Donasi.fromJson(Map<String, dynamic> json) {
    return Donasi(
      id: json['id'] as int,
      itemName: json['item_name'] as String,
      donationType: json['donation_type'] as String,
      donationTypeDisplay: json['donation_type_display'] as String,
      quantity: json['quantity'] as int,
      conditionDisplay: json['condition_display'] as String,
      description: json['description'] as String,
      city: json['city'] as String,
      status: json['status'] as String,
      statusDisplay: json['status_display'] as String,
      photo: json['photo'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
