enum FabricHandoffMethod {
  dropOff('DROP_OFF', 'Drop-off kain'),
  selfShip('SELF_SHIP', 'Kirim kain sendiri');

  const FabricHandoffMethod(this.code, this.label);

  final String code;
  final String label;
}

enum ProductDeliveryMethod {
  dropOff('DROP_OFF', 'Ambil di lokasi drop-off'),
  courier('KURIR', 'Dikirim kurir');

  const ProductDeliveryMethod(this.code, this.label);

  final String code;
  final String label;
}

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
  const UpcyclingRequestDetail({
    required this.request,
    required this.timeline,
    required this.fabricPhotos,
    required this.referencePhotos,
    this.fabricDescription,
    this.originalItem,
    this.batikPattern,
    this.fabricDimensions,
    this.handoff,
    this.handoffLocation,
    this.handoffMethod,
    this.fabricDeadline,
    this.deliveryMethod,
    this.deliveryAddress,
    this.notes,
    this.cancellationReason,
    this.returnStatus,
    this.quote,
    this.formValues = const {},
    this.wantsBatikAccent = false,
  });

  factory UpcyclingRequestDetail.fromJson(Map<String, dynamic> json) {
    return UpcyclingRequestDetail(
      request: UpcyclingRequest.fromJson(json),
      timeline: [
        for (final step in json['status_timeline'] as List<dynamic>)
          UpcyclingStatusStep.fromJson(step as Map<String, dynamic>),
      ],
      fabricPhotos: _photos(json['fabric_photos']),
      referencePhotos: _photos(json['reference_photos']),
      fabricDescription: _optionalText(json['fabric_other_description']),
      originalItem: [
        _optionalText(json['current_item_form_label']),
        _optionalText(json['current_item_form_other']),
      ].nonNulls.join(' · '),
      batikPattern: _optionalText(json['has_batik_pattern_label']),
      fabricDimensions: _optionalText(json['fabric_dimensions']),
      handoff: _optionalText(json['fabric_delivery_method_label']),
      handoffLocation: _optionalText(json['fabric_delivery_location']),
      handoffMethod: FabricHandoffMethod.values
          .where((method) => method.code == json['fabric_delivery_method'])
          .firstOrNull,
      fabricDeadline: switch (json['fabric_deadline']) {
        final String deadline => DateTime.tryParse(deadline),
        _ => null,
      },
      deliveryMethod: ProductDeliveryMethod.values
          .where((method) => method.code == json['delivery_method'])
          .firstOrNull,
      deliveryAddress: _optionalText(json['address']),
      notes: _optionalText(json['notes']),
      cancellationReason: _optionalText(json['cancellation_reason']),
      returnStatus: json['return_status'] == 'PENDING_RETURN'
          ? _optionalText(json['return_status_label'])
          : null,
      quote: UpcyclingQuote.fromResponse(json),
      formValues: {
        for (final field in _editableTextFields)
          field: ?_optionalText(json[field]),
        'quantity': (json['quantity'] as int).toString(),
      },
      wantsBatikAccent: json['wants_batik_accent'] == true,
    );
  }

  final UpcyclingRequest request;
  final List<UpcyclingStatusStep> timeline;
  final List<String> fabricPhotos;
  final List<String> referencePhotos;
  final String? fabricDescription;
  final String? originalItem;
  final String? batikPattern;
  final String? fabricDimensions;
  final String? handoff;
  final String? handoffLocation;
  final FabricHandoffMethod? handoffMethod;
  final DateTime? fabricDeadline;
  final ProductDeliveryMethod? deliveryMethod;
  final String? deliveryAddress;
  final String? notes;
  final String? cancellationReason;
  final String? returnStatus;
  final UpcyclingQuote? quote;
  final Map<String, String> formValues;
  final bool wantsBatikAccent;

  static const _editableTextFields = [
    'current_item_form',
    'current_item_form_other',
    'fabric',
    'fabric_other_description',
    'has_batik_pattern',
    'fabric_condition',
    'fabric_dimensions',
    'category',
    'product',
    'custom_product',
    'batik_motif',
    'motif_placement',
    'notes',
    'whatsapp',
  ];

  bool get canEdit => request.statusCode == 'PENDING_ASSIGNMENT';

  bool get awaitsFabric => request.statusCode == 'AWAITING_FABRIC';

  bool get canReviewQuote =>
      request.statusCode == 'AWAITING_APPROVAL' && quote != null;

  bool get awaitsDeliveryDetails =>
      request.statusCode == 'AWAITING_DELIVERY_DETAILS';

  bool get canConfirmReceipt => request.statusCode == 'READY';

  bool get canCancel => switch (request.statusCode) {
    'PENDING_ASSIGNMENT' ||
    'PENDING_REVIEW' ||
    'AWAITING_FABRIC' ||
    'INSPECTION' => true,
    _ => false,
  };

  static String? _optionalText(Object? value) {
    final text = (value as String?)?.trim();
    return text == null || text.isEmpty ? null : text;
  }

  static List<String> _photos(Object? values) => [
    for (final item in (values as List<dynamic>? ?? const []))
      ?_optionalText(item),
  ];
}

class UpcyclingQuote {
  const UpcyclingQuote({
    required this.total,
    this.work,
    this.batik,
    this.additionalFee,
    this.additionalFeeLabel,
    this.notes,
  });

  static UpcyclingQuote? fromResponse(Map<String, dynamic> json) {
    final total = _amount(json['quoted_price']);
    if (total == null) return null;
    return UpcyclingQuote(
      total: total,
      work: _amount(json['work_price']),
      batik: _amount(json['batik_material_price']),
      additionalFee: _amount(json['additional_fee_amount']),
      additionalFeeLabel: UpcyclingRequestDetail._optionalText(
        json['additional_fee_type'],
      ),
      notes: UpcyclingRequestDetail._optionalText(json['quotation_notes']),
    );
  }

  final double total;
  final double? work;
  final double? batik;
  final double? additionalFee;
  final String? additionalFeeLabel;
  final String? notes;

  static double? _amount(Object? value) {
    final amount = double.tryParse(value?.toString() ?? '');
    return amount != null && amount.isFinite && amount >= 0 ? amount : null;
  }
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
