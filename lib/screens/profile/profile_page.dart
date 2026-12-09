import 'package:flutter/material.dart';
import 'package:rebatik_mobile/widgets/rebatik_bottom_nav.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/rebatik_app_bar.dart';
import '../../core/widgets/rebatik_page_background.dart';
import '../auth/login_page.dart';
import '../auth/services/auth_service.dart';
import 'profile_form_page.dart';
import 'profile_overview.dart';
import 'services/profile_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _service = const ProfileService();
  Future<ProfileOverview>? _overview;

  @override
  void initState() {
    super.initState();
    if (AuthSession.isLoggedIn) _loadOverview();
  }

  void _loadOverview() {
    final request = _service.fetchOverview();
    request.ignore();
    _overview = request;
  }

  Future<void> _refresh() async {
    if (!AuthSession.isLoggedIn) return;

    final request = _service.fetchOverview();
    setState(() => _overview = request);

    try {
      await request;
    } on ProfileException {
      // Error ditampilkan melalui FutureBuilder.
    }
  }

  void _signIn() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
    );
  }

  Future<void> _editProfile(ProfileData? profile) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => ProfileFormPage(profile: profile)),
    );

    if (!mounted || saved != true) return;

    setState(_loadOverview);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil berhasil diperbarui.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: rebatikAppBar('Profil'),
      bottomNavigationBar: const ReBatikBottomNav(
        selected: ReBatikTab.profile,
        isTabRoot: true,
      ),
      body: ReBatikPageBackground(
        child: RefreshIndicator(
          color: AppColors.storyMahogany,
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(18),
            children: [
              if (!AuthSession.isLoggedIn)
                _guestView()
              else if (_overview == null)
                const Center(child: CircularProgressIndicator())
              else
                FutureBuilder<ProfileOverview>(
                  future: _overview,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    if (snapshot.hasError) {
                      final error = snapshot.error;
                      final requiresLogin =
                          error is ProfileException && error.requiresLogin;

                      return _errorView(
                        error is ProfileException
                            ? error.message
                            : 'Profil tidak dapat dimuat.',
                        requiresLogin,
                      );
                    }

                    if (!snapshot.hasData) {
                      return _errorView('Data profil tidak tersedia.', false);
                    }

                    return _profileView(snapshot.requireData);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _guestView() => _card(
    child: Column(
      children: [
        const Icon(
          Icons.person_outline,
          size: 48,
          color: AppColors.storyMahogany,
        ),
        const SizedBox(height: 12),
        const Text(
          'Masuk untuk melihat profil',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        FilledButton(onPressed: _signIn, child: const Text('Sign In')),
      ],
    ),
  );

  Widget _errorView(String message, bool requiresLogin) => _card(
    child: Column(
      children: [
        Text(message, textAlign: TextAlign.center),
        TextButton(
          onPressed: requiresLogin ? _signIn : () => setState(_loadOverview),
          child: Text(requiresLogin ? 'Masuk kembali' : 'Coba lagi'),
        ),
      ],
    ),
  );

  Widget _profileView(ProfileOverview overview) {
    final profile = overview.profile;
    final summary = overview.summary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _card(
          child: Column(
            children: [
              _avatar(overview.displayName, profile?.avatarUrl),
              const SizedBox(height: 12),
              Text(
                overview.displayName,
                style: const TextStyle(
                  color: AppColors.storyInk,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text('@${overview.user.username}'),
              Text(overview.user.email),
              Text(
                overview.user.role.replaceAll('_', ' '),
                style: const TextStyle(color: AppColors.brownMuted),
              ),
              if (profile != null) ...[
                if (profile.phoneNumber.isNotEmpty)
                  _profileInfo(Icons.phone_outlined, profile.phoneNumber),
                if (profile.address.isNotEmpty)
                  _profileInfo(Icons.location_on_outlined, profile.address),
                if (profile.bio.isNotEmpty)
                  _profileInfo(Icons.info_outline, profile.bio),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _editProfile(profile),
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(
                    profile == null ? 'Lengkapi Profil' : 'Edit Profil',
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const _SectionTitle('Ringkasan Aktivitas'),
        const SizedBox(height: 10),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.55,
          children: [
            _summaryCard(
              'Donasi',
              '${summary.donationCount}',
              Icons.volunteer_activism_outlined,
            ),
            _summaryCard(
              'Upcycling',
              '${summary.upcyclingCount}',
              Icons.recycling_outlined,
            ),
            _summaryCard(
              'Upcycling Selesai',
              '${summary.completedUpcyclingCount}',
              Icons.check_circle_outline,
            ),
            _summaryCard(
              'Berat Kain',
              '${summary.savedWeightKg.toStringAsFixed(2)} kg',
              Icons.scale_outlined,
            ),
            _summaryCard(
              'Poin Tersedia',
              '${summary.availablePoints}',
              Icons.stars_outlined,
            ),
            _summaryCard(
              'Pesanan Custom',
              '${summary.orderCount}',
              Icons.shopping_bag_outlined,
            ),
          ],
        ),
        const SizedBox(height: 20),
        _activitySection(
          'Donasi Terbaru',
          overview.recentDonations
              .map(
                (item) => _activityTile(
                  item.itemName,
                  '${item.donationTypeDisplay} • ${item.quantity} item • ${item.statusDisplay}',
                  item.createdAt,
                ),
              )
              .toList(),
        ),
        _activitySection(
          'Upcycling Terbaru',
          overview.recentUpcycling
              .map(
                (item) => _activityTile(
                  item.productName,
                  '${item.category} • ${item.quantity} item • ${item.statusDisplay}',
                  item.createdAt,
                ),
              )
              .toList(),
        ),
        _activitySection(
          'Transaksi Poin Terbaru',
          overview.recentTransactions
              .map(
                (item) => _activityTile(
                  item.description,
                  '${item.points} poin',
                  item.createdAt,
                ),
              )
              .toList(),
        ),
        _activitySection(
          'Pesanan Batik Custom',
          overview.recentCustomOrders
              .map(
                (item) => _activityTile(
                  item.motifName,
                  '${item.quantity} item • ${item.productTypeDisplay} • ${item.statusDisplay}',
                  item.createdAt,
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _card({required Widget child}) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppColors.storyCard,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.storyCardBorder),
    ),
    child: child,
  );

  Widget _avatar(String name, String? url) {
    if (url != null && url.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          url,
          width: 96,
          height: 96,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _avatarFallback(name),
        ),
      );
    }
    return _avatarFallback(name);
  }

  Widget _avatarFallback(String name) => CircleAvatar(
    radius: 48,
    backgroundColor: AppColors.drawerAvatar,
    child: Text(
      name.isEmpty ? 'R' : name.substring(0, 1).toUpperCase(),
      style: const TextStyle(
        color: AppColors.storyMahogany,
        fontSize: 30,
        fontWeight: FontWeight.bold,
      ),
    ),
  );

  Widget _profileInfo(IconData icon, String value) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      children: [
        Icon(icon, size: 18, color: AppColors.storyMahogany),
        const SizedBox(width: 8),
        Expanded(child: Text(value)),
      ],
    ),
  );

  Widget _summaryCard(String title, String value, IconData icon) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.storyCard,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.storyCardBorder),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: AppColors.storyMahogany, size: 25),
        const SizedBox(height: 7),
        Text(
          value,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
        Text(title, textAlign: TextAlign.center),
      ],
    ),
  );

  Widget _activitySection(String title, List<Widget> items) => Container(
    margin: const EdgeInsets.only(top: 14),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.storyCard,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.storyCardBorder),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (items.isEmpty) const Text('Belum ada aktivitas.') else ...items,
      ],
    ),
  );

  Widget _activityTile(String title, String detail, DateTime? date) {
    final dateText = date == null
        ? ''
        : '${date.toLocal().day.toString().padLeft(2, '0')}/'
              '${date.toLocal().month.toString().padLeft(2, '0')}/'
              '${date.toLocal().year}';

    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: Text(detail),
      trailing: dateText.isEmpty
          ? null
          : Text(dateText, style: const TextStyle(fontSize: 11)),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: const TextStyle(
      color: AppColors.storyMahogany,
      fontSize: 22,
      fontWeight: FontWeight.bold,
    ),
  );
}
