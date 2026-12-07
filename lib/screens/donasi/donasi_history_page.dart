import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/rebatik_scaffold.dart';

import 'donasi_form_page.dart';
import 'models/donasi.dart';
import 'services/donasi_service.dart';
import 'widgets/donasi_card.dart';

class DonasiHistoryPage extends StatefulWidget {
  const DonasiHistoryPage({super.key});

  @override
  State<DonasiHistoryPage> createState() => _DonasiHistoryPageState();
}

class _DonasiHistoryPageState extends State<DonasiHistoryPage> {
  final _service = DonasiService();
  final _searchController = TextEditingController();

  late Future<List<Donasi>> _futureDonasi;

  @override
  void initState() {
    super.initState();
    _futureDonasi = _service.fetchDonasi();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Mengambil ulang data donasi dari API.
  Future<void> _reload() async {
    final future = _service.fetchDonasi(query: _searchController.text.trim());

    setState(() {
      _futureDonasi = future;
    });

    try {
      await future;
    } catch (_) {
      // Error ditampilkan melalui FutureBuilder.
    }
  }

  // Membuka halaman form donasi.
  Future<void> _openForm() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DonasiFormPage()),
    );

    if (mounted) {
      await _reload();
    }
  }

  // Tampilan ketika data gagal dimuat.
  Widget _buildError(Object? error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 64,
              color: AppColors.brownMuted,
            ),
            const SizedBox(height: 16),
            const Text(
              'Gagal Memuat Donasi',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.brown,
              ),
            ),
            const SizedBox(height: 10),
            Text(error.toString(), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _reload,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  // Tampilan ketika belum ada donasi.
  Widget _buildEmpty() {
    final isSearching = _searchController.text.trim().isNotEmpty;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: AppColors.cream,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.volunteer_activism_outlined,
                size: 64,
                color: AppColors.button,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              isSearching ? 'Donasi Tidak Ditemukan' : 'Belum Ada Donasi',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.brown,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              isSearching
                  ? 'Coba gunakan kata kunci lain.'
                  : 'Mulai langkah kecil untuk lingkungan '
                        'dengan donasi pakaian dan kain pertamamu.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.brownMuted, height: 1.6),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: isSearching
                  ? () {
                      _searchController.clear();
                      _reload();
                    }
                  : _openForm,
              icon: Icon(isSearching ? Icons.clear : Icons.favorite_border),
              label: Text(isSearching ? 'Hapus Pencarian' : 'Mulai Berdonasi'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.brown,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Banner bagian atas halaman.
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [AppColors.homeBrownLight, AppColors.homeBrownDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.history_rounded, color: AppColors.homeGoldLight, size: 36),
          SizedBox(height: 14),
          Text(
            'Jejak Kebaikanmu',
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
              color: AppColors.creamLight,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Pantau perjalanan donasimu dan '
            'kontribusimu terhadap lingkungan '
            'bersama ReBatik.',
            style: TextStyle(
              color: AppColors.navbarText,
              height: 1.6,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // Kolom pencarian.
  Widget _buildSearch() {
    return TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => _reload(),
      decoration: InputDecoration(
        hintText: 'Cari barang atau kota...',
        prefixIcon: const Icon(Icons.search, color: AppColors.brownMuted),
        suffixIcon: IconButton(
          tooltip: 'Cari donasi',
          onPressed: _reload,
          icon: const Icon(Icons.arrow_forward_rounded),
        ),
        filled: true,
        fillColor: AppColors.creamLight,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ReBatikScaffold(
      title: 'Riwayat Donasi',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        backgroundColor: AppColors.brown,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Donasi Baru'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              children: [
                _buildHeader(),
                const SizedBox(height: 18),
                _buildSearch(),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Donasi>>(
              future: _futureDonasi,
              builder: (context, snapshot) {
                // Loading state.
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.brown),
                  );
                }

                // Error state.
                if (snapshot.hasError) {
                  return _buildError(snapshot.error);
                }

                final donations = snapshot.data ?? [];

                // Empty state.
                if (donations.isEmpty) {
                  return _buildEmpty();
                }

                // Menampilkan daftar donasi.
                return RefreshIndicator(
                  onRefresh: _reload,
                  color: AppColors.brown,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                    itemCount: donations.length,
                    itemBuilder: (context, index) {
                      return DonasiCard(donation: donations[index]);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
