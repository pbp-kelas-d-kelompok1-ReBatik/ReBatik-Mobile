part of '../menu.dart';

class _MemberHome extends StatefulWidget {
  const _MemberHome({required this.username, required this.points, super.key});

  final String username;
  final int? points;

  @override
  State<_MemberHome> createState() => _MemberHomeState();
}

class _MemberHomeState extends State<_MemberHome> {
  final _marketplace = MarketplaceService();
  late Future<List<Product>> _products = _marketplace.fetchProducts();
  Future<int>? _availablePoints;
  bool _isCurrent = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isCurrent = ModalRoute.isCurrentOf(context) ?? true;
    if (isCurrent && !_isCurrent) _loadPoints();
    _isCurrent = isCurrent;
  }

  @override
  void didUpdateWidget(covariant _MemberHome oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_isCurrent && oldWidget.points != widget.points) _loadPoints();
  }

  void _loadPoints() {
    _availablePoints = widget.points == null && AuthSession.isLoggedIn
        ? const RewardsService().fetchOverview().then(
            (overview) => overview.availablePoints,
          )
        : null;
  }

  Future<void> refresh() async {
    final products = _marketplace.fetchProducts();
    setState(() {
      _products = products;
      _loadPoints();
    });
    try {
      await Future.wait<void>([products, ?_availablePoints]);
    } on Exception {
      // Masing-masing FutureBuilder menampilkan pesan jika data gagal dimuat.
    }
  }

  @override
  void dispose() {
    _marketplace.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo, ${widget.username}!',
                    style: const TextStyle(
                      color: AppColors.navbarInk,
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Mulai perjalananmu bersama ReBatik.',
                    style: TextStyle(
                      color: AppColors.homeText,
                      fontSize: 17,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 126),
              child: _HomeTile(
                color: AppColors.navbarCream,
                borderColor: AppColors.actionAccent,
                onTap: () => _openPage(context, const RewardsPage()),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _art('coin', width: 16, height: 16),
                          const SizedBox(width: 5),
                          Flexible(
                            child: FutureBuilder<int>(
                              future: _availablePoints,
                              builder: (context, snapshot) {
                                final points = widget.points ?? snapshot.data;
                                final label = switch (snapshot.connectionState) {
                                  _ when points != null =>
                                    '${formatRewardPoints(points)} poin',
                                  ConnectionState.waiting => 'Memuat poin…',
                                  _ when snapshot.hasError => 'Poin gagal dimuat',
                                  _ => '— poin',
                                };
                                return Text(
                                  label,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const Text(
                        'Lihat reward →',
                        style: TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const _HomeCarousel(),
        const SizedBox(height: 16),
        const _HomeHeading('Jelajahi ReBatik'),
        const SizedBox(height: 6),
        const _Shortcuts(),
        const SizedBox(height: 16),
        const _ImpactCard(),
        const SizedBox(height: 16),
        Row(
          children: [
            const Expanded(child: _HomeHeading('Produk Upcycling')),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 124),
              child: _HomeTile(
                color: AppColors.navbarCream,
                borderColor: AppColors.actionAccent,
                onTap: () => _openPage(context, const ProductListPage()),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                  child: Text(
                    'Lihat semua →',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        FutureBuilder<List<Product>>(
          future: _products,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done &&
                !snapshot.hasData) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: LinearProgressIndicator(semanticsLabel: 'Memuat produk'),
              );
            }
            if (snapshot.hasError) {
              return ErrorRetry(
                message: 'Produk Marketplace sedang tidak bisa dimuat.',
                onRetry: () => setState(() {
                  _products = _marketplace.fetchProducts();
                }),
              );
            }
            final products = snapshot.data!.take(10).toList();
            if (products.isEmpty) {
              return const EmptyState(
                icon: Icons.shopping_bag_outlined,
                message: 'Belum ada produk upcycling.',
              );
            }
            return LayoutBuilder(
              builder: (context, constraints) {
                const gap = 10.0;
                // Leave the end of the second card offscreen as a scroll hint.
                final overflow = products.length > 1 ? 24.0 : 0.0;
                final cardWidth = (constraints.maxWidth - gap + overflow) / 2;
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    spacing: gap,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final product in products)
                        SizedBox(
                          width: cardWidth,
                          child: _HomeProduct(product: product),
                        ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    ),
  );
}

class _HomeHeading extends StatelessWidget {
  const _HomeHeading(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      label,
      style: const TextStyle(
        color: AppColors.navbarInk,
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}

class _HomeTile extends StatelessWidget {
  const _HomeTile({
    required this.onTap,
    required this.child,
    required this.color,
    required this.borderColor,
  }) : shadows = null;

  const _HomeTile.card({required this.onTap, required this.child})
    : color = AppColors.storyCard,
      borderColor = AppColors.navbarCopper,
      shadows = const [
        BoxShadow(
          color: AppColors.storyCardShadow,
          blurRadius: 14,
          offset: Offset(0, 6),
        ),
      ];

  final VoidCallback onTap;
  final Widget child;
  final Color color;
  final Color borderColor;
  final List<BoxShadow>? shadows;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(13);
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: radius, boxShadow: shadows),
      child: Material(
        color: color,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: child),
      ),
    );
  }
}

class _HomeCarousel extends StatefulWidget {
  const _HomeCarousel();

  @override
  State<_HomeCarousel> createState() => _HomeCarouselState();
}

class _HomeCarouselState extends State<_HomeCarousel> {
  static const _slideInterval = Duration(seconds: 5);

  final _controller = PageController();
  Timer? _advanceTimer;
  bool _canAutoPlay = false;
  int _current = 0;

  static const _titleStyle = TextStyle(
    color: AppColors.navbarCream,
    fontFamily: AppFonts.garamond,
    fontSize: 30,
    height: 1.12,
    fontWeight: FontWeight.bold,
  );
  static const _descriptionStyle = TextStyle(
    color: AppColors.navbarCream,
    fontFamily: AppFonts.garamond,
    fontSize: 16,
    height: 1.22,
  );
  static const _actionStyle = TextStyle(
    fontFamily: AppFonts.plusJakartaSans,
    fontSize: 12,
    fontWeight: FontWeight.bold,
  );

  static const _slides = [
    (
      'Donasi',
      'donasi.png',
      'Kain tak terpakai bisa lebih berarti',
      'Salurkan pakaian dan kain yang masih layak.',
      'Donasikan Kain',
      DonasiPage(),
    ),
    (
      'Batik Story',
      'batik-story.png',
      'Jelajahi cerita batik Nusantara',
      'Kenali motif dan makna di baliknya.',
      'Jelajahi Batik Story',
      BatikStoryPage(),
    ),
    (
      'Upcycling',
      'upcycling.png',
      'Beri hidup baru pada kain lama',
      'Olah kain favoritmu jadi barang baru.',
      'Ajukan Upcycling',
      UpcyclingPage(),
    ),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _canAutoPlay =
        !MediaQuery.disableAnimationsOf(context) &&
        (ModalRoute.isCurrentOf(context) ?? true);
    _scheduleAdvance();
  }

  void _scheduleAdvance() {
    _advanceTimer?.cancel();
    if (!_canAutoPlay) return;

    _advanceTimer = Timer(_slideInterval, () {
      final lifecycle = WidgetsBinding.instance.lifecycleState;
      if (!_controller.hasClients ||
          _controller.position.isScrollingNotifier.value ||
          (lifecycle != null && lifecycle != AppLifecycleState.resumed)) {
        _scheduleAdvance();
        return;
      }
      _showSlide((_current + 1) % _slides.length);
    });
  }

  void _showSlide(int index) {
    _scheduleAdvance();
    unawaited(
      _controller.animateToPage(
        index,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      ),
    );
  }

  bool _handleScroll(ScrollNotification notification) {
    if (notification.depth == 0 &&
        notification.metrics.axis == Axis.horizontal) {
      if (notification is ScrollStartNotification) {
        _advanceTimer?.cancel();
      } else if (notification is ScrollEndNotification) {
        _scheduleAdvance();
      }
    }
    return false;
  }

  @override
  void dispose() {
    _advanceTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scaler = MediaQuery.textScalerOf(context);
      final textWidth = (238 * scaler.scale(30) / 30).clamp(
        0.0,
        constraints.maxWidth - 36,
      );
      final direction = Directionality.of(context);

      double measure(String text, TextStyle style, double width) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: direction,
          textScaler: scaler,
        )..layout(maxWidth: width);
        final height = painter.height;
        painter.dispose();
        return height;
      }

      var height = 244.0;
      for (final (_, _, title, description, action, _) in _slides) {
        final buttonHeight =
            measure('$action →', _actionStyle, textWidth - 24) + 16;
        final slideHeight =
            76 +
            measure(title, _titleStyle, textWidth) +
            measure(description, _descriptionStyle, textWidth) +
            buttonHeight.clamp(48.0, double.infinity);
        if (slideHeight > height) height = slideHeight.ceilToDouble();
      }

      return _buildSlides(height, textWidth);
    },
  );

  Widget _buildSlides(double height, double textWidth) => SizedBox(
    height: height,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        fit: StackFit.expand,
        children: [
          NotificationListener<ScrollNotification>(
            onNotification: _handleScroll,
            child: PageView.builder(
              controller: _controller,
              itemCount: _slides.length,
              onPageChanged: (index) => setState(() => _current = index),
              itemBuilder: (context, index) {
                final (_, photo, title, description, action, page) =
                    _slides[index];
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset('$_asset/$photo', fit: BoxFit.cover),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.homeBannerShade,
                            AppColors.homeBannerShadeMiddle,
                            AppColors.homeBannerShadeSoft,
                          ],
                          stops: [0, 0.58, 1],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 20, 18, 40),
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: textWidth),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(title, style: _titleStyle),
                              const SizedBox(height: 8),
                              Text(description, style: _descriptionStyle),
                              const SizedBox(height: 8),
                              FilledButton(
                                onPressed: () => _openPage(context, page),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.cream,
                                  foregroundColor: AppColors.navbarInk,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  minimumSize: const Size(0, 42),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: Text('$action →', style: _actionStyle),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < _slides.length; i++)
                  Semantics(
                    selected: _current == i,
                    child: SizedBox(
                      width: 26,
                      child: IconButton(
                        tooltip: 'Slide ${_slides[i].$1}',
                        onPressed: () => _showSlide(i),
                        constraints: const BoxConstraints(
                          minWidth: 26,
                          minHeight: 38,
                        ),
                        padding: EdgeInsets.zero,
                        icon: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          width: _current == i ? 20 : 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: AppColors.navbarCream.withValues(
                              alpha: _current == i ? 1 : 0.5,
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _Shortcuts extends StatelessWidget {
  const _Shortcuts();

  static const _items = [
    ('Donasi Kain', 'donasi-icon', DonasiPage()),
    ('Upcycling', 'upcycling-icon', UpcyclingPage()),
    ('Drop-Off Point', 'dropoff-icon', DropOffListPage()),
    ('Batik Custom', 'custom-icon', BatikCustomPage()),
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
      final columns = textScale > 1.3 ? 2 : 4;
      final width = (constraints.maxWidth - (columns - 1) * 8) / columns;
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (label, icon, page) in _items)
            SizedBox(
              width: width,
              child: _HomeTile.card(
                onTap: () => _openPage(context, page),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 76),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 5,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _art(icon, width: 24, height: 24),
                        const SizedBox(height: 6),
                        Text(
                          label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.navbarInk,
                            fontSize: width < 70 ? 13 : 14,
                            height: 1.12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

class _ImpactCard extends StatelessWidget {
  const _ImpactCard();

  @override
  Widget build(BuildContext context) => _HomeTile.card(
    onTap: () => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ImpactTrackerPage()),
    ),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Transform.scale(
              // The mascot asset has transparent space around the pose.
              scale: 1.35,
              alignment: const Alignment(0, 0.25),
              child: Image.asset(
                AppAssets.happyMascot,
                width: 38,
                height: 38,
                excludeFromSemantics: true,
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Impact Tracker',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Lihat jejak kebaikan komunitas',
                  style: TextStyle(fontSize: 15, color: AppColors.homeText),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Flexible(
            flex: 2,
            child: Text(
              'Lihat dampak →',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    ),
  );
}

class _HomeProduct extends StatelessWidget {
  const _HomeProduct({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final imageUrl = product.imageUrl;
    return _HomeTile.card(
      onTap: () => _openPage(context, ProductDetailPage(productId: product.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 124,
            child: ProductImage(
              url: imageUrl == null
                  ? null
                  : ApiConfig.uri('/').resolve(imageUrl).toString(),
              fit: BoxFit.contain,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 7, 10, 9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  formatRupiah(product.price),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.homeBrownLight,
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
