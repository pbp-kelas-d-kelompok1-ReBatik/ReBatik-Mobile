import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:rebatik_mobile/core/constants/app_assets.dart';
import 'package:rebatik_mobile/core/theme/app_colors.dart';
import 'package:rebatik_mobile/core/theme/app_fonts.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_home_app_bar.dart';
import 'package:rebatik_mobile/screens/batik_story/widgets/story_ornaments.dart';
import 'package:rebatik_mobile/screens/settings/widgets/settings_widgets.dart';
import 'package:rebatik_mobile/widgets/rebatik_bottom_nav.dart';

// Halaman Kebijakan dan Privasi: 10 bagian yang bisa dibuka-tutup.
class PrivacyPolicyPage extends StatefulWidget {
  const PrivacyPolicyPage({super.key});

  @override
  State<PrivacyPolicyPage> createState() => _PrivacyPolicyPageState();
}

class _PrivacyPolicyPageState extends State<PrivacyPolicyPage> {
  // Bagian yang sedang terbuka. Bagian 1 terbuka dari awal.
  final Set<int> _open = {0};

  void _toggle(int index) {
    setState(() {
      if (!_open.remove(index)) _open.add(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const ReBatikBottomNav(),
      backgroundColor: AppColors.storyMahogany,
      // Sudah di area pengaturan, lonceng gak pindah.
      appBar: RebatikHomeAppBar(onBellTap: () {}),
      body: SettingsSheet(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
          children: [
            const _Hero(),
            const SizedBox(height: 16),
            const _IntroCard(),
            const SizedBox(height: 18),
            for (var i = 0; i < _sections.length; i++) ...[
              _SectionCard(
                number: i + 1,
                section: _sections[i],
                expanded: _open.contains(i),
                onTap: () => _toggle(i),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 6),
            const Center(child: StoryDivider(lineWidth: 70)),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── Header ─────────────────────────

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kebijakan\ndan Privasi',
                  style: TextStyle(
                    fontFamily: AppFonts.garamond,
                    fontSize: 40,
                    height: 1.0,
                    fontWeight: FontWeight.w700,
                    color: AppColors.storyMahogany,
                  ),
                ),
                const SizedBox(height: 8),
                const StoryDivider(lineWidth: 40, color: AppColors.storyGoldDeep),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.storyCard,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.settingsOutline),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.event_available_outlined,
                        size: 18,
                        color: AppColors.storyMahogany,
                      ),
                      SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Berlaku sejak 7 Desember 2026',
                          style: TextStyle(
                            fontFamily: AppFonts.garamond,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.storyMahogany,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 150,
            height: 150,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Image.asset(
                  AppAssets.loveMascot,
                  width: 140,
                  fit: BoxFit.contain,
                  semanticLabel: 'Maskot ReBatik',
                ),
                Positioned(
                  right: -2,
                  bottom: 2,
                  child: Container(
                    width: 46,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.storyGold,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(10),
                        bottom: Radius.circular(26),
                      ),
                      border: Border.all(
                        color: AppColors.storyGoldDeep,
                        width: 2,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.settingsTileShadow,
                          blurRadius: 6,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.lock_outline_rounded,
                      size: 26,
                      color: AppColors.storyMahogany,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IntroCard extends StatelessWidget {
  const _IntroCard();

  @override
  Widget build(BuildContext context) {
    const body = TextStyle(
      fontFamily: AppFonts.garamond,
      fontSize: 16.5,
      height: 1.25,
      color: AppColors.storyInk,
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.storyCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.settingsOutline),
        boxShadow: const [
          BoxShadow(
            color: AppColors.settingsTileShadow,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(
                AppAssets.logo,
                width: 54,
                height: 54,
                fit: BoxFit.contain,
                semanticLabel: 'Logo ReBatik',
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Text(
                  'ReBatik adalah aplikasi untuk mengolah kain bekas dan '
                  'melestarikan batik. Aplikasi ini dikembangkan oleh '
                  'Kelompok 1 PBP-D, Fakultas Ilmu Komputer Universitas '
                  'Indonesia, sebagai proyek mata kuliah Pemrograman '
                  'Berbasis Platform semester Gasal 2026/2027. Akun dan '
                  'datamu tersimpan di server yang sama dengan situs web '
                  'ReBatik.',
                  style: body,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Center(child: StoryDivider(lineWidth: 50)),
          const SizedBox(height: 12),
          const Text(
            'Halaman ini menjelaskan data apa saja yang kami simpan, untuk '
            'apa, dan bagaimana kamu bisa mengelolanya.',
            style: body,
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Accordion ─────────────────────────

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.number,
    required this.section,
    required this.expanded,
    required this.onTap,
  });

  final int number;
  final _Section section;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final headFg = expanded ? AppColors.creamLight : AppColors.storyInk;
    return Semantics(
      container: true,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.storyCard,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.settingsOutline),
          boxShadow: const [
            BoxShadow(
              color: AppColors.settingsTileShadow,
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Material(
              color: expanded ? AppColors.storyMahogany : Colors.transparent,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: expanded
                              ? AppColors.storyMahoganyLight
                              : AppColors.storyMahogany,
                        ),
                        child: Icon(
                          section.icon,
                          size: 24,
                          color: AppColors.creamLight,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '$number. ${section.title}',
                          style: TextStyle(
                            fontFamily: AppFonts.garamond,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: headFg,
                          ),
                        ),
                      ),
                      AnimatedRotation(
                        turns: expanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 32,
                          color: expanded
                              ? AppColors.storyGoldLight
                              : AppColors.storyMahogany,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: expanded
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: section.body,
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section {
  const _Section(this.icon, this.title, this.body);

  final IconData icon;
  final String title;
  final List<Widget> body;
}

// ───────────────────────── Elemen isi ─────────────────────────

const TextStyle _bodyStyle = TextStyle(
  fontFamily: AppFonts.garamond,
  fontSize: 16.5,
  height: 1.28,
  color: AppColors.storyInk,
);

Widget _p(String text, {double bottom = 8}) => Padding(
  padding: EdgeInsets.only(bottom: bottom),
  child: Text(text, style: _bodyStyle),
);

// Sub-judul dengan ikon bulat (mis. "Mikrofon", "Galeri").
Widget _group(IconData icon, String title, List<Widget> children) => Container(
  margin: const EdgeInsets.only(bottom: 10),
  padding: const EdgeInsets.all(12),
  decoration: BoxDecoration(
    color: AppColors.settingsNoteSurface,
    borderRadius: BorderRadius.circular(18),
    border: Border.all(color: AppColors.settingsOutline),
  ),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.settingsIconSurface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 24, color: AppColors.storyInk),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontFamily: AppFonts.garamond,
                fontSize: 18.5,
                fontWeight: FontWeight.w700,
                color: AppColors.storyMahogany,
              ),
            ),
            const SizedBox(height: 2),
            ...children,
          ],
        ),
      ),
    ],
  ),
);

// Butir dengan judul tebal: "Pesanan Batik Custom: ...".
Widget _bullet(String lead, String text) => Padding(
  padding: const EdgeInsets.only(bottom: 5, left: 2),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Padding(
        padding: EdgeInsets.only(top: 8, right: 8),
        child: Icon(Icons.circle, size: 7, color: AppColors.storyMahogany),
      ),
      Expanded(
        child: Text.rich(
          TextSpan(
            children: [
              if (lead.isNotEmpty)
                TextSpan(
                  text: '$lead: ',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              TextSpan(text: text),
            ],
          ),
          style: _bodyStyle,
        ),
      ),
    ],
  ),
);

Widget _notice(IconData icon, String text) => Container(
  margin: const EdgeInsets.only(top: 2),
  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  decoration: BoxDecoration(
    color: AppColors.storyTagSurface.withValues(alpha: 0.55),
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: AppColors.settingsOutline),
  ),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 26, color: AppColors.storyMahogany),
      const SizedBox(width: 10),
      Expanded(child: Text(text, style: _bodyStyle)),
    ],
  ),
);

// ───────────────────────── Isi 10 bagian ─────────────────────────

const String _siteUrl = 'https://alisa-selvia-rebatik.pws.cs.ui.ac.id/';

class _SiteLink extends StatelessWidget {
  const _SiteLink();

  Future<void> _open(BuildContext context) async {
    final ok = await launchUrl(
      Uri.parse(_siteUrl),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Tidak bisa membuka situs.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return _group(Icons.language_rounded, 'Tim ReBatik', [
      _p('Kelompok 1 PBP-D, Fasilkom UI'),
      InkWell(
        onTap: () => _open(context),
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 4),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Situs: ',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                TextSpan(
                  text: _siteUrl,
                  style: TextStyle(
                    color: AppColors.storyGoldDeep,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ],
            ),
            style: _bodyStyle,
          ),
        ),
      ),
    ]);
  }
}

