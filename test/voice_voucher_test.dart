import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rebatik_mobile/screens/notifications/notification_store.dart';
import 'package:rebatik_mobile/screens/batik_custom/models/voice_voucher.dart';

void main() {
  const manis = VoiceVoucher(phrase: 'REBATIK MANIS', percent: 5);
  const inspirasi = VoiceVoucher(
    phrase: 'REBATIK INSPIRASI BATIK NUSANTARA',
    percent: 15,
  );

  test('kalimat voucher yang diucapkan tepat dikenali', () {
    expect(matchesVoucher('rebatik manis', manis), isTrue);
    expect(matchesVoucher('Re Batik Manis', manis), isTrue);
    expect(matchesVoucher('REBATIK INSPIRASI BATIK NUSANTARA', inspirasi), isTrue);
  });

  test('kalimat yang salah ditolak', () {
    expect(matchesVoucher('', manis), isFalse);
    expect(matchesVoucher('rebatik jaya', manis), isFalse);
    expect(matchesVoucher('rebatik', manis), isFalse);
  });

  test('potongan harga dihitung dari persen', () {
    expect(manis.discountFor(250000), 12500);
    expect(inspirasi.discountFor(250000), 37500);
  });

  test('semua voucher punya persen yang wajar', () {
    for (final v in kVoiceVouchers) {
      expect(v.percent, inInclusiveRange(1, 50));
    }
  });

  test('notifikasi voucher masuk ke tab Info dan menambah angka lonceng', () {
    NotificationStore.clear();
    NotificationStore.add(
      AppNotification(
        key: 'voucher-test',
        kind: NotificationKind.promo,
        icon: Icons.local_offer_outlined,
        title: 'Voucher Berhasil Diklaim',
        message: 'Diskon 5%',
        createdAt: DateTime(2026, 12, 7),
      ),
    );
    expect(NotificationStore.items.value.single.kind, NotificationKind.promo);
    expect(NotificationStore.items.value.single.read, isFalse);
    NotificationStore.clear();
  });
}
