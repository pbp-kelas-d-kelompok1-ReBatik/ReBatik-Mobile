import 'package:flutter/material.dart';

// Data rekening/nomor tujuan pembayaran. GANTI dengan data asli ReBatik.
const String kEwalletNumber = '0812 0000 0000';
const String kEwalletAccountName = 'ReBatik';
const String kBankName = 'BCA';
const String kBankNumber = '1234 5678 90';
const String kBankAccountName = 'ReBatik Nusantara';

// Batas waktu pembayaran sejak pesanan dibuat.
const Duration kPaymentDeadline = Duration(hours: 24);

// Satu pilihan metode pembayaran di form dan halaman instruksi.
class PaymentMethodInfo {
  const PaymentMethodInfo({
    required this.key,
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.hint,
    this.badge,
    this.accountNumber,
    this.accountName,
    this.needsProof = true,
  });

  // Kunci yang dikirim ke server (payment_method).
  final String key;
  final String label;
  final String subtitle;
  final IconData icon;

  // Teks "Petunjuk Pembayaran" di form.
  final String hint;

  // Label kecil di kanan (mis. nama bank).
  final String? badge;

  // Nomor tujuan yang bisa disalin (null kalau tidak ada).
  final String? accountNumber;
  final String? accountName;

  // False untuk COD: tidak ada bukti transfer.
  final bool needsProof;

  // Langkah-langkah di halaman instruksi; [total] sudah berformat rupiah.
  List<String> steps(String total) {
    switch (key) {
      case 'cod':
        return [
          'Pesananmu akan diproses dan dikirim ke alamat tujuan.',
          'Siapkan uang tunai sebesar $total.',
          'Bayar langsung ke kurir saat barang tiba.',
        ];
      case 'card':
        return [
          'Admin akan menghubungi nomor teleponmu untuk mengirim tautan pembayaran kartu.',
          'Lakukan pembayaran sebesar $total.',
          'Simpan bukti pembayaran (screenshot / foto).',
          'Kembali ke aplikasi dan tekan “Saya Sudah Membayar”.',
        ];
      default:
        return [
          key == 'ewallet'
              ? 'Transfer melalui E-Wallet ke nomor berikut:'
              : 'Transfer ke rekening berikut:',
          'Lakukan pembayaran sebesar $total.',
          'Simpan bukti transfer (screenshot / foto).',
          'Kembali ke aplikasi dan tekan “Saya Sudah Membayar”.',
        ];
    }
  }
}

// Empat pilihan yang tampil di form pemesanan.
const List<PaymentMethodInfo> kPaymentMethods = [
  PaymentMethodInfo(
    key: 'ewallet',
    label: 'E-Wallet',
    subtitle: 'QRIS, GoPay, OVO, DANA, ShopeePay',
    icon: Icons.account_balance_wallet_outlined,
    hint:
        'Transfer melalui E-Wallet ke $kEwalletNumber (a.n. $kEwalletAccountName). '
        'Setelah pembayaran, kamu akan mendapatkan konfirmasi pesanan.',
    badge: 'E-Wallet',
    accountNumber: kEwalletNumber,
    accountName: kEwalletAccountName,
  ),
  PaymentMethodInfo(
    key: 'bank',
    label: 'Transfer Bank (Virtual Account)',
    subtitle: 'BCA, BRI, Mandiri, BNI',
    icon: Icons.account_balance_outlined,
    hint:
        'Transfer ke rekening $kBankName $kBankNumber (a.n. $kBankAccountName). '
        'Gunakan nominal sesuai total pesanan.',
    badge: kBankName,
    accountNumber: kBankNumber,
    accountName: kBankAccountName,
  ),
  PaymentMethodInfo(
    key: 'card',
    label: 'Kartu Debit / Kredit',
    subtitle: 'Visa, Mastercard, JCB',
    icon: Icons.credit_card_outlined,
    hint:
        'Admin akan menghubungi nomor teleponmu untuk mengirim tautan '
        'pembayaran kartu setelah pesanan dibuat.',
    badge: 'Kartu',
  ),
  PaymentMethodInfo(
    key: 'cod',
    label: 'COD (Bayar di Tempat)',
    subtitle: 'Bayar saat pesanan diterima',
    icon: Icons.local_shipping_outlined,
    hint:
        'Bayar saat barang tiba di alamatmu. Pastikan kamu atau penerima '
        'siap melakukan pembayaran kepada kurir.',
    badge: 'COD',
    needsProof: false,
  ),
];

// Cari info metode dari kunci server; metode lama (qris/va) dipetakan
// ke yang paling mirip.
PaymentMethodInfo paymentMethodFor(String key) {
  final normalized = switch (key) {
    'va' => 'bank',
    'qris' => 'ewallet',
    _ => key,
  };
  for (final method in kPaymentMethods) {
    if (method.key == normalized) return method;
  }
  return kPaymentMethods.first;
}
