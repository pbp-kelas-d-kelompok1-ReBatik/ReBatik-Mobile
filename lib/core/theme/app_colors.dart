import 'package:flutter/material.dart';

// Design token warna yang bersumber dari stylesheet situs web ReBatik.
class AppColors {
  AppColors._();

  // Palet utama dari style.css.
  static const Color bar = Color(0xFF624A38);
  static const Color cream = Color(0xFFE9D7B9);
  static const Color creamLight = Color(0xFFFFF8ED);
  static const Color brown = Color(0xFF4A2E23);
  static const Color brownDark = Color(0xFF5A3022);
  static const Color brownMuted = Color(0xFF785A4B);
  static const Color gold = Color(0xFFD9A441);
  static const Color focus = Color(0xFFFFF3CF);
  static const Color button = Color(0xFFA8613E);
  static const Color buttonHover = Color(0xFF7D422D);
  static const Color actionAccent = Color(0xFFC9965F);
  static const Color card = Color(0xFFFFF9F1);
  static const Color border = Color(0xFFE2CDB9);
  static const Color danger = Color(0xFF8B3329);
  static const Color dangerHover = Color(0xFF70261F);

  // Warna penyusun gradient tombol utama dan tombol berbahaya.
  static const Color primaryActionStart = Color(0xFF7F5237);
  static const Color primaryActionEnd = Color(0xFF432E2B);
  static const Color dangerActionStart = Color(0xFFB6534B);
  static const Color dangerActionEnd = Color(0xFF7A3027);

  // Palet latar halaman dari bagian home pada style.css.
  static const Color homeBrown = Color(0xFF603B29);
  static const Color homeBrownDark = Color(0xFF422719);
  static const Color homeBrownLight = Color(0xFF8A5234);
  static const Color homeCream = Color(0xFFFFF7E9);
  static const Color homeCreamLight = Color(0xFFFFFAF2);
  static const Color homePeach = Color(0xFFF0C19D);
  static const Color homeGold = Color(0xFFDCA34F);
  static const Color homeGoldLight = Color(0xFFF1CC83);
  static const Color homeText = Color(0xFF684832);

  // Warna penyusun gradient hero pada halaman utama web.
  static const Color heroStart = Color(0xFFF9E8D2);
  static const Color heroMiddle = Color(0xFFEFC19E);
  static const Color heroEnd = Color(0xFFDBA17D);

  // Gradasi dan konten navbar dari navbar.css.
  static const Color navbarStart = Color(0xFF583725);
  static const Color navbarMiddle = Color(0xFF6B452F);
  static const Color navbarEnd = Color(0xFF4C3022);
  static const Color navbarCopper = Color(0xFFB9743F);
  static const Color navbarCopperDark = Color(0xFF9C5E30);
  static const Color navbarGold = homeGoldLight;
  static const Color navbarCream = Color(0xFFFFF4E2);
  static const Color navbarText = Color(0xFFF6E4C8);
  static const Color navbarIconMuted = Color(0xFFDFC6AA);
  static const Color navbarInk = Color(0xFF4A2A1A);
  static const Color navbarRed = Color(0xFFD8374B);

  // Token khusus modul Upcycling dari upcycling.css.
  static const Color upcyclingPanel = Color(0xFFF3EBE1);
  static const Color upcyclingSurface = Color(0xFFFCF9F5);
  static const Color upcyclingCardBorder = Color(0xFFE7C9A8);
  static const Color upcyclingSoft = Color(0xFFF0E2D5);
  static const Color upcyclingSummary = Color(0xFFECDDCE);

  // Warna gradient interaksi khusus Upcycling.
  static const Color upcyclingButtonStart = Color(0xFF673A1F);
  static const Color upcyclingButtonEnd = Color(0xFF98706B);
  static const Color upcyclingSelectedStart = Color(0xFFE5B77B);

  // Warna status permintaan Upcycling.
  static const Color statusPending = Color(0xFFDBE6F1);
  static const Color statusPendingText = Color(0xFF1F3A56);
  static const Color statusProcessing = Color(0xFFF3DCC0);
  static const Color statusProcessingText = Color(0xFF6A3B12);
  static const Color statusCompleted = Color(0xFFD6E6D2);
  static const Color statusCompletedText = Color(0xFF1F4A22);
  static const Color statusCancelled = Color(0xFFF4D6D2);
  static const Color statusCancelledText = Color(0xFF7A3027);

  // Bayangan card yang setara dengan cokelat web pada opasitas 22 persen.
  static const Color cardShadow = Color(0x384A2E23);

  // Bayangan tombol aksi utama pada opasitas 30 persen.
  static const Color primaryActionShadow = Color(0x4D4A2E23);

