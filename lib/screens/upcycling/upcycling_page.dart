import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/widgets/primary_action_button.dart';
import '../../core/widgets/rebatik_app_bar.dart';
import '../../core/widgets/rebatik_backdrop.dart';
import '../../widgets/left_drawer.dart';
import '../../widgets/rebatik_bottom_nav.dart';
import '../auth/services/auth_service.dart';
import '../marketplace/widgets/async_states.dart';
import 'upcycling_request.dart';
import 'upcycling_request_card.dart';
import 'upcycling_request_filters.dart';
import 'upcycling_request_page.dart';
import 'upcycling_service.dart';

enum _RequestTab {
  all('Semua'),
  ongoing('Berjalan'),
  completed('Selesai');

  const _RequestTab(this.label);

  final String label;

  bool matches(UpcyclingRequest request) => switch (this) {
    all => true,
    ongoing => !request.isClosed,
    completed => request.isCompleted,
  };
}

class UpcyclingPage extends StatefulWidget {
  const UpcyclingPage({super.key});

  @override
  State<UpcyclingPage> createState() => _UpcyclingPageState();
}

class _UpcyclingPageState extends State<UpcyclingPage> {
  final _service = const UpcyclingService();
  Future<List<UpcyclingRequest>>? _requests;
  _RequestTab _tab = _RequestTab.all;
  RequestFilters _filters = defaultRequestFilters;

  @override
  void initState() {
    super.initState();
    if (AuthSession.isLoggedIn) _requests = _service.fetchRequests();
  }

  Future<void> _refresh() async {
    final requests = _service.fetchRequests();
    setState(() {
      _requests = requests;
    });
    try {
      await requests;
    } catch (_) {
      // FutureBuilder menampilkan pesan dan tombol coba lagi.
    }
  }

