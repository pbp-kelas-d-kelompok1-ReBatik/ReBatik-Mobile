import '../../marketplace/marketplace_style.dart' show formatRupiah;

String formatRewardPoints(int points) =>
    '${points < 0 ? '−' : ''}${formatRupiah(points.abs()).substring(2)}';
