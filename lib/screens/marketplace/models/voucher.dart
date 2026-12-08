// Voucher Rewards milik user dari endpoint `/api/v1/marketplace/vouchers/`.
class MarketplaceVoucher {
  final String code;
  final String rewardName;
  final int discountValue;

  const MarketplaceVoucher({
    required this.code,
    required this.rewardName,
    required this.discountValue,
  });

  factory MarketplaceVoucher.fromJson(Map<String, dynamic> json) =>
      MarketplaceVoucher(
        code: json['voucher_code'] as String,
        rewardName: json['reward_name'] as String? ?? '',
        discountValue: json['discount_value'] as int? ?? 0,
      );
}
