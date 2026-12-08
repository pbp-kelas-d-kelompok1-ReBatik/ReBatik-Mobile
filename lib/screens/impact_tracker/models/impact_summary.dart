class ImpactSummary {
  final Map<String, dynamic> community;
  final Map<String, dynamic>? personal;
  final List<dynamic> journeys;
  final Map<String, dynamic> chart;
  final List<dynamic> recentActivity;

  const ImpactSummary({
    required this.community,
    required this.personal,
    required this.journeys,
    required this.chart,
    required this.recentActivity,
  });

  factory ImpactSummary.fromJson(Map<String, dynamic> json) {
    return ImpactSummary(
      community: json['community'] as Map<String, dynamic>,
      personal: json['personal'] == null
          ? null
          : json['personal'] as Map<String, dynamic>,
      journeys: json['journeys'] as List<dynamic>,
      chart: json['chart'] as Map<String, dynamic>,
      recentActivity: json['recent_activity'] as List<dynamic>,
    );
  }
}
