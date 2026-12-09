import 'dart:convert';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rebatik_mobile/main.dart';
import 'package:rebatik_mobile/core/constants/app_assets.dart';
import 'package:rebatik_mobile/core/theme/app_colors.dart';
import 'package:rebatik_mobile/core/theme/app_fonts.dart';
import 'package:rebatik_mobile/core/theme/app_gradients.dart';
import 'package:rebatik_mobile/core/theme/app_theme.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_logo_badge.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_page_background.dart';
import 'package:rebatik_mobile/core/widgets/story_ornament.dart';
import 'package:rebatik_mobile/screens/menu.dart';
import 'package:rebatik_mobile/screens/auth/login_page.dart';
import 'package:rebatik_mobile/screens/auth/register_page.dart';
import 'package:rebatik_mobile/screens/auth/services/auth_service.dart';
import 'package:rebatik_mobile/screens/marketplace/marketplace_style.dart'
    show formatRupiah;
import 'package:rebatik_mobile/screens/marketplace/models/dropoff_point.dart';
import 'package:rebatik_mobile/screens/marketplace/models/product.dart';
import 'package:rebatik_mobile/screens/marketplace/screens/cart_page.dart';
import 'package:rebatik_mobile/screens/notifications/notifications_page.dart';
import 'package:rebatik_mobile/widgets/rebatik_bottom_nav.dart';

