import 'package:flutter/material.dart';

import 'package:rebatik_mobile/core/theme/app_colors.dart';

// Pilihan sama dengan form web.
const Map<String, String> kFashionPreferences = {
  'women': 'Fashion perempuan',
  'men': 'Fashion laki-laki',
  'unisex': 'Fashion untuk semua',
};

const Map<String, String> kLayouts = {
  'single': 'Single Motif',
  'grid': 'Grid',
  'brick': 'Brick',
  'half_drop': 'Half Drop',
  'mirror': 'Mirror',
};

const Map<String, String> kBackgrounds = {
  'plain': 'Plain',
  'cream': 'Warm Cream',
  'paper': 'Textured Paper',
};

// Warna latar kanvas.
const Map<String, Color> kBackgroundColors = {
  'plain': AppColors.customCanvasPlain,
  'cream': AppColors.customCanvasCream,
  'paper': AppColors.customCanvasPaper,
};

const List<String> kDefaultSwatches = AppColors.customSwatches;

const Map<String, String> kProductTypes = {
  'fabric': 'Kain Batik',
  'shirt': 'Kemeja',
  'outer': 'Outer',
  'dress': 'Dress',
  'skirt': 'Rok',
  'pants': 'Celana',
  'hijab': 'Hijab',
  'tote_bag': 'Tote Bag',
  'pouch': 'Pouch',
  'sling_bag': 'Tas Selempang',
  'accessories': 'Aksesori',
  'home_decor': 'Dekorasi Rumah',
};

const List<String> kMaterials = [
  'Katun Premium',
  'Katun Poplin',
  'Rayon',
  'Satin',
];

const Map<String, String> kSizes = {
  '': 'Pilih ukuran',
  'S': 'S',
  'M': 'M',
  'L': 'L',
  'XL': 'XL',
  'XXL': 'XXL',
};

const Map<String, String> kSleeves = {
  '': 'Tidak berlaku',
  'short': 'Lengan pendek',
  'long': 'Lengan panjang',
  'sleeveless': 'Tanpa lengan',
};

const Map<String, String> kFits = {
  '': 'Pilih potongan',
  'regular': 'Regular fit',
  'slim': 'Slim fit',
  'oversized': 'Oversized',
  'loose': 'Loose fit',
};

const Map<String, String> kPlacements = {
  '': 'Pilih posisi motif',
  'all_over': 'Seluruh permukaan',
  'front': 'Bagian depan',
  'back': 'Bagian belakang',
  'sleeve': 'Bagian lengan',
  'border': 'Bagian tepi',
};

const Map<String, String> kUnits = {'pcs': 'Pcs', 'meter': 'Meter'};

const Map<String, String> kPayments = {
  'bank': 'Transfer Bank',
  'ewallet': 'E-Wallet',
  'va': 'Virtual Account',
  'qris': 'QRIS',
  'card': 'Kartu Debit / Kredit',
  'cod': 'COD (Bayar di Tempat)',
};

String _str(dynamic v) => v == null ? '' : v.toString();

int _int(dynamic v, [int fallback = 0]) {
  if (v is int) return v;
  if (v is num) return v.round();
  return int.tryParse(_str(v)) ?? fallback;
}

// Ubah "#rrggbb" jadi Color.
Color parseHexColor(String hex, [Color fallback = AppColors.customTint]) {
  var value = hex.trim();
  if (value.startsWith('#')) value = value.substring(1);
  if (value.length == 3) {
    value = value.split('').map((c) => '$c$c').join();
  }
  if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(value)) return fallback;
  return Color(0xFF000000 | int.parse(value, radix: 16));
}

bool isValidHexColor(String hex) =>
    RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(hex.trim());

// Format Rupiah, mis. Rp150.000.
String rupiah(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return 'Rp$buffer';
}

class StyleOption {
  const StyleOption({
    required this.id,
    required this.name,
    required this.description,
    required this.detail,
    required this.gender,
    required this.imageUrl,
  });

