import 'package:flutter/material.dart';

/// Pilihan yang sama dengan form web (batik_custom/forms.py dan models.py).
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

/// Warna latar kanvas studio (sama dengan `backgrounds` di custom_studio.js).
const Map<String, Color> kBackgroundColors = {
  'plain': Color(0xFFF5E9D6),
  'cream': Color(0xFFF1DFC4),
  'paper': Color(0xFFEAD8BC),
};

const List<String> kDefaultSwatches = [
  '#874a29',
  '#c99a52',
  '#716743',
  '#f1dfc4',
  '#542f1c',
];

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
};

String _str(dynamic v) => v == null ? '' : v.toString();

int _int(dynamic v, [int fallback = 0]) {
  if (v is int) return v;
  if (v is num) return v.round();
  return int.tryParse(_str(v)) ?? fallback;
}

/// "#rrggbb" -> [Color]; nilai tidak valid memakai [fallback].
Color parseHexColor(String hex, [Color fallback = const Color(0xFF874A29)]) {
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

/// Format angka ke Rupiah, contoh: 150000 -> "Rp150.000".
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

  /// Kode warna hex dari server, contoh `#874a29`.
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

  /// Harga satuan (rupiah) dari katalog harga server.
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

/// Pengaturan pola yang dipakai kanvas studio dan pratinjau desain tersimpan.
@immutable
class PatternSettings {
  const PatternSettings({
    this.layout = 'single',
    this.scale = 100,
    this.gap = 50,
    this.rotation = 0,
    this.background = 'cream',
    this.color = '#874a29',
    this.colorApplied = false,
  });

  /// Nilai awal studio di web: tata letak single, latar krem, warna asli.
  static const PatternSettings initial = PatternSettings();

  final String layout;

  /// 50-150 di studio (web), 40-220 pada desain tersimpan.
  final int scale;

  /// Kerapatan 0-100 (studio web).
  final int gap;

  /// Derajat -180..180.
  final int rotation;
  final String background;
  final String color;

  /// `false` berarti motif memakai warna aslinya (belum memilih swatch).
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

  /// Pratinjau dari desain tersimpan. `gap` tersimpan 0-60 sedangkan kanvas
  /// memakai 0-100, dan tint > 0 berarti warna diterapkan.
  factory PatternSettings.fromSaved(SavedDesign design) => PatternSettings(
    layout: design.layout,
    scale: design.scale,
    gap: (design.gap / 0.6).round().clamp(0, 100).toInt(),
    rotation: design.rotation,
    background: 'cream',
    color: design.color,
    colorApplied: design.tint > 0,
  );

  /// Snapshot untuk `design_settings` pesanan. Web mengirim semuanya sebagai
  /// string dari query URL, jadi bentuk yang sama dipakai di sini.
  Map<String, dynamic> toOrderSnapshot() => {
    'layout': layout,
    'scale': '$scale',
    'gap': '$gap',
    'rotation': '$rotation',
    'background': background,
    'color': color,
  };

  /// Ubah ke field SavedDesign. Server hanya menerima rotasi 0/90/180/270,
  /// gap 0-60, dan scale 40-220, jadi nilai studio disesuaikan.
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
  int get hashCode =>
      Object.hash(layout, scale, gap, rotation, background, color, colorApplied);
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
    color: _str(json['color']).isEmpty ? '#874a29' : _str(json['color']),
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

  /// Nomor pesanan seperti di web, contoh `#RB-12`.
  String get code => '#RB-$id';

  bool get isCancelled {
    final s = status.toLowerCase();
    return s.contains('cancel') || s.contains('batal');
  }

  /// Pesanan masih boleh dibatalkan selama belum dibatalkan atau selesai.
  /// Server tetap penentu akhir dan menolak bila statusnya sudah tidak
  /// memungkinkan.
  bool get canCancel {
    if (isCancelled) return false;
    final s = status.toLowerCase();
    const closed = [
      'complete', 'done', 'finish', 'selesai', 'ship', 'kirim', 'deliver',
      'terima',
    ];
    return !closed.any(s.contains);
  }

  /// Salinan pesanan dengan status dibatalkan, dipakai setelah server
  /// menerima pembatalan.
  BatikOrder asCancelled() => BatikOrder(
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
    status: 'cancelled',
    statusDisplay: 'Dibatalkan',
    createdAt: createdAt,
  );

  factory BatikOrder.fromJson(Map<String, dynamic> json) => BatikOrder(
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
  );
}

/// Data form pesanan yang dikirim ke `POST /orders/`. Harga, total, dan status
/// sengaja tidak ada: semuanya ditentukan server.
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
  };
}

/// Pilihan pengguna di langkah 1-3 (di web disimpan di session Django).
@immutable
class CustomFlow {
  const CustomFlow({required this.preference, this.style, this.palette});

  /// `women`, `men`, atau `unisex`.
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