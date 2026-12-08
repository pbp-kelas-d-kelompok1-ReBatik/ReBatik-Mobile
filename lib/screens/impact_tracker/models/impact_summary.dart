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
      community: Map<String, dynamic>.from(json['community'] as Map),
      personal: json['personal'] == null
          ? null
          : Map<String, dynamic>.from(json['personal'] as Map),
      journeys: List<dynamic>.from(json['journeys'] as List),
      chart: Map<String, dynamic>.from(json['chart'] as Map),
      recentActivity: List<dynamic>.from(json['recent_activity'] as List),
    );
  }
}
