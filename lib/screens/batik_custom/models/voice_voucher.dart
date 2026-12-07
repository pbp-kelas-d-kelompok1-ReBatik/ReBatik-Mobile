import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

// Voucher suara: pengguna harus mengucapkan kalimat voucher yang didapat.
class VoiceVoucher {
  const VoiceVoucher({required this.phrase, required this.percent});

  // Kalimat yang harus diucapkan, mis. "REBATIK MANIS".
  final String phrase;

  // Potongan harga dalam persen.
  final int percent;

  // Kode yang dikirim ke server (huruf besar, tanpa spasi ganda).
  String get code => phrase.toUpperCase();

  // Potongan dalam rupiah untuk subtotal tertentu.
  int discountFor(int subtotal) => (subtotal * percent / 100).round();
}

const List<VoiceVoucher> kVoiceVouchers = [
  VoiceVoucher(phrase: 'REBATIK MANIS', percent: 5),
  VoiceVoucher(phrase: 'REBATIK JAYA', percent: 5),
  VoiceVoucher(phrase: 'REBATIK ISTIMEWA DIHATI', percent: 10),
  VoiceVoucher(phrase: 'REBATIK BANGGA BERBATIK', percent: 10),
  VoiceVoucher(phrase: 'REBATIK BERKAH NUSANTARA', percent: 10),
  VoiceVoucher(phrase: 'REBATIK INSPIRASI BATIK NUSANTARA', percent: 15),
  VoiceVoucher(phrase: 'REBATIK BORONG BAHAGIA', percent: 15),
];

const String _prefsKey = 'rebatik_voice_voucher';

// Voucher dibagikan acak per pengguna, lalu disimpan agar tidak berubah
// setiap kali halaman dibuka.
Future<VoiceVoucher> loadAssignedVoucher({
  SharedPreferences? prefs,
  Random? random,
}) async {
  final store = prefs ?? await SharedPreferences.getInstance();
  final saved = store.getString(_prefsKey);
  for (final voucher in kVoiceVouchers) {
    if (voucher.code == saved) return voucher;
  }
  final pick = kVoiceVouchers[(random ?? Random()).nextInt(kVoiceVouchers.length)];
  await store.setString(_prefsKey, pick.code);
  return pick;
}

// Hapus voucher tersimpan setelah dipakai supaya pesanan berikutnya
// mendapat voucher baru.
Future<void> clearAssignedVoucher({SharedPreferences? prefs}) async {
  final store = prefs ?? await SharedPreferences.getInstance();
  await store.remove(_prefsKey);
}

String _normalize(String text) => text
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

int _distance(String a, String b) {
  if (a == b) return 0;
  var prev = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final cur = List<int>.filled(b.length + 1, 0)..[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      cur[j] = [prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + cost].reduce(min);
    }
    prev = cur;
  }
  return prev[b.length];
}

// Cocokkan hasil pengenalan suara dengan kalimat voucher. Pengenalan suara
// jarang sempurna, jadi tiap kata boleh meleset sedikit ("rebatik" bisa
// terdengar "re batik"), tetapi urutan dan jumlah kata harus sama.
bool matchesVoucher(String spoken, VoiceVoucher voucher) {
  var heard = _normalize(spoken);
  final target = _normalize(voucher.phrase);
  if (heard.isEmpty) return false;
  if (heard == target) return true;

  // Ucapan "re batik" / "rebatik" disamakan.
  heard = heard.replaceAll('re batik', 'rebatik');
  if (heard == target) return true;

  final heardWords = heard.split(' ');
  final targetWords = target.split(' ');
  if (heardWords.length != targetWords.length) return false;
  for (var i = 0; i < targetWords.length; i++) {
    final allowed = targetWords[i].length >= 6 ? 2 : 1;
    if (_distance(heardWords[i], targetWords[i]) > allowed) return false;
  }
  return true;
}