  final int id;
  final String name;
  final String description;
  final String detail;
  final String gender;
  final String imageUrl;

  factory StyleOption.fromJson(Map<String, dynamic> json) => StyleOption(
    id: _int(json['id']),
    name: _str(json['name']),
    description: _str(json['description']),
    detail: _str(json['detail']),
    gender: _str(json['gender']),
    imageUrl: _str(json['image_url']),
  );
}

class ColorPaletteOption {
  const ColorPaletteOption({
    required this.id,
    required this.name,
    required this.description,
    required this.colors,
    required this.imageUrl,
  });

  final int id;
  final String name;
  final String description;

  // Kode warna hex.
  final List<String> colors;
  final String imageUrl;

  factory ColorPaletteOption.fromJson(Map<String, dynamic> json) {
    final raw = json['colors'];
    return ColorPaletteOption(
      id: _int(json['id']),
      name: _str(json['name']),
      description: _str(json['description']),
      colors: raw is List ? [for (final c in raw) _str(c)] : const [],
      imageUrl: _str(json['image_url']),
    );
  }
}

class RecommendedMotif {
  const RecommendedMotif({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.preferences,
  });

  final int id;
  final String name;
  final String description;
  final String imageUrl;
  final List<String> preferences;

  factory RecommendedMotif.fromJson(Map<String, dynamic> json) {
    final prefs = json['preferences'];
    return RecommendedMotif(
      id: _int(json['id']),
      name: _str(json['name']),
      description: _str(json['description']),
      imageUrl: _str(json['image_url']),
      preferences: prefs is List ? [for (final p in prefs) _str(p)] : const [],
    );
  }
}

class ProductOption {
  const ProductOption({
    required this.id,
    required this.productType,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.price,
  });

  final int id;
  final String productType;
  final String name;
  final String description;
  final String imageUrl;

  // Harga satuan (rupiah).
  final int price;

  factory ProductOption.fromJson(Map<String, dynamic> json) => ProductOption(
    id: _int(json['id']),
    productType: _str(json['product_type']),
    name: _str(json['name']),
    description: _str(json['description']),
    imageUrl: _str(json['image_url']),
    price: _int(json['price']),
  );
}

// Pengaturan pola buat kanvas & pratinjau.
@immutable
class PatternSettings {
  const PatternSettings({
    this.layout = 'single',
    this.scale = 100,
    this.gap = 50,
    this.rotation = 0,
    this.background = 'cream',
    this.color = AppColors.customTintHex,
    this.colorApplied = false,
  });

  // Nilai awal studio.
  static const PatternSettings initial = PatternSettings();

  final String layout;

  // 50-150 di studio, 40-220 di desain tersimpan.
  final int scale;

  // Kerapatan 0-100.
  final int gap;

  // Derajat -180..180.
  final int rotation;
  final String background;
  final String color;

  // false = pakai warna asli motif.
  final bool colorApplied;

  PatternSettings copyWith({
    String? layout,
    int? scale,
    int? gap,
    int? rotation,
    String? background,
    String? color,
    bool? colorApplied,
  }) => PatternSettings(
    layout: layout ?? this.layout,
    scale: scale ?? this.scale,
    gap: gap ?? this.gap,
    rotation: rotation ?? this.rotation,
    background: background ?? this.background,
    color: color ?? this.color,
    colorApplied: colorApplied ?? this.colorApplied,
  );

  // Pratinjau dari desain tersimpan.
  factory PatternSettings.fromSaved(SavedDesign design) => PatternSettings(
    layout: design.layout,
    scale: design.scale,
    gap: (design.gap / 0.6).round().clamp(0, 100).toInt(),
    rotation: design.rotation,
    background: 'cream',
    color: design.color,
    colorApplied: design.tint > 0,
  );

