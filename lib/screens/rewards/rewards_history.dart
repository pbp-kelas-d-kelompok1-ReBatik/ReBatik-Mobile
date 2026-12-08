class RewardPointTransaction {
  const RewardPointTransaction({
    required this.kind,
    required this.points,
    required this.description,
    required this.createdAt,
  });

  factory RewardPointTransaction.fromJson(Object? json) {
    if (json case {
      'kind': final String kind,
      'points': final int points,
      'description': final String description,
      'created_at': final String createdAt,
    }) {
      return RewardPointTransaction(
        kind: kind,
        points: points,
        description: description.trim(),
        createdAt: DateTime.parse(createdAt).toLocal(),
      );
    }
    throw const FormatException('Invalid point transaction');
  }

  final String kind;
  final int points;
  final String description;
  final DateTime createdAt;
}

class RewardsHistoryPageData {
  const RewardsHistoryPageData({
    required this.transactions,
    required this.hasNext,
  });

  factory RewardsHistoryPageData.fromJson(Object? json) {
    if (json case {
      'results': final List<dynamic> results,
      'next': final String? next,
    }) {
      return RewardsHistoryPageData(
        transactions: results.map(RewardPointTransaction.fromJson).toList(),
        hasNext: next != null && next.isNotEmpty,
      );
    }
    throw const FormatException('Invalid point history');
  }

  final List<RewardPointTransaction> transactions;
  final bool hasNext;
}
