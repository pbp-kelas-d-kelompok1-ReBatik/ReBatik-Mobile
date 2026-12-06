/// Satu motif dari endpoint `/api/v1/batik-story/motifs/`.
///
/// Nama field mengikuti `BatikMotifSerializer` di backend Django.
class StoryMotif {
  const StoryMotif({
    required this.id,
    required this.name,
    required this.origin,
    required this.originDisplay,
    required this.description,
    required this.philosophy,
    this.imageUrl,
    this.favoriteCount = 0,
    this.isFavorited = false,
  });

  /// UUID publik motif (`id_story` di web).
  final String id;
  final String name;

  /// Kode daerah, contoh `YOGYAKARTA`.
  final String origin;

  /// Nama daerah untuk ditampilkan, contoh `Yogyakarta`.
  final String originDisplay;
  final String description;
  final String philosophy;
  final String? imageUrl;
  final int favoriteCount;
  final bool isFavorited;

  factory StoryMotif.fromJson(Map<String, dynamic> json) {
    final image = (json['gambar_url'] as String?)?.trim();
    return StoryMotif(
      id: json['id'].toString(),
      name: (json['nama'] ?? '').toString(),
      origin: (json['asal'] ?? '').toString(),
      originDisplay: (json['asal_display'] ?? '').toString(),
      description: (json['deskripsi'] ?? '').toString(),
      philosophy: (json['filosofi'] ?? '').toString(),
      imageUrl: (image == null || image.isEmpty) ? null : image,
      favoriteCount: (json['favorite_count'] as num?)?.toInt() ?? 0,
      isFavorited: json['is_favorited'] == true,
    );
  }

  StoryMotif copyWith({int? favoriteCount, bool? isFavorited}) => StoryMotif(
        id: id,
        name: name,
        origin: origin,
        originDisplay: originDisplay,
        description: description,
        philosophy: philosophy,
        imageUrl: imageUrl,
        favoriteCount: favoriteCount ?? this.favoriteCount,
        isFavorited: isFavorited ?? this.isFavorited,
      );

  /// Label lokasi di kartu. Web memakai "Nusantara" bila daerah kosong.
  String get locationLabel => originDisplay.isEmpty ? 'Nusantara' : originDisplay;
}

/// Pilihan asal daerah dari `/api/v1/batik-story/origins/`.
class StoryOrigin {
  const StoryOrigin(this.value, this.label);

  final String value;
  final String label;

  factory StoryOrigin.fromJson(Map<String, dynamic> json) =>
      StoryOrigin(json['value'].toString(), json['label'].toString());

  /// Label untuk [value], atau null bila tidak ada di [origins].
  static String? labelOf(List<StoryOrigin> origins, String value) {
    for (final origin in origins) {
      if (origin.value == value) return origin.label;
    }
    return null;
  }
}

/// Isian form tambah/edit motif (hanya staff).
class StoryMotifDraft {
  const StoryMotifDraft({
    required this.name,
    required this.origin,
    required this.description,
    required this.philosophy,
  });

  final String name;
  final String origin;
  final String description;
  final String philosophy;

  Map<String, String> toJson() => {
        'nama': name,
        'asal': origin,
        'deskripsi': description,
        'filosofi': philosophy,
      };
}