  // Token khusus modul Batik Story (mengikuti mockup desain terbaru).
  static const Color storyMahogany = Color(0xFF5A2512);
  static const Color storyMahoganyDark = Color(0xFF3F1A0D);
  static const Color storyMahoganyLight = Color(0xFF7A3A1E);
  static const Color storyGold = Color(0xFFF5B84D);
  static const Color storyGoldLight = Color(0xFFFFD58A);
  static const Color storyGoldDeep = Color(0xFFC77A12);
  static const Color storySheetTop = Color(0xFFFCEBD4);
  static const Color storySheetBottom = Color(0xFFFEF4E6);
  static const Color storyCard = Color(0xFFFFF8EE);
  static const Color storyCardBorder = Color(0xFFF1DCC0);
  static const Color storyInk = Color(0xFF3A1A0C);
  static const Color storyBody = Color(0xFF55372A);
  static const Color storyBadge = Color(0xFFEB7A1B);

  // Permukaan dan bayangan.
  static const Color raisedSurface = Color(0xFFFFFAF1);
  static const Color warmSurface = Color(0xFFFFF9F0);
  static const Color storyPanel = Color(0xFFFFF6E8);
  static const Color headerSurface = Color(0xFFFFF1DC);
  static const Color dialogSurface = Color(0xFFFFF3E0);
  static const Color filterSurface = Color(0xFFFFF3E3);
  static const Color kawungPetal = Color(0xFFFFF1DE);
  static const Color subtleBlackShadow = Color(0x33000000);
  static const Color dialogShadow = Color(0x40000000);
  static const Color storyOverlayShadow = Color(0x44000000);
  static const Color darkControlShadow = Color(0x4D000000);
  static const Color deepBlackShadow = Color(0x55000000);
  static const Color drawerHeaderShadow = Color(0x66000000);
  static const Color warmTileShadow = Color(0x2E5A2512);
  static const Color warmCardShadow = Color(0x335A2512);
  static const Color warmActiveShadow = Color(0x555A2512);
  static const Color mahoganyShadow = Color(0x4D3F1A0D);
  static const Color settingsTileShadow = Color(0x1A5A2512);

  // Home.
  static const Color heroFade = Color(0x00FFF3DF);
  static const Color heroGlow = Color(0xCCFFF5DC);
  static const Color homeBannerShade = Color(0xED21140F);
  static const Color homeBannerShadeMiddle = Color(0xB321140F);
  static const Color homeBannerShadeSoft = Color(0x2921140F);

  // Autentikasi dan drawer.
  static const Color warmInk = Color(0xFF4A2412);
  static const Color drawerSurface = Color(0xFFFFF3E2);
  static const Color drawerBadgeRed = Color(0xFFE0262F);
  static const Color drawerTileShade = Color(0xFFF8E8CF);
  static const Color drawerAvatar = Color(0xFFF9D9A0);
  static const Color drawerSearchOutline = Color(0xFF8A4B25);
  static const Color drawerButtonStart = Color(0xFFFFCB5B);
  static const Color drawerButtonEnd = Color(0xFFF2A92B);
  static const Color drawerButtonShadow = Color(0x40B8621A);
  static const Color drawerGoldShadow = Color(0x66F5B84D);
  static const Color brandOutline = Color(0xFFC98A3A);
  static const Color unreadBadge = Color(0xFFE8262E);
  static const Color authAccent = Color(0xFFB35A12);
  static const Color authOutline = Color(0xFFE6BC92);
  static const Color authLegacyBackground = Color(0xFFFDF1E3);
  static const Color authFieldFill = Color(0xD9FFF9F0);
  static const Color authError = Color(0xFFA32A1D);
  static const Color authPrimaryStart = Color(0xFF93511F);
  static const Color authPrimaryEnd = Color(0xFF5A2D12);
  static const Color authAccentStart = Color(0xFFDC8A30);
  static const Color authAccentEnd = Color(0xFFB8621A);
  static const Color authButtonShadow = Color(0x40502810);
  static const Color authSuccessHalo = Color(0xFFF6DDB8);
  static const Color authSuccessInk = Color(0xFF2B1A12);
  static const Color authConfetti = Color(0xFFFFC21A);

  // Batik Story.
  static const Color storyTagSurface = Color(0xFFFBDDA8);
  static const Color storyPanelShadow = Color(0x1F6B2B14);
  static const Color storyFeatureShadow = Color(0x2E6B2B14);
  static const Color storyCardShadow = Color(0x246B2B14);
  static const Color storyShareOptionShadow = Color(0x336B2B14);
  static const Color storyBadgeStart = Color(0xFFFFD98F);
  static const Color storyBadgeEnd = Color(0xFFF3B24A);
  static const Color storyBadgeShadow = Color(0x33C77A12);
  static const Color storyHeroShade = Color(0xF23A180B);
  static const Color storyHeroShadeMiddle = Color(0xD93A180B);
  static const Color storyHeroShadeSoft = Color(0x663A180B);
  static const Color storyHeroText = Color(0xFFFFEEDB);
  static const Color storyActionStart = Color(0xFFFFD27A);
  static const Color storyActionEnd = Color(0xFFF0A93A);
  static const Color storyShareSurface = Color(0xFFFCE6C8);
  static const Color shareDragHandle = Color(0xFFC9B6A3);
  static const Color shareErrorSurface = Color(0xFFFFE9E5);
  static const Color storyFilterText = Color(0xFFFFE9CC);

