class UpcyclingRequest {
  const UpcyclingRequest({
    required this.id,
    required this.code,
    required this.product,
    required this.fabric,
    required this.status,
    required this.statusCode,
    required this.quantity,
    required this.createdAt,
    this.category,
    this.fabricPhoto,
  });

  factory UpcyclingRequest.fromJson(Map<String, dynamic> json) {
    return UpcyclingRequest(
      id: json['id'] as String,
      code: json['reference_code'] as String,
      product: json['product_name'] as String,
      fabric: json['fabric_label'] as String,
      status: json['status_label'] as String,
      statusCode: json['status'] as String,
      quantity: json['quantity'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
      category: json['category_label'] as String?,
      fabricPhoto: json['fabric_photo'] as String?,
    );
  }

  final String id;
  final String code;
  final String product;
  final String fabric;
  final String status;
  final String statusCode;
  final int quantity;
  final DateTime createdAt;
  final String? category;
  final String? fabricPhoto;

  bool get isCompleted => statusCode == 'COMPLETED';

  bool get isClosed =>
      isCompleted ||
      statusCode == 'REJECTED' ||
      statusCode == 'CANCELLED' ||
      statusCode == 'EXPIRED';
}

class UpcyclingRequestDetail {
  const UpcyclingRequestDetail({required this.request, required this.timeline});

  factory UpcyclingRequestDetail.fromJson(Map<String, dynamic> json) {
    return UpcyclingRequestDetail(
      request: UpcyclingRequest.fromJson(json),
      timeline: [
        for (final step in json['status_timeline'] as List<dynamic>)
          UpcyclingStatusStep.fromJson(step as Map<String, dynamic>),
      ],
    );
  }

  final UpcyclingRequest request;
  final List<UpcyclingStatusStep> timeline;
}

class UpcyclingStatusStep {
  const UpcyclingStatusStep(this.label, this.state, this.recordedAt);

  factory UpcyclingStatusStep.fromJson(Map<String, dynamic> json) {
    final date = json['created_at'] as String?;
    return UpcyclingStatusStep(
      json['label'] as String,
      json['state'] as String,
      date == null ? null : DateTime.parse(date),
    );
  }

  final String label;
  final String state;
  final DateTime? recordedAt;
}