  // Snapshot buat design_settings pesanan.
  Map<String, dynamic> toOrderSnapshot() => {
    'layout': layout,
    'scale': '$scale',
    'gap': '$gap',
    'rotation': '$rotation',
    'background': background,
    'color': color,
  };

  // Ubah ke field SavedDesign, nilai disesuaikan batas server.
  Map<String, dynamic> toSavedFields() {
    final normalized = ((rotation % 360) + 360) % 360;
    final snapped = ((normalized / 90).round() * 90) % 360;
    return {
      'layout': layout,
      'scale': scale.clamp(40, 220),
      'rotation': snapped,
      'gap': (gap * 0.6).round().clamp(0, 60),
      'color': color,
      'tint': colorApplied ? 70 : 0,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is PatternSettings &&
      other.layout == layout &&
      other.scale == scale &&
      other.gap == gap &&
      other.rotation == rotation &&
      other.background == background &&
      other.color == color &&
      other.colorApplied == colorApplied;

  @override
  int get hashCode => Object.hash(
    layout,
    scale,
    gap,
    rotation,
    background,
    color,
    colorApplied,
  );
}

class SavedDesign {
  const SavedDesign({
    required this.id,
    required this.title,
    required this.motifId,
    required this.motifName,
    required this.motifImageUrl,
    required this.paletteId,
    required this.paletteName,
    required this.layout,
    required this.scale,
    required this.rotation,
    required this.gap,
    required this.color,
    required this.tint,
    required this.isPublic,
    required this.createdAt,
  });

  final int id;
  final String title;
  final int motifId;
  final String motifName;
  final String motifImageUrl;
  final int? paletteId;
  final String paletteName;
  final String layout;
  final int scale;
  final int rotation;
  final int gap;
  final String color;
  final int tint;
  final bool isPublic;
  final DateTime? createdAt;

  String get layoutLabel => kLayouts[layout] ?? layout;

  factory SavedDesign.fromJson(Map<String, dynamic> json) => SavedDesign(
    id: _int(json['id']),
    title: _str(json['title']),
    motifId: _int(json['motif']),
    motifName: _str(json['motif_name']),
    motifImageUrl: _str(json['motif_image_url']),
    paletteId: json['palette'] == null ? null : _int(json['palette']),
    paletteName: _str(json['palette_name']),
    layout: _str(json['layout']),
    scale: _int(json['scale'], 100),
    rotation: _int(json['rotation']),
    gap: _int(json['gap'], 50),
    color: _str(json['color']).isEmpty
        ? AppColors.customTintHex
        : _str(json['color']),
    tint: _int(json['tint']),
    isPublic: json['is_public'] == true,
    createdAt: DateTime.tryParse(_str(json['created_at']))?.toLocal(),
  );
}

class BatikOrder {
  const BatikOrder({
    required this.id,
    required this.motifName,
    required this.paletteName,
    required this.designOptionName,
    required this.productTypeDisplay,
    required this.material,
    required this.quantity,
    required this.unit,
    required this.recipientName,
    required this.phone,
    required this.address,
    required this.province,
    required this.city,
    required this.district,
    required this.postalCode,
    required this.paymentMethodDisplay,
    required this.totalPrice,
    required this.status,
    required this.statusDisplay,
    required this.createdAt,
    this.paymentMethod = '',
    this.unitPrice = 0,
    this.voucherCode = '',
    this.discountPercent = 0,
    this.deliveryMethod = '',
    this.dropoffName = '',
    this.dropoffAddress = '',
    this.dropoffHours = '',
  });

  final int id;
  final String motifName;
  final String paletteName;
  final String designOptionName;
  final String productTypeDisplay;
  final String material;
  final int quantity;
  final String unit;
  final String recipientName;
  final String phone;
  final String address;
  final String province;
  final String city;
  final String district;
  final String postalCode;
  final String paymentMethodDisplay;
  final int totalPrice;
  final String status;
  final String statusDisplay;
  final DateTime? createdAt;

  // Kunci metode bayar (mis. 'ewallet'), harga satuan, dan voucher dari server.
  final String paymentMethod;
  final int unitPrice;
  final String voucherCode;
  final int discountPercent;

  // 'KURIR' atau 'DROP_OFF'. Kosong untuk pesanan lama.
  final String deliveryMethod;

  // Titik drop-off pilihan
  final String dropoffName;
  final String dropoffAddress;
  final String dropoffHours;

  // Pesanan diambil di Drop-off Point, bukan dikirim kurir.
  bool get isDropOff => deliveryMethod == 'DROP_OFF';

  // Subtotal sebelum potongan voucher.
  int get subtotal => unitPrice > 0 ? unitPrice * quantity : totalPrice;

  // Potongan voucher yang benar-benar sudah diterapkan server.
  int get discountAmount {
    final diff = subtotal - totalPrice;
    return diff > 0 ? diff : 0;
  }

  // Nomor pesanan, mis. #RB-12.
  String get code => '#RB-$id';

  bool get isCancelled {
    final s = status.toLowerCase();
    return s.contains('cancel') || s.contains('batal');
  }

  // Boleh dibatalkan selama masih menunggu / dikonfirmasi.
  bool get canCancel {
    if (isCancelled) return false;
    // sama dengan backend: hanya pending / confirmed
    return status == 'pending' || status == 'confirmed';
  }

  BatikOrder _copy({
    String? status,
    String? statusDisplay,
    String? deliveryMethod,
    String? dropoffName,
    String? dropoffAddress,
    String? dropoffHours,
  }) => BatikOrder(
    id: id,
    motifName: motifName,
    paletteName: paletteName,
    designOptionName: designOptionName,
    productTypeDisplay: productTypeDisplay,
    material: material,
    quantity: quantity,
    unit: unit,
    recipientName: recipientName,
    phone: phone,
    address: address,
    province: province,
    city: city,
    district: district,
    postalCode: postalCode,
    paymentMethodDisplay: paymentMethodDisplay,
    totalPrice: totalPrice,
    status: status ?? this.status,
    statusDisplay: statusDisplay ?? this.statusDisplay,
    createdAt: createdAt,
    paymentMethod: paymentMethod,
    unitPrice: unitPrice,
    voucherCode: voucherCode,
    discountPercent: discountPercent,
    deliveryMethod: deliveryMethod ?? this.deliveryMethod,
    dropoffName: dropoffName ?? this.dropoffName,
    dropoffAddress: dropoffAddress ?? this.dropoffAddress,
    dropoffHours: dropoffHours ?? this.dropoffHours,
  );

  // Salinan pesanan berstatus dibatalkan.
  BatikOrder asCancelled() =>
      _copy(status: 'cancelled', statusDisplay: 'Dibatalkan');

  // Melengkapi info penerimaan dari pilihan pengguna bila server belum
  // mengembalikannya (server lama belum mengenal drop-off).
  BatikOrder withDelivery({
    required String method,
    String name = '',
    String address = '',
    String hours = '',
  }) {
    if (deliveryMethod.isNotEmpty) return this;
    return _copy(
      deliveryMethod: method,
      dropoffName: name,
      dropoffAddress: address,
      dropoffHours: hours,
    );
  }

  factory BatikOrder.fromJson(Map<String, dynamic> json) {
    // `dropoff_point` bisa berupa objek (serializer bersarang) atau id.
    final point = json['dropoff_point'];
    final pointMap = point is Map<String, dynamic> ? point : null;
    return BatikOrder(
      id: _int(json['id']),
      motifName: _str(json['motif_name']),
      paletteName: _str(json['palette_name']),
      designOptionName: _str(json['design_option_name']),
      productTypeDisplay: _str(json['product_type_display']),
      material: _str(json['material']),
      quantity: _int(json['quantity'], 1),
      unit: _str(json['unit']),
      recipientName: _str(json['recipient_name']),
      phone: _str(json['phone']),
      address: _str(json['address']),
      province: _str(json['province']),
      city: _str(json['city']),
      district: _str(json['district']),
      postalCode: _str(json['postal_code']),
      paymentMethodDisplay: _str(json['payment_method_display']),
      totalPrice: _int(json['total_price']),
      status: _str(json['status']),
      statusDisplay: _str(json['status_display']),
      createdAt: DateTime.tryParse(_str(json['created_at']))?.toLocal(),
      paymentMethod: _str(json['payment_method']),
      unitPrice: _int(json['unit_price']),
      voucherCode: _str(json['voucher_code']),
      discountPercent: _int(json['discount_percent']),
      deliveryMethod: _str(json['delivery_method']),
      dropoffName: pointMap != null
          ? _str(pointMap['name'])
          : _str(json['dropoff_point_name']),
      dropoffAddress: pointMap != null ? _str(pointMap['address']) : '',
      dropoffHours: pointMap != null ? _str(pointMap['operating_hours']) : '',
    );
  }
}

// Data form pesanan (harga & status dari server).
class OrderDraft {
  const OrderDraft({
    required this.motifId,
    required this.paletteId,
    required this.styleName,
    required this.designSettings,
    required this.productType,
    required this.designOptionId,
    required this.material,
    required this.size,
    required this.sleeveType,
    required this.fitType,
    required this.motifPlacement,
    required this.customRequirements,
    required this.quantity,
    required this.unit,
    required this.notes,
    required this.recipientName,
    required this.phone,
    required this.address,
    required this.province,
    required this.city,
    required this.district,
    required this.postalCode,
    required this.paymentMethod,
    this.voucherCode,
    this.deliveryMethod,
    this.dropoffPointId,
  });

  final int motifId;
  final int? paletteId;
  final String styleName;
  final Map<String, dynamic> designSettings;
  final String productType;
  final int designOptionId;
  final String material;
  final String size;
  final String sleeveType;
  final String fitType;
  final String motifPlacement;
  final String customRequirements;
  final int quantity;
  final String unit;
  final String notes;
  final String recipientName;
  final String phone;
  final String address;
  final String province;
  final String city;
  final String district;
  final String postalCode;
  final String paymentMethod;

  // Kode voucher suara yang sudah diklaim (opsional).
  final String? voucherCode;

  // 'KURIR' atau 'DROP_OFF' (sama dengan Marketplace) dan id titik drop-off.
  // Null = tidak dikirim, mengikuti perilaku server lama.
  final String? deliveryMethod;
  final int? dropoffPointId;

  Map<String, dynamic> toJson() => {
    'motif': motifId,
    'palette': paletteId,
    'style_name': styleName,
    'design_settings': designSettings,
    'product_type': productType,
    'design_option': designOptionId,
    'material': material,
    'size': size,
    'sleeve_type': sleeveType,
    'fit_type': fitType,
    'motif_placement': motifPlacement,
    'custom_requirements': customRequirements,
    'quantity': quantity,
    'unit': unit,
    'notes': notes,
    'recipient_name': recipientName,
    'phone': phone,
    'address': address,
    'province': province,
    'city': city,
    'district': district,
    'postal_code': postalCode,
    'payment_method': paymentMethod,
    if (voucherCode != null) 'voucher_code': voucherCode,
    if (deliveryMethod != null) 'delivery_method': deliveryMethod,
    if (dropoffPointId != null) 'dropoff_point': dropoffPointId,
  };
}

// Pilihan user di langkah 1-3.
@immutable
class CustomFlow {
  const CustomFlow({required this.preference, this.style, this.palette});

  // women, men, atau unisex.
  final String preference;
  final StyleOption? style;
  final ColorPaletteOption? palette;

  CustomFlow copyWith({StyleOption? style, ColorPaletteOption? palette}) =>
      CustomFlow(
        preference: preference,
        style: style ?? this.style,
        palette: palette ?? this.palette,
      );
}
