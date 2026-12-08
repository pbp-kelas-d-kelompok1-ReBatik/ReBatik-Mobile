class RewardsOverview {
  const RewardsOverview({
    required this.availablePoints,
    required this.lifetimePoints,
    required this.currentLevel,
    required this.nextLevel,
    required this.levelProgress,
    required this.levelTarget,
    required this.levelProgressPercent,
  });

  factory RewardsOverview.fromJson(Object? json) {
    if (json case {
      'available_points': final int availablePoints,
      'lifetime_points': final int lifetimePoints,
      'current_level': final String currentLevel,
      'next_level': final String? nextLevel,
      'level_progress': final int levelProgress,
      'level_target': final int levelTarget,
      'level_progress_percent': final int levelProgressPercent,
    }) {
      return RewardsOverview(
        availablePoints: availablePoints,
        lifetimePoints: lifetimePoints,
        currentLevel: currentLevel,
        nextLevel: nextLevel,
        levelProgress: levelProgress,
        levelTarget: levelTarget,
        levelProgressPercent: levelProgressPercent,
      );
    }
    throw const FormatException('Invalid rewards overview');
  }

  final int availablePoints;
  final int lifetimePoints;
  final String currentLevel;
  final String? nextLevel;
  final int levelProgress;
  final int levelTarget;
  final int levelProgressPercent;
}
