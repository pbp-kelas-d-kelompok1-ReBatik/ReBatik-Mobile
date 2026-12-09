import '../../marketplace/marketplace_style.dart' show formatRupiah;

String formatRewardPoints(int points) =>
    '${points < 0 ? '−' : ''}${formatRupiah(points.abs()).substring(2)}';

String? formatVoucherDiscount(num? discount) {
  if (discount == null || !discount.isFinite) return null;
  final parts = discount.toStringAsFixed(2).split('.');
  final rupiah = formatRupiah(int.parse(parts.first));
  return parts.last == '00' ? rupiah : '$rupiah,${parts.last}';
}