const List<String> _contactEmails = [
  'alisa.selvia@ui.ac.id',
  'ahyan.timuardi@ui.ac.id',
  'm.rezky@ui.ac.id',
  'rani.faizah@ui.ac.id',
  'ausy.dhafa@ui.ac.id',
];

class _EmailLink extends StatelessWidget {
  const _EmailLink(this.email);

  final String email;

  Future<void> _open(BuildContext context) async {
    final ok = await launchUrl(Uri(scheme: 'mailto', path: email));
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Tidak ada aplikasi email.')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _open(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Text(
          email,
          style: _bodyStyle.copyWith(
            color: AppColors.storyGoldDeep,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );
  }
}

final List<_Section> _sections = [
  _Section(Icons.storage_rounded, 'Data yang Kami Simpan', [
    _group(Icons.person_outline, 'Saat kamu mengisi sendiri', [
      _p(
        'Waktu mendaftar, kami meminta username, email, dan kata sandi. '
        'Kalau kamu masuk lewat Google, kami hanya menerima email dan token '
        'identitas dari akun itu, bukan kata sandi Google-mu.',
      ),
      _p('Selain itu, kami menyimpan data yang kamu isi di fitur-fitur aplikasi:'),
      _bullet(
        'Pesanan Batik Custom',
        'nama penerima, nomor telepon, alamat pengiriman, serta desain, '
            'model produk, dan jumlah yang dipesan.',
      ),
      _bullet(
        'Desain yang kamu simpan',
        'pilihan gender, gaya, palet warna, dan motif.',
      ),
      _bullet(
        'Donasi kain atau pakaian',
        'jenis, kategori, kondisi barang, cara donasi (diantar atau '
            'dijemput), tanggal penjemputan, deskripsi, dan foto barang '
            'berukuran maksimal 5 MB.',
      ),
      _bullet(
        'Upcycling, poin, dan voucher',
        'pengajuan upcycling, riwayat poin, dan voucher yang sudah kamu '
            'klaim.',
      ),
    ]),
    _group(Icons.smartphone_outlined, 'Yang tersimpan di perangkatmu', [
      _p(
        'Aplikasi menyimpan username, token sesi, dan token CSRF supaya '
        'kamu tidak perlu login ulang setiap kali membuka aplikasi. Ada '
        'juga beberapa preferensi kecil, seperti hasil kuis gaya, penanda '
        'bahwa kamu sudah pernah melihat halaman login, dan voucher suara '
        'yang sedang aktif.',
        bottom: 0,
      ),
    ]),
    _group(Icons.dns_outlined, 'Yang dicatat server', [
      _p(
        'Server mencatat alamat IP, waktu akses, dan pesan kesalahan. '
        'Catatan ini dipakai untuk menjaga keamanan dan memperbaiki masalah.',
        bottom: 0,
      ),
    ]),
  ]),
  _Section(Icons.mic_none_rounded, 'Izin yang Diminta Aplikasi', [
    _group(Icons.mic_none_rounded, 'Mikrofon', [
      _p(
        'Hanya dipakai saat kamu menekan tombol voucher suara, supaya '
        'ucapanmu bisa dicocokkan dengan kalimat voucher. Audio tidak kami '
        'rekam dan tidak dikirim ke server ReBatik. Pengenalan suaranya '
        'dijalankan oleh layanan bawaan perangkat atau penyedia sistem '
        'operasimu, yang punya kebijakan privasi sendiri.',
        bottom: 0,
      ),
    ]),
    _group(Icons.photo_library_outlined, 'Galeri', [
      _p(
        'Dipakai saat kamu memilih foto donasi atau menyimpan kartu desain '
        'ke album "ReBatik". Kami hanya membaca foto yang kamu pilih.',
        bottom: 0,
      ),
    ]),
    _group(Icons.wifi_rounded, 'Internet', [
      _p('Untuk terhubung ke server ReBatik.', bottom: 0),
    ]),
    _notice(
      Icons.location_off_outlined,
      'Aplikasi tidak mengakses lokasi GPS-mu. Halaman Drop-Off Point hanya '
      'menampilkan daftar alamat titik pengumpulan.',
    ),
  ]),
  _Section(Icons.track_changes_rounded, 'Untuk Apa Data Dipakai', [
    _p(
      'Data dipakai untuk menjalankan aplikasi: membuat akun, memproses '
      'pesanan, donasi, dan pengajuan upcycling, serta menghitung poin dan '
      'voucher. Email dipakai untuk mengirim kode reset kata sandi dan '
      'pemberitahuan status pesanan atau donasi. Catatan server membantu '
      'kami mencegah penyalahgunaan akun dan menemukan bug.',
    ),
    _notice(
      Icons.block_rounded,
      'Data pribadimu tidak kami jual dan tidak dipakai untuk iklan.',
    ),
  ]),
  _Section(Icons.groups_outlined, 'Dengan Siapa Data Dibagikan', [
    _p('Datamu tidak diberikan ke pihak luar, kecuali dalam tiga hal ini:'),
    _bullet(
      '',
      'Kamu sendiri yang membagikannya, misalnya lewat tombol Bagikan pada '
          'kartu desain atau cerita batik. Aplikasi tujuan dan penerimanya '
          'kamu yang pilih.',
    ),
    _bullet(
      '',
      'Layanan pendukung yang memang dibutuhkan, yaitu Google Sign-In untuk '
          'proses login dan server PWS Fasilkom UI untuk menyimpan data.',
    ),
    _bullet(
      '',
      'Tim pengembang serta dosen dan asisten mata kuliah untuk keperluan '
          'penilaian proyek, atau pihak berwenang bila hukum '
          'mewajibkannya.',
    ),
    const SizedBox(height: 4),
    _p(
      'Nama, nomor telepon, dan alamat pada pesananmu hanya dipakai untuk '
      'memproses dan mengirim pesanan itu.',
      bottom: 0,
    ),
  ]),
  _Section(Icons.shield_outlined, 'Keamanan', [
    _p(
      'Data dikirim ke server lewat koneksi HTTPS. Kata sandi disimpan '
      'dalam bentuk hash, bukan teks asli, dan akses ke data dibatasi untuk '
      'anggota tim yang memang memerlukannya.',
      bottom: 0,
    ),
  ]),
  _Section(Icons.settings_outlined, 'Mengelola Datamu', [
    _p(
      'Riwayat pesanan, donasi, dan desain bisa kamu lihat langsung di '
      'aplikasi. Email dan kata sandi bisa diganti di Pengaturan, bagian '
      'Atur Akun, sedangkan notifikasi diatur di Pengaturan Notifikasi. '
      'Izin mikrofon dan galeri bisa dicabut kapan saja lewat pengaturan '
      'perangkat. Fitur yang butuh izin itu tidak akan berfungsi sampai '
      'izinnya diberikan lagi.',
    ),
    _p(
      'Kalau ingin berhenti memakai ReBatik, pilih Hapus Akun di Atur Akun. '
      'Akun beserta riwayat pesanan, donasi, dan preferensimu akan dihapus '
      'dari server. Data yang tersimpan di perangkat hilang saat kamu '
      'logout atau menghapus aplikasi.',
      bottom: 0,
    ),
  ]),
  _Section(Icons.schedule_rounded, 'Berapa Lama Data Disimpan', [
    _p(
      'Data disimpan selama akunmu aktif. Setelah akun dihapus, datanya '
      'dihapus dari sistem utama. Salinan cadangan mungkin butuh waktu '
      'lebih lama sebelum ikut terhapus.',
      bottom: 0,
    ),
  ]),
  _Section(Icons.groups_2_outlined, 'Anak-anak', [
    _p(
      'ReBatik tidak dibuat untuk anak di bawah 13 tahun, dan kami tidak '
      'sengaja mengumpulkan data mereka. Kalau kamu tahu ada anak di bawah '
      'usia itu yang sudah mendaftar, hubungi kami dan datanya akan kami '
      'hapus.',
      bottom: 0,
    ),
  ]),
  _Section(Icons.autorenew_rounded, 'Perubahan Kebijakan', [
    _p(
      'Kebijakan ini bisa kami perbarui sewaktu-waktu. Tanggal berlaku di '
      'bagian atas selalu menunjukkan versi terbaru, dan perubahan yang '
      'penting akan diumumkan lewat aplikasi.',
      bottom: 0,
    ),
  ]),
  _Section(Icons.mail_outline_rounded, 'Kontak', [
    _p('Pertanyaan atau permintaan terkait datamu bisa dikirim ke:'),
    _group(Icons.mail_outline_rounded, 'Email', [
      for (final email in _contactEmails) _EmailLink(email),
    ]),
    const _SiteLink(),
  ]),
];