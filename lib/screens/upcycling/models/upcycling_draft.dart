import 'package:file_selector/file_selector.dart';

import 'upcycling_request.dart';

class UpcyclingDraft {
  UpcyclingDraft()
    : _fields = {'quantity': '1'},
      requestId = null,
      savedFabricPhotos = const [],
      savedReferencePhotos = const [],
      wantsBatikAccent = false;

  UpcyclingDraft.edit(UpcyclingRequestDetail detail)
    : _fields = Map.of(detail.formValues),
      requestId = detail.request.id,
      savedFabricPhotos = List.of(detail.fabricPhotos),
      savedReferencePhotos = List.of(detail.referencePhotos),
      wantsBatikAccent = detail.wantsBatikAccent {
    for (final (field, options) in [
      ('current_item_form', upcyclingItemForms),
      ('fabric', upcyclingFabrics),
      ('has_batik_pattern', upcyclingPatterns),
      ('fabric_condition', upcyclingConditions),
      ('category', upcyclingCategories),
    ]) {
      if (!options.containsKey(_fields[field])) _fields.remove(field);
    }
    final category = _fields['category'];
    final product = _fields['product'];
    if (category == null ||
        (product != 'LAINNYA' &&
            !(upcyclingProducts[category]?.containsKey(product) ?? false))) {
      _fields.remove('product');
    }
  }

  final Map<String, String> _fields;
  final String? requestId;
  final List<String> savedFabricPhotos;
  final List<String> savedReferencePhotos;
  List<XFile> fabricPhotos = const [];
  List<XFile> referencePhotos = const [];
  bool wantsBatikAccent;

  bool get isEditing => requestId != null;

  String? value(String field) => _fields[field];

  void update(String field, String? value) {
    if (value == null) {
      _fields.remove(field);
    } else {
      _fields[field] = value;
    }
  }

  Map<String, String> toFields() {
    final payload = {
      for (final entry in _fields.entries)
        if (isEditing || entry.value.trim().isNotEmpty)
          entry.key: entry.value.trim(),
      'wants_batik_accent': wantsBatikAccent.toString(),
    };
    if (value('current_item_form') != 'OTHER') {
      payload.remove('current_item_form_other');
    }
    if (value('fabric') != 'OTHER') payload.remove('fabric_other_description');
    if (value('product') != 'LAINNYA') payload.remove('custom_product');
    if (!wantsBatikAccent) {
      payload.remove('batik_motif');
      payload.remove('motif_placement');
    }
    return payload;
  }
}

const upcyclingItemForms = {
  'PANTS': 'Celana',
  'TOP': 'Kaos / Kemeja',
  'JACKET': 'Jaket / Outer',
  'FABRIC': 'Potongan kain',
  'OTHER': 'Lainnya',
};

const upcyclingFabrics = {
  'DENIM': 'Denim/jeans',
  'COTTON': 'Katun',
  'SYNTHETIC': 'Sintetis (misalnya polyester)',
  'MIXED': 'Bahan campuran',
  'OTHER': 'Lainnya',
  'UNKNOWN': 'Tidak tahu',
};

const upcyclingPatterns = {
  'YES': 'Ya, bermotif batik',
  'NO': 'Tidak',
  'UNSURE': 'Tidak yakin',
};

const upcyclingConditions = {
  'GOOD': 'Baik',
  'FAIR': 'Cukup',
  'LIGHT_DAMAGE': 'Rusak ringan',
};

const upcyclingCategories = {
  'TAS': 'Tas',
  'POUCH': 'Pouch',
  'PAKAIAN': 'Pakaian',
  'AKSESORIS': 'Aksesori',
  'RUMAH_TANGGA': 'Perlengkapan Rumah',
  'LAINNYA': 'Lainnya',
};

const upcyclingProducts = {
  'TAS': {
    'TOTE_BAG': 'Tote Bag',
    'SLING_BAG': 'Sling Bag',
    'BACKPACK': 'Backpack',
    'SHOULDER_BAG': 'Shoulder Bag',
  },
  'POUCH': {
    'POUCH': 'Pouch',
    'PENCIL_CASE': 'Tempat Pensil',
    'MAKEUP_POUCH': 'Pouch Kosmetik',
    'LAPTOP_SLEEVE': 'Sleeve Laptop',
  },
  'PAKAIAN': {'KEMEJA': 'Kemeja', 'OUTER': 'Outer', 'ROK': 'Rok'},
  'AKSESORIS': {
    'AKSESORIS': 'Aksesori',
    'SCRUNCHIE': 'Scrunchie',
    'BUCKET_HAT': 'Bucket Hat',
    'HEADBAND': 'Headband',
    'KEYCHAIN': 'Gantungan Kunci Kain',
  },
  'RUMAH_TANGGA': {'SARUNG_BANTAL': 'Sarung Bantal'},
  'LAINNYA': <String, String>{},
};

const upcyclingCustomProductLabel = 'Tulis sendiri';
const upcyclingPhotoLimit = 3;
const upcyclingPhotoMaxBytes = 5 * 1024 * 1024;
