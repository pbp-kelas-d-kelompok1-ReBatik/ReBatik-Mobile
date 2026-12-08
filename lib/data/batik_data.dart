import 'package:flutter/material.dart';

import 'package:rebatik_mobile/core/theme/app_colors.dart';
import 'package:rebatik_mobile/models/batik_motif.dart';

// Katalog motif lokal (ringkasan, bisa disesuaikan dengan data web).
const List<BatikMotif> batikMotifs = [
  BatikMotif(
    id: 'parang',
    name: 'Parang',
    origin: 'Yogyakarta dan Surakarta',
    summary: 'Pola diagonal bersambung menyerupai ombak yang tak putus.',
    history:
        'Parang termasuk motif tertua dari lingkungan keraton Mataram. '
        'Pada masanya, beberapa ukuran parang hanya boleh dikenakan oleh '
        'kalangan tertentu di keraton.',
    philosophy:
        'Garis yang bersambung terus melambangkan semangat yang tidak pernah '
        'padam dan upaya menjaga kesinambungan hidup.',
    color: AppColors.soganBrown,
    tone: 'hangat',
  ),
  BatikMotif(
    id: 'kawung',
    name: 'Kawung',
    origin: 'Yogyakarta',
    summary: 'Empat lingkaran lonjong tersusun rapi seperti irisan buah.',
    history:
        'Kawung adalah salah satu motif geometris klasik Jawa yang sudah '
        'dikenal sejak lama dan sering muncul pada relief serta arca.',
    philosophy:
        'Susunan yang seimbang dan simetris dimaknai sebagai kesucian, '
        'keadilan, dan pengendalian diri.',
    color: AppColors.batikBlue,
    tone: 'dingin',
  ),
  BatikMotif(
    id: 'mega-mendung',
    name: 'Mega Mendung',
    origin: 'Cirebon',
    summary: 'Gambaran awan bergradasi dengan warna biru dan merah.',
    history:
        'Mega Mendung berkembang di pesisir Cirebon dan menunjukkan '
        'percampuran budaya setempat dengan pengaruh Tiongkok.',
    philosophy:
        'Awan pembawa hujan melambangkan kesabaran dan ketenangan, '
        'yaitu pemimpin yang meneduhkan.',
    color: AppColors.batikIndigo,
    tone: 'dingin',
  ),
  BatikMotif(
    id: 'truntum',
    name: 'Truntum',
    origin: 'Surakarta',
    summary: 'Taburan bunga kecil seperti bintang di langit malam.',
    history:
        'Truntum dikenal sebagai motif yang lazim dikenakan orang tua '
        'mempelai dalam rangkaian upacara pernikahan adat Jawa.',
    philosophy:
        'Kata truntum berarti tumbuh kembali, yaitu cinta yang bersemi '
        'lagi dan tuntunan bagi generasi berikutnya.',
    color: AppColors.terracottaDark,
    tone: 'hangat',
  ),
  BatikMotif(
    id: 'sido-mukti',
    name: 'Sido Mukti',
    origin: 'Surakarta dan Yogyakarta',
    summary: 'Motif pernikahan dengan unsur yang melambangkan kemakmuran.',
    history:
        'Sido Mukti banyak dipakai pada acara pernikahan dengan warna '
        'sogan yang khas.',
    philosophy:
        'Sido berarti jadi dan mukti berarti hidup berkecukupan, sehingga '
        'motif ini membawa harapan kehidupan yang sejahtera.',
    color: AppColors.marketplaceBrownLight,
    tone: 'hangat',
  ),
  BatikMotif(
    id: 'sekar-jagad',
    name: 'Sekar Jagad',
    origin: 'Jawa Tengah',
    summary: 'Kumpulan beragam bentuk yang disusun seperti peta bunga dunia.',
    history:
        'Sekar jagad menggabungkan banyak ragam hias dalam satu kain, '
        'sehingga tampilannya berbeda dari pola yang berulang.',
    philosophy:
        'Keberagaman yang tersusun indah melambangkan keindahan dunia dan '
        'kerukunan dalam perbedaan.',
    color: AppColors.batikSlate,
    tone: 'netral',
  ),
];

// Pilihan color palette untuk Batik Custom.
class BatikPalette {
  final String name;
  final String tone; // 'hangat', 'dingin', atau 'netral'
  final List<Color> colors;

  const BatikPalette(this.name, this.tone, this.colors);
}

const List<BatikPalette> batikPalettes = [
  BatikPalette('Sogan Klasik', 'hangat', [
    AppColors.marketplaceBrownDark,
    AppColors.marketplaceBrownLight,
    AppColors.soganGold,
  ]),
  BatikPalette('Terakota', 'hangat', [
    AppColors.terracottaDark,
    AppColors.terracotta,
    AppColors.terracottaLight,
  ]),
  BatikPalette('Indigo Laut', 'dingin', [
    AppColors.indigoDark,
    AppColors.indigoMedium,
    AppColors.indigoLight,
  ]),
  BatikPalette('Abu Netral', 'netral', [
    AppColors.slateDark,
    AppColors.slateMedium,
    AppColors.slateLight,
  ]),
];

const List<String> batikGenders = ['Perempuan', 'Laki-laki', 'Unisex'];
const List<String> batikStyles = ['Klasik', 'Modern', 'Kontemporer'];
const List<String> batikGarments = ['Kemeja', 'Dress', 'Outer', 'Kain panjang'];