Future<void> _pumpPreview(WidgetTester tester) async {
  final memberName = ValueNotifier<String?>(null);
  addTearDown(memberName.dispose);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: ValueListenableBuilder<String?>(
        valueListenable: memberName,
        builder: (context, name, child) => ReBatikPage(
          memberName: name,
          points: name == null ? null : 158,
          onSignIn: () => memberName.value = 'Rani',
          onProfile: () => memberName.value = null,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _showMemberPreview(WidgetTester tester) async {
  await tester.tap(find.text('Sign In'));
  await tester.pumpAndSettle();
}

http.Client _marketplaceClient() => MockClient((request) async {
  Map<String, dynamic> product(int id) => {
    'id': id,
    'name': 'Produk $id',
    'price': 100000 + id,
  };

  switch (request.url.path) {
    case '/api/v1/auth/login/':
      expect(jsonDecode(request.body), {
        'username': 'rani',
        'password': 'contoh123',
      });
      return http.Response(
        '{"user":{"username":"rani","role":"eco_member"}}',
        200,
      );
    case '/api/v1/marketplace/products/':
      expect(request.url.queryParameters['sort'], 'newest');
      return http.Response(
        jsonEncode([for (var i = 1; i <= 11; i++) product(i)]),
        200,
      );
    case '/api/v1/marketplace/products/1/':
      return http.Response(jsonEncode(product(1)), 200);
    case '/api/v1/marketplace/products/10/':
      return http.Response(jsonEncode(product(10)), 200);
    case '/api/v1/rewards/overview/':
      return _rewardsOverviewResponse(158);
    default:
      throw StateError('Unexpected request: ${request.url.path}');
  }
});

http.Response _rewardsOverviewResponse(int points) => http.Response(
  jsonEncode({
    'available_points': points,
    'lifetime_points': 1900,
    'current_level': 'Penenun Pemula',
    'next_level': 'Penenun Mahir',
    'level_progress': 1900,
    'level_target': 2000,
    'level_progress_percent': 95,
  }),
  200,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AuthSession.clear();
  });
  setUpAll(() async {
    await (FontLoader(
      AppFonts.garamond,
    )..addFont(rootBundle.load('assets/fonts/Garamond.ttf'))).load();
    await (FontLoader(AppFonts.plusJakartaSans)..addFont(
          rootBundle.load('assets/fonts/PlusJakartaSans-Variable.ttf'),
        ))
        .load();
  });

  for (final width in [320.0, 390.0, 430.0]) {
    testWidgets(
      'Guest dan Eco-Member dapat digunakan pada lebar $width',
      (tester) => http.runWithClient(() async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 844);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        await _pumpPreview(tester);

        expect(find.text('Selamat Datang di'), findsOneWidget);
        expect(find.text('Sign Up').hitTestable(), findsOneWidget);
        expect(find.bySemanticsLabel('Kapy, maskot ReBatik'), findsOneWidget);
        expect(find.byTooltip('Keranjang').hitTestable(), findsOneWidget);
        expect(find.byTooltip('Notifikasi').hitTestable(), findsOneWidget);
        final navigation = find.text('Marketplace');
        final navigationPosition = tester.getCenter(navigation);
        final sheet = find.byType(ReBatikPageBackground);
        final sheetTop = tester.getTopLeft(sheet).dy;
        expect(sheetTop, tester.getBottomLeft(find.byType(AppBar)).dy);
        final homeScrollView = find.byWidgetPredicate(
          (widget) =>
              widget is SingleChildScrollView &&
              widget.scrollDirection == Axis.vertical,
        );
        final scroll = tester
            .widget<SingleChildScrollView>(homeScrollView)
            .controller!;
        final backdrop = find.descendant(
          of: homeScrollView,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is DecoratedBox &&
                widget.decoration ==
                    const BoxDecoration(gradient: AppGradients.storySheet),
          ),
        );
        final guestBackdropTop = tester.getTopLeft(backdrop).dy;
        expect(guestBackdropTop, sheetTop + 18);
        await tester.drag(
          find.text('Selamat Datang di'),
          const Offset(0, -180),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();
        expect(scroll.offset, greaterThan(0));
        expect(tester.getTopLeft(sheet).dy, sheetTop);
        expect(
          tester.getTopLeft(backdrop).dy,
          closeTo(guestBackdropTop - scroll.offset, 0.01),
        );
        await tester.tap(find.text('Home'));
        await tester.pumpAndSettle();
        expect(scroll.offset, 0);

        await _showMemberPreview(tester);
        expect(find.text('Halo, Rani!'), findsOneWidget);
        expect(find.text('158 poin'), findsOneWidget);
        expect(find.text('Donasikan Kain →').hitTestable(), findsOneWidget);
        final memberBackdropTop = tester.getTopLeft(backdrop).dy;
        expect(tester.takeException(), isNull);
        await tester.drag(
          find.byType(PageView),
          const Offset(-280, 0),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Jelajahi Batik Story →').hitTestable(),
          findsOneWidget,
        );
        await tester.tap(find.byTooltip('Slide Upcycling'));
        await tester.pumpAndSettle();
        expect(find.text('Ajukan Upcycling →').hitTestable(), findsOneWidget);

        await tester.tap(find.text('Ajukan Upcycling →'));
        await tester.pumpAndSettle();
        expect(find.text('Daftar Permintaan'), findsOneWidget);
        tester.state<NavigatorState>(find.byType(Navigator)).pop();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Upcycling').hitTestable());
        await tester.pumpAndSettle();
        expect(find.text('Daftar Permintaan'), findsOneWidget);
        tester.state<NavigatorState>(find.byType(Navigator)).pop();
        await tester.pumpAndSettle();

        await tester.drag(
          find.byType(PageView),
          const Offset(0, -520),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();
        expect(find.text('Impact Tracker'), findsOneWidget);
        expect(find.text('Produk Upcycling'), findsOneWidget);
        expect(find.text('Produk 1').hitTestable(), findsOneWidget);
        expect(find.text('Produk 2').hitTestable(), findsOneWidget);
        final productStrip = find.byWidgetPredicate(
          (widget) =>
              widget is SingleChildScrollView &&
              widget.scrollDirection == Axis.horizontal,
        );
        final secondCard = find.widgetWithText(InkWell, 'Produk 2');
        expect(
          tester.getRect(secondCard).right,
          greaterThan(tester.getRect(productStrip).right),
        );
        expect(find.text('Produk 10'), findsOneWidget);
        expect(find.text('Produk 11'), findsNothing);
        expect(scroll.offset, greaterThan(0));
        expect(
          tester.getTopLeft(backdrop).dy,
          closeTo(memberBackdropTop - scroll.offset, 0.01),
        );
        expect(tester.getCenter(navigation), navigationPosition);
        expect(tester.takeException(), isNull);

        final lastProduct = find.text('Produk 10');
        await tester.drag(
          productStrip,
          const Offset(-180, 0),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();
        expect(find.text('Produk 3').hitTestable(), findsOneWidget);
        await tester.ensureVisible(lastProduct);
        await tester.pumpAndSettle();
        await tester.tap(lastProduct.hitTestable());
        await tester.pumpAndSettle();
        expect(find.widgetWithText(AppBar, 'Detail Produk'), findsOneWidget);
        expect(find.text('Produk 10'), findsOneWidget);
        tester.state<NavigatorState>(find.byType(Navigator)).pop();
        await tester.pumpAndSettle();

        await tester.tap(find.text('Profil').hitTestable());
        await tester.pumpAndSettle();
        expect(find.text('Sign In').hitTestable(), findsOneWidget);
      }, _marketplaceClient),
    );
  }

  testWidgets(
    'Carousel berputar otomatis dan mengulang jeda setelah dipilih',
    (tester) => http.runWithClient(() async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await _pumpPreview(tester);
      await _showMemberPreview(tester);

      expect(find.text('Donasikan Kain →').hitTestable(), findsOneWidget);
      final firstDot = tester.getCenter(find.byTooltip('Slide Donasi'));
      final secondDot = tester.getCenter(find.byTooltip('Slide Batik Story'));
      expect(secondDot.dx - firstDot.dx, 26);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('Jelajahi Batik Story →').hitTestable(), findsOneWidget);

      await tester.pump(const Duration(seconds: 4));
      await tester.tap(find.byTooltip('Slide Upcycling'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Ajukan Upcycling →').hitTestable(), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text('Donasikan Kain →').hitTestable(), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    }, _marketplaceClient),
  );

  testWidgets('Bottom nav tersedia di tab utama dan detail produk', (
    tester,
  ) => http.runWithClient(() async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 700);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await _pumpPreview(tester);

    final bar = find.byType(ReBatikBottomNav);
    Future<void> openTab(ReBatikTab tab) async {
      await tester.tap(
        find.descendant(of: bar, matching: find.text(tab.label)),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<ReBatikBottomNav>(bar).selected, tab);
      expect(tester.takeException(), isNull, reason: tab.label);
    }

    for (final tab in [
      ReBatikTab.story,
      ReBatikTab.rewards,
      ReBatikTab.marketplace,
    ]) {
      await openTab(tab);
    }

    // Katalog diawali hero, jadi kartu produk perlu di-scroll ke tengah
    // layar dulu (tidak tertutup header pencarian yang menempel).
    await Scrollable.ensureVisible(
      tester.element(find.text('Produk 1').first),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Produk 1').hitTestable().first);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Detail Produk'), findsOneWidget);
    expect(tester.widget<ReBatikBottomNav>(bar).selected, ReBatikTab.marketplace);
    expect(find.byTooltip('Open navigation menu'), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await openTab(ReBatikTab.home);
    expect(Navigator.of(tester.element(bar)).canPop(), isFalse);
    expect(tester.takeException(), isNull);
  }, _marketplaceClient));

  testWidgets('Drawer membuka Rewards, Marketplace, dan Drop-Off Point', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MyApp(startAtLogin: false, showSplash: false),
    );
    expect(find.text('Selamat Datang di'), findsOneWidget);

    final menu = find.byTooltip('Open navigation menu');
    final logo = find.byType(RebatikLogoBadge);
    final homeLogoPosition = tester.getCenter(logo);
    final homeMenuPosition = tester.getCenter(menu);
    final homeBellPosition = tester.getCenter(find.byTooltip('Notifikasi'));
    expect(find.widgetWithText(AppBar, 'ReBatik'), findsOneWidget);
    expect(
      homeMenuPosition.dx,
      lessThan(homeBellPosition.dx),
    );
    await tester.tap(menu);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byType(Drawer)).dx, 0);
    await tester.tap(find.byTooltip('Tutup menu'));
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsNothing);

    for (final title in [
      'Batik Story',
      'Points & Rewards',
      'Marketplace',
      'Drop-Off Point',
    ]) {
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      final drawer = find.byType(Drawer);
      expect(
        find.descendant(of: drawer, matching: find.text('Upcycling')),
        findsOneWidget,
      );
      final item = find.descendant(of: drawer, matching: find.text(title));
      await tester.ensureVisible(item);
      await tester.pumpAndSettle();
      await tester.tap(item);
      await tester.pumpAndSettle();
      final appBarFinder = find.widgetWithText(AppBar, title);
      expect(appBarFinder, findsOneWidget);
      final appBar = tester.widget<AppBar>(appBarFinder);
      expect(appBar.toolbarHeight, kRebatikToolbarHeight);
      expect(tester.getSize(logo), const Size.square(kRebatikLogoSize));
      expect(tester.getCenter(logo), homeLogoPosition);
      expect(tester.getCenter(menu), homeMenuPosition);
      expect(find.widgetWithText(AppBar, 'ReBatik'), findsNothing);
      final bell = find.byTooltip('Notifikasi');
      if (bell.evaluate().isNotEmpty) {
        expect(tester.getCenter(bell), homeBellPosition);
      }
      expect(appBar.backgroundColor, AppColors.storyMahogany);
      expect(appBar.foregroundColor, AppColors.navbarCream);
      expect(
        find.descendant(of: appBarFinder, matching: find.byType(StoryOrnament)),
        findsOneWidget,
      );
      final pageBackground = find.byType(ReBatikPageBackground);
      expect(pageBackground, findsOneWidget);
      expect(
        tester.getTopLeft(pageBackground).dy,
        tester.getBottomLeft(appBarFinder).dy,
      );
      final cornerBacking = find.descendant(
        of: pageBackground,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is ColoredBox &&
              widget.color == appBar.backgroundColor &&
              widget.child is ClipRRect,
        ),
      );
      expect(cornerBacking, findsOneWidget);
      final clip = tester.widget<ColoredBox>(cornerBacking).child! as ClipRRect;
      expect(
        clip.borderRadius,
        const BorderRadius.vertical(top: Radius.circular(30)),
      );
    }
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();
    expect(find.text('Selamat Datang di'), findsOneWidget);
  });

  testWidgets('Sign In punya tombol Lanjut sebagai Tamu menuju beranda', (
    tester,
  ) async {
    AuthSession.clear();
    await tester.pumpWidget(const MyApp(showSplash: false));
    expect(find.byType(ReBatikPageBackground), findsNothing);
    final background = find.image(const AssetImage(AppAssets.bgSignIn));
    expect(tester.widget<Image>(background).fit, BoxFit.cover);
    expect(tester.widget<Image>(background).alignment, Alignment.topCenter);
    final guest = find.text('Lanjut sebagai Tamu');
    expect(guest, findsOneWidget);
    await tester.ensureVisible(guest);
    await tester.tap(guest);
    await tester.pumpAndSettle();
    expect(find.text('Selamat Datang di'), findsOneWidget);
    expect(AuthSession.isLoggedIn, isFalse);
  });

  testWidgets('Drawer tamu menampilkan Sign In dan Sign Up', (tester) async {
    AuthSession.clear();
    await tester.pumpWidget(
      const MyApp(startAtLogin: false, showSplash: false),
    );
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    final drawer = find.byType(Drawer);
    for (final label in ['Sign In', 'Sign Up', 'Cari di ReBatik...']) {
      final item = find.descendant(
        of: drawer,
        matching: label.startsWith('Cari')
            ? find.byType(TextField)
            : find.text(label),
      );
      await tester.ensureVisible(item);
      expect(item, findsOneWidget);
    }
    expect(
      find.descendant(of: drawer, matching: find.text('Keluar')),
      findsNothing,
    );
  });

  testWidgets('Drawer pengguna masuk menampilkan menu akun', (tester) async {
    AuthSession.current = const AuthUser(username: 'budi santoso');
    addTearDown(AuthSession.clear);
    await tester.pumpWidget(
      const MyApp(startAtLogin: false, showSplash: false),
    );
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    final drawer = find.byType(Drawer);
    for (final label in [
      'budi santoso',
      'Keranjang',
      'Pesanan Saya',
      'Riwayat Poin',
      'Donasi Saya',
      'Upcycling Request',
      'Atur Akun',
      'Keluar',
    ]) {
      final item = find.descendant(of: drawer, matching: find.text(label));
      await tester.ensureVisible(item);
      expect(item, findsOneWidget, reason: label);
    }
    expect(
      find.descendant(of: drawer, matching: find.text('Sign In')),
      findsNothing,
    );
    final settings = find.descendant(of: drawer, matching: find.text('Atur Akun'));
    await tester.ensureVisible(settings);
    await tester.pumpAndSettle();
    await tester.tap(settings);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Open navigation menu'), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Open navigation menu'), findsOneWidget);
    expect(find.byTooltip('Tutup menu'), findsNothing);
  });

  testWidgets(
    'Home memakai rute auth resmi dan sesi Eco-Member',
    (tester) => http.runWithClient(() async {
      await tester.pumpWidget(
        const MyApp(startAtLogin: false, showSplash: false),
      );
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();
      expect(find.byType(RegisterPage), findsOneWidget);
      final background = find.image(const AssetImage(AppAssets.bgSignUp));
      expect(tester.widget<Image>(background).fit, BoxFit.fitHeight);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Keranjang'));
      await tester.pumpAndSettle();
      expect(find.text('Masuk dulu untuk melihat keranjang.'), findsOneWidget);
      tester
          .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
          .hideCurrentSnackBar();
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Notifikasi'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginPage), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).at(0), 'rani');
      await tester.enterText(find.byType(TextFormField).at(1), 'contoh123');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(AuthSession.current?.username, 'rani');
      expect(find.text('Halo, rani!'), findsOneWidget);
      expect(find.text('158 poin'), findsOneWidget);

      await tester.tap(find.byTooltip('Keranjang'));
      await tester.pumpAndSettle();
      expect(find.byType(CartPage), findsOneWidget);
      expect(find.text('Keranjangmu masih kosong'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Notifikasi'));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationsPage), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Halo, rani!'), findsOneWidget);

      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      final logout = find.text('Keluar');
      await tester.ensureVisible(logout);
      await tester.pumpAndSettle();
      await tester.tap(logout.hitTestable());
      await tester.pumpAndSettle();
      expect(AuthSession.isLoggedIn, isFalse);
      expect(find.byType(LoginPage), findsOneWidget);
      final guest = find.text('Lanjut sebagai Tamu');
      await tester.ensureVisible(guest);
      await tester.tap(guest);
      await tester.pumpAndSettle();
      expect(find.text('Selamat Datang di'), findsOneWidget);
    }, _marketplaceClient),
  );

  testWidgets('Home memuat saldo dan produk saat ditarik untuk refresh', (
    tester,
  ) async {
    AuthSession.current = const AuthUser(username: 'rani');
    AuthSession.sessionId = 'test-session';
    final marketplace = _marketplaceClient();
    addTearDown(marketplace.close);
    var availablePoints = 1580;
    var overviewRequests = 0;
    var productRequests = 0;

    await http.runWithClient(
      () async {
        await tester.pumpWidget(
          MaterialApp(theme: AppTheme.light, home: const ReBatikPage()),
        );
        await tester.pumpAndSettle();
        expect(find.text('1.580 poin'), findsOneWidget);
        expect(overviewRequests, 1);
        expect(productRequests, 1);

        availablePoints = 800;
        await tester.drag(
          find.byType(SingleChildScrollView).first,
          const Offset(0, 500),
        );
        await tester.pumpAndSettle();
        expect(find.text('800 poin'), findsOneWidget);
        expect(find.text('Produk terbaru'), findsOneWidget);
        expect(overviewRequests, 2);
        expect(productRequests, 2);

        await tester.tap(find.text('Reward'));
        await tester.pumpAndSettle();
        expect(find.text('Ringkasan'), findsOneWidget);

        availablePoints = 0;
        await tester.tap(find.text('Home'));
        await tester.pumpAndSettle();
        expect(find.text('0 poin'), findsOneWidget);
        expect(overviewRequests, 4);
      },
      () => MockClient((request) async {
        if (request.url.path == '/api/v1/rewards/overview/') {
          expect(request.headers['cookie'], 'sessionid=test-session');
          overviewRequests++;
          return _rewardsOverviewResponse(availablePoints);
        }
        if (request.url.path == '/api/v1/marketplace/products/' &&
            ++productRequests > 1) {
          return http.Response(
            jsonEncode([
              {'id': 1, 'name': 'Produk terbaru', 'price': 100000},
            ]),
            200,
          );
        }
        return http.Response.fromStream(await marketplace.send(request));
      }),
    );
  });

  test('formatRupiah memakai pemisah ribuan titik', () {
    expect(formatRupiah(0), 'Rp0');
    expect(formatRupiah(5000), 'Rp5.000');
    expect(formatRupiah(1250000), 'Rp1.250.000');
  });

  test('Product dan DropOffPoint dibaca dari JSON API', () {
    final product = Product.fromJson({
      'id': 1,
      'name': 'Tas Perca Parang',
      'motif': 'Parang',
      'category': 'TAS',
      'category_display': 'Tas',
      'description': '',
      'badge_status': null,
      'material_source': 'Kain perca',
      'artisan_origin': 'Solo',
      'price': 150000,
      'stock': 2,
      'is_in_stock': true,
      'image_url': '',
    });

    expect(product.imageUrl, isNull);
    expect(product.isInStock, isTrue);

    final point = DropOffPoint.fromJson({
      'id': 7,
      'code': 'rbt-dpk-01',
      'name': 'Drop-off Margonda',
      'address': 'Jl. Margonda',
      'city': 'Depok',
      'province': 'Jawa Barat',
      'operating_hours': '08:30 - 20:00 WIB',
      'phone': '0812',
      'accepted_items': ['Kain Perca Batik'],
      'maps_url': null,
    });

    expect(point.acceptedItems, ['Kain Perca Batik']);
  });
}
