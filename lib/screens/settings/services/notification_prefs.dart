/// Penyimpanan sementara (in-memory) pengaturan notifikasi.
///
/// Nilai awal mengikuti mockup. Saat endpoint backend tersedia, ganti isi
/// [save] dengan request ke server tanpa mengubah halamannya.
class NotificationPrefs {
  const NotificationPrefs({
    this.enabled = true,
    this.orders = true,
    this.donationUpcycling = true,
    this.promo = true,
    this.recommendation = false,
    this.email = true,
  });

  final bool enabled;
  final bool orders;
  final bool donationUpcycling;
  final bool promo;
  final bool recommendation;
  final bool email;

  NotificationPrefs copyWith({
    bool? enabled,
    bool? orders,
    bool? donationUpcycling,
    bool? promo,
    bool? recommendation,
    bool? email,
  }) {
    return NotificationPrefs(
      enabled: enabled ?? this.enabled,
      orders: orders ?? this.orders,
      donationUpcycling: donationUpcycling ?? this.donationUpcycling,
      promo: promo ?? this.promo,
      recommendation: recommendation ?? this.recommendation,
      email: email ?? this.email,
    );
  }

  static NotificationPrefs _current = const NotificationPrefs();

  static NotificationPrefs get current => _current;

  static Future<void> save(NotificationPrefs prefs) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    _current = prefs;
  }
}