  void _showComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Form permintaan Upcycling sedang dikembangkan.'),
      ),
    );
  }

  Future<void> _openFilters(List<UpcyclingRequest> requests) async {
    final categories =
        requests
            .map((request) => request.category)
            .nonNulls
            .where((category) => category.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    final filters = await showModalBottomSheet<RequestFilters>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => UpcyclingRequestFiltersSheet(
        categories: categories,
        filters: _filters,
      ),
    );
    if (!mounted || filters == null) return;
    setState(() => _filters = filters);
  }

  List<UpcyclingRequest> _visibleRequests(List<UpcyclingRequest> requests) {
    final query = _filters.query.toLowerCase();
    return requests.where((request) {
      return _tab.matches(request) &&
          (_filters.category.isEmpty ||
              request.category == _filters.category) &&
          (query.isEmpty ||
              [
                request.code,
                request.product,
                request.fabric,
              ].any((field) => field.toLowerCase().contains(query)));
    }).toList()..sort(_filters.sort.compare);
  }

  Widget _buildRequestList(
    BuildContext context,
    AsyncSnapshot<List<UpcyclingRequest>> snapshot,
  ) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const Center(child: CircularProgressIndicator());
    }
    if (snapshot.hasError) {
      return ErrorRetry(message: snapshot.error.toString(), onRetry: _refresh);
    }
    final requests = snapshot.requireData;
    final items = _visibleRequests(requests);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RequestFilterBar(
          selected: _tab,
          hasFilters: _filters != defaultRequestFilters,
          onSelected: (tab) => setState(() => _tab = tab),
          onOpenFilters: () => _openFilters(requests),
        ),
        const SizedBox(height: 12),
        if (requests.isEmpty)
          const _EmptyRequests(signedIn: true)
        else if (items.isEmpty)
          const EmptyState(
            icon: Icons.search_off,
            message: 'Tidak ada permintaan yang sesuai dengan filter.',
          ),
        for (final request in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: UpcyclingRequestCard(
              request: request,
              onOpen: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => UpcyclingRequestPage(requestId: request.id),
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final requests = _requests;
    return Scaffold(
      bottomNavigationBar: const ReBatikBottomNav(),
      backgroundColor: Colors.transparent,
      appBar: rebatikAppBar('Upcycling', showMenu: true),
      drawer: const LeftDrawer(active: DrawerDestination.upcycling),
      body: ReBatikBackdrop(
        child: RefreshIndicator(
          notificationPredicate: (notification) =>
              requests != null &&
              defaultScrollNotificationPredicate(notification),
          onRefresh: _refresh,
          child: ListView(
            physics: requests == null
                ? null
                : const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _UpcyclingHero(),
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: AppColors.upcyclingPanel,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: AppColors.upcyclingCardBorder,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _ListHeading(
                                onCreate: requests == null
                                    ? null
                                    : _showComingSoon,
                              ),
                              const SizedBox(height: 16),
                              if (requests == null)
                                _EmptyRequests(
                                  signedIn: false,
                                  onAction: () =>
                                      Navigator.of(context).pushNamed('/login'),
                                )
                              else
                                FutureBuilder<List<UpcyclingRequest>>(
                                  future: requests,
                                  builder: _buildRequestList,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpcyclingHero extends StatelessWidget {
  const _UpcyclingHero();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          const Text(
            'UPCYCLE · CULTURE · VALUE',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.brownDark,
              fontFamily: AppFonts.garamond,
              fontSize: 12,
              letterSpacing: 2,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          LayoutBuilder(
            builder: (context, constraints) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Permintaan Saya',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.brownDark,
                  fontFamily: AppFonts.garamond,
                  fontSize: (constraints.maxWidth * 0.103).clamp(32.0, 54.0),
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.bold,
                  fontVariations: const [FontVariation.weight(700)],
                  height: 1.05,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Pantau semua permintaan upcycling Anda di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.brownDark,
                fontFamily: AppFonts.garamond,
                fontSize: 18,
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ListHeading extends StatelessWidget {
  const _ListHeading({this.onCreate});

  final VoidCallback? onCreate;

  @override
  Widget build(BuildContext context) {
    const heading = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        'Daftar Permintaan',
        maxLines: 1,
        style: TextStyle(
          color: AppColors.brownDark,
          fontFamily: AppFonts.garamond,
          fontSize: 26,
          fontWeight: FontWeight.bold,
          fontVariations: [FontVariation.weight(700)],
          height: 1.1,
        ),
      ),
    );
    if (onCreate == null) return heading;
    return LayoutBuilder(
      builder: (context, constraints) {
        final sideBySide = _fitsSideBySide(context, constraints);
        final action = PrimaryActionButton(
          label: sideBySide && constraints.maxWidth >= 520
              ? '+ Buat Permintaan'
              : '+ Buat',
          fontSize: 14,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          onPressed: onCreate,
        );
        if (sideBySide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(child: heading),
              const SizedBox(width: 14),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: (constraints.maxWidth * 0.47).clamp(0.0, 156.0),
                ),
                child: action,
              ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [heading, const SizedBox(height: 12), action],
        );
      },
    );
  }
}

bool _fitsSideBySide(BuildContext context, BoxConstraints constraints) =>
    constraints.maxWidth >= 248 &&
    MediaQuery.textScalerOf(context).scale(16) <= 19;

class _RequestFilterBar extends StatelessWidget {
  const _RequestFilterBar({
    required this.selected,
    required this.hasFilters,
    required this.onSelected,
    required this.onOpenFilters,
  });

  final _RequestTab selected;
  final bool hasFilters;
  final ValueChanged<_RequestTab> onSelected;
  final VoidCallback onOpenFilters;

  @override
  Widget build(BuildContext context) {
    final tabs = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.upcyclingSurface,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.upcyclingCardBorder),
          boxShadow: const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Row(
            children: [
              for (final tab in _RequestTab.values)
                Expanded(
                  child: _RequestTabButton(
                    tab: tab,
                    selected: tab == selected,
                    onPressed: () => onSelected(tab),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    final filter = TextButton(
      onPressed: onOpenFilters,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 4),
      ),
      child: Badge(
        isLabelVisible: hasFilters,
        backgroundColor: AppColors.actionAccent,
        child: Text(
          'Filter lainnya',
          textAlign: TextAlign.center,
          maxLines: 2,
          style: const TextStyle(
            color: AppColors.brownDark,
            fontFamily: AppFonts.garamond,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (_fitsSideBySide(context, constraints)) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Align(alignment: Alignment.centerLeft, child: tabs),
              ),
              const SizedBox(width: 10),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth * 0.34,
                ),
                child: filter,
              ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [tabs, filter],
        );
      },
    );
  }
}

class _RequestTabButton extends StatelessWidget {
  const _RequestTabButton({
    required this.tab,
    required this.selected,
    required this.onPressed,
  });

  final _RequestTab tab;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final shape = StadiumBorder(
      side: selected
          ? const BorderSide(color: AppColors.actionAccent)
          : BorderSide.none,
    );
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.brownDark : Colors.transparent,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
              child: Center(
                child: Text(
                  tab.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: selected
                        ? AppColors.creamLight
                        : AppColors.brownDark,
                    fontFamily: AppFonts.garamond,
                    fontSize: 15,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyRequests extends StatelessWidget {
  const _EmptyRequests({required this.signedIn, this.onAction});

  final bool signedIn;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.upcyclingPanel,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
          decoration: BoxDecoration(
            color: AppColors.upcyclingSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.upcyclingCardBorder),
          ),
          child: Column(
            children: [
              Image.asset(
                AppAssets.cryingMascot,
                width: 170,
                height: 170,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 20),
              Text(
                signedIn
                    ? 'Belum ada permintaan'
                    : 'Masuk untuk melihat permintaan',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.brownDark,
                  fontFamily: AppFonts.garamond,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Ubah kain tak terpakai menjadi karya baru dalam '
                'tiga langkah sederhana.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.brownMuted,
                  fontFamily: AppFonts.plusJakartaSans,
                  height: 1.5,
                ),
              ),
              if (onAction != null) ...[
                const SizedBox(height: 22),
                PrimaryActionButton(
                  label: 'Sign In',
                  trailingIcon: Icons.arrow_forward,
                  onPressed: onAction,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
