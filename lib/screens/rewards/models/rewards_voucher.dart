class RewardsVoucher {
  const RewardsVoucher({
    required this.id,
    required this.name,
    required this.pointsRequired,
    required this.stock,
    required this.discount,
    required this.image,
  });

  factory RewardsVoucher.fromJson(Object? json) {
    if (json case {
      'id': final int id,
      'name': final String name,
      'points_required': final int pointsRequired,
      'stock': final int stock,
      'discount_value': final Object? discount,
      'image': final String? image,
    }) {
      return RewardsVoucher(
        id: id,
        name: name,
        pointsRequired: pointsRequired,
        stock: stock,
        discount: switch (discount) {
          final num value => value,
          final String value => num.tryParse(value),
          _ => null,
        },
        image: image,
      );
    }
    throw const FormatException('Invalid rewards voucher');
  }

  final int id;
  final String name;
  final int pointsRequired;
  final int stock;
  final num? discount;
  final String? image;
}
