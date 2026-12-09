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
        discount: _parseDiscount(discount),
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

num? _parseDiscount(Object? value) => switch (value) {
  final num amount => amount,
  final String amount => num.tryParse(amount),
  _ => null,
};

class RewardsRedemption {
  const RewardsRedemption({
    required this.voucher,
    required this.pointsSpent,
    required this.discount,
    required this.code,
    required this.status,
    required this.voucherStatus,
    required this.redeemedAt,
  });

  factory RewardsRedemption.fromJson(Object? json) {
    if (json case {
      'reward': final Object? reward,
      'points_spent': final int pointsSpent,
      'discount_value_snapshot': final Object? discount,
      'voucher_code': final String? code,
      'status': final String status,
      'voucher_status': final String? voucherStatus,
      'redeemed_at': final String redeemedAt,
    }) {
      return RewardsRedemption(
        voucher: RewardsVoucher.fromJson(reward),
        pointsSpent: pointsSpent,
        discount: _parseDiscount(discount),
        code: code,
        status: status,
        voucherStatus: voucherStatus,
        redeemedAt: DateTime.parse(redeemedAt),
      );
    }
    throw const FormatException('Invalid rewards redemption');
  }

  final RewardsVoucher voucher;
  final int pointsSpent;
  final num? discount;
  final String? code;
  final String status;
  final String? voucherStatus;
  final DateTime redeemedAt;
}
