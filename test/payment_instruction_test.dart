import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rebatik_mobile/screens/batik_custom/models/custom_models.dart';
import 'package:rebatik_mobile/screens/batik_custom/models/payment_methods.dart';
import 'package:rebatik_mobile/screens/batik_custom/payment_instruction_page.dart';

Map<String, dynamic> _orderJson({
  String payment = 'bank',
  int unitPrice = 125000,
  int total = 237500,
  String voucher = 'REBATIK MANIS',
}) => {
  'id': 9,
  'motif_name': 'Kawung',
  'palette_name': 'Earthy',
  'design_option_name': 'Kemeja Slim',
  'product_type_display': 'Kemeja',
  'material': 'Katun Premium',
  'quantity': 2,
  'unit': 'pcs',
  'recipient_name': 'Alisa',
  'phone': '081234567890',
  'address': 'Jl. Margonda',
  'province': 'Jawa Barat',
  'city': 'Depok',
  'district': '',
  'postal_code': '16424',
  'payment_method': payment,
  'payment_method_display': 'Transfer Bank',
  'unit_price': unitPrice,
  'voucher_code': voucher,
  'discount_percent': 5,
  'total_price': total,
  'status': 'pending',
  'status_display': 'Menunggu konfirmasi',
  'created_at': '2026-12-07T10:30:00Z',
};

void main() {
  test('batas waktu diformat dalam WIB', () {
    expect(
      formatDeadlineWib(DateTime.utc(2026, 12, 8, 10, 30)),
      'Sel, 8 Des 2026, 17.30 WIB',
    );
  });

  test('hitung mundur diformat HH:MM:SS dan tidak negatif', () {
    expect(
      formatCountdown(const Duration(hours: 23, minutes: 59, seconds: 59)),
      '23:59:59',
    );
    expect(formatCountdown(const Duration(seconds: -5)), '00:00:00');
  });

  test('potongan voucher dihitung dari total server', () {
    final order = BatikOrder.fromJson(_orderJson());
    expect(order.subtotal, 250000);
    expect(order.discountAmount, 12500);
    final plain = BatikOrder.fromJson(_orderJson(total: 250000, voucher: ''));
    expect(plain.discountAmount, 0);
  });

  test('metode lama dipetakan ke metode baru', () {
    expect(paymentMethodFor('qris').key, 'ewallet');
    expect(paymentMethodFor('va').key, 'bank');
    expect(paymentMethodFor('cod').needsProof, isFalse);
  });

  testWidgets('halaman instruksi menampilkan total dan langkah bayar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: PaymentInstructionPage(
          order: BatikOrder.fromJson(_orderJson()),
          // Satu detik setelah pesanan dibuat: sisa waktu 24 jam - 1 detik.
          now: () => DateTime.utc(2026, 12, 7, 10, 30, 1),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Pesanan Berhasil Dibuat!'), findsOneWidget);
    expect(find.text('Rp250.000'), findsOneWidget);
    expect(find.text('- Rp12.500'), findsOneWidget);
    expect(find.text('Rp237.500'), findsWidgets);
    expect(find.text('Salin Nomor'), findsOneWidget);
    expect(find.text('23:59:59'), findsOneWidget);

    // Lepas halaman supaya timer hitung mundur berhenti.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('COD tidak menampilkan batas waktu dan tombol bayar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: PaymentInstructionPage(
          order: BatikOrder.fromJson(_orderJson(payment: 'cod')),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Batas Waktu Pembayaran'), findsNothing);
    expect(find.text('Saya Sudah Membayar'), findsNothing);
    expect(find.text('Lihat Detail Pesanan'), findsOneWidget);
  });
}