  // Pengaturan, pesanan, dan notifikasi.
  static const Color notificationReadSurface = Color(0xFFFCF3E6);
  static const Color orderIconSurface = Color(0xFFFBE5C0);
  static const Color orderPendingSurface = Color(0xFFFBE9CF);
  static const Color orderCancelledSurface = Color(0xFFFADBD5);
  static const Color settingsNoteSurface = Color(0xFFFFF3DE);
  static const Color settingsOutline = Color(0xFFF0DCC4);
  static const Color settingsSaveStart = Color(0xFF8A4A32);
  static const Color settingsSwitchOn = Color(0xFFB4560C);
  static const Color settingsSwitchOff = Color(0xFFE2D3CA);
  static const Color settingsIconSurface = Color(0xFFFCE6C9);
  static const Color settingsDangerText = Color(0xFFC4161C);
  static const Color settingsDangerIcon = Color(0xFFB3261E);
  static const Color settingsDangerSurface = Color(0xFFFCE6E4);
  static const Color settingsDangerOutline = Color(0xFFF1CFCB);
  static const Color settingsDangerIconSurface = Color(0xFFFAD3CF);
  static const Color deleteAccountScrim = Color(0x99402B1F);
  static const Color deleteDialogShade = Color(0xFFFEEBD0);
  static const Color deleteButtonStart = Color(0xFFB8403A);
  static const Color deleteButtonEnd = Color(0xFF8A1B16);
  static const Color deleteButtonShadow = Color(0x4D8A1B16);
  static const Color deleteDialogGlow = Color(0xFFFFE2B0);
  static const Color deleteDialogGlowFade = Color(0x00FFE2B0);
  static const Color deleteIconStart = Color(0xFFFBE4BE);
  static const Color deleteIconEnd = Color(0xFFF1CF9B);

  // Marketplace dan Batik Custom.
  static const Color marketplaceBrown = Color(0xFF795548);
  static const Color marketplaceBrownDark = Color(0xFF5D4037);
  static const Color marketplaceBrownLight = Color(0xFF8D6E63);
  static const Color marketplaceCream = Color(0xFFF4EBDD);
  static const Color marketplaceBackground = Color(0xFFFAF7F0);
  static const Color customRecommendationShade = Color(0xFFFCEBD3);
  static const Color customCanvasPlain = Color(0xFFF5E9D6);
  static const Color customCanvasCream = Color(0xFFF1DFC4);
  static const Color customCanvasPaper = Color(0xFFEAD8BC);
  static const Color customTint = Color(0xFF874A29);
  static const String customTintHex = '#874a29';
  static const List<String> customSwatches = [
    customTintHex,
    '#c99a52',
    '#716743',
    '#f1dfc4',
    '#542f1c',
  ];
  static const Color customDeleteSurface = Color(0xFFFCEDEA);
  static const Color customDesignSurface = Color(0xFFF8EAD4);

  // Warna merek eksternal.
  static const Color googleBlue = Color(0xFF4285F4);
  static const Color googleGreen = Color(0xFF34A853);
  static const Color googleYellow = Color(0xFFFBBC05);
  static const Color googleRed = Color(0xFFEA4335);
  static const Color whatsAppGreen = Color(0xFF25D366);
  static const Color instagramGold = Color(0xFFFEDA75);
  static const Color instagramOrange = Color(0xFFFA7E1E);
  static const Color instagramPink = Color(0xFFD62976);
  static const Color instagramIndigo = Color(0xFF4F5BD5);
  static const Color telegramBlue = Color(0xFF2AABEE);
  static const Color facebookBlue = Color(0xFF1877F2);

  // Palet contoh motif.
  static const Color soganBrown = Color(0xFF6D4C41);
  static const Color batikBlue = Color(0xFF1565C0);
  static const Color batikIndigo = Color(0xFF283593);
  static const Color terracottaDark = Color(0xFFBF360C);
  static const Color batikSlate = Color(0xFF455A64);
  static const Color soganGold = Color(0xFFD7B98E);
  static const Color terracotta = Color(0xFFE64A19);
  static const Color terracottaLight = Color(0xFFFFCCBC);
  static const Color indigoDark = Color(0xFF1A237E);
  static const Color indigoMedium = Color(0xFF3F51B5);
  static const Color indigoLight = Color(0xFFC5CAE9);
  static const Color slateDark = Color(0xFF37474F);
  static const Color slateMedium = Color(0xFF90A4AE);
  static const Color slateLight = Color(0xFFECEFF1);
}
