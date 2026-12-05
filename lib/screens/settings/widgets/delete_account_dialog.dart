import 'package:flutter/material.dart';
import 'package:rebatik_mobile/core/constants/app_assets.dart';
import 'package:rebatik_mobile/core/theme/app_colors.dart';
import 'package:rebatik_mobile/core/theme/app_fonts.dart';
import 'package:rebatik_mobile/screens/batik_story/widgets/story_ornaments.dart';

/// Dialog "Hapus Akun" dengan maskot menangis. Mengembalikan true bila
/// pengguna menekan tombol Hapus Akun.
Future<bool> showDeleteAccountDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    barrierColor: const Color(0x99402B1F),
    builder: (_) => const _DeleteAccountDialog(),
  );
  return result ?? false;
}

class _DeleteAccountDialog extends StatelessWidget {
  const _DeleteAccountDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 70),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(34),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFF3E0), Color(0xFFFEEBD0)],
              ),
              border: Border.all(color: AppColors.storyGold, width: 3),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x55000000),
                  blurRadius: 20,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(31),
              child: Stack(
                children: [
                  const Positioned(
                    top: 0,
                    left: 0,
                    child: StoryOrnament(
                      alignment: Alignment.topLeft,
                      width: 110,
                      height: 90,
                    ),
                  ),
                  const Positioned(
                    top: 0,
                    right: 0,
                    child: StoryOrnament(
                      alignment: Alignment.topRight,
                      width: 110,
                      height: 90,
                    ),
                  ),
                  const Positioned(
                    bottom: 0,
                    left: 0,
                    child: StoryOrnament(
                      alignment: Alignment.bottomLeft,
                      width: 100,
                      height: 60,
                    ),
                  ),
                  const Positioned(
                    bottom: 0,
                    right: 0,
                    child: StoryOrnament(
                      alignment: Alignment.bottomRight,
                      width: 100,
                      height: 60,
                    ),
                  ),
                  Positioned(
                    right: 0,
                    top: 70,
                    child: Opacity(
                      opacity: 0.9,
                      child: const TempleSilhouette(width: 110),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(26, 92, 26, 28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _TitleBadge(),
                        const SizedBox(height: 16),
                        const Text(
                          'Anda yakin ingin menghapus akun Anda?',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppFonts.garamond,
                            fontSize: 28,
                            height: 1.15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.storyInk,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Tindakan ini tidak dapat dibatalkan. Semua data, '
                          'termasuk riwayat pesanan, donasi, upcycling, dan '
                          'preferensi Anda akan dihapus secara permanen.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppFonts.garamond,
                            fontSize: 18,
                            height: 1.35,
                            color: AppColors.storyInk,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () =>
                                    Navigator.of(context).pop(false),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.storyInk,
                                  backgroundColor: const Color(0xFFFFF1DC),
                                  side: const BorderSide(
                                    color: AppColors.storyGoldDeep,
                                    width: 1.6,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: const StadiumBorder(),
                                  textStyle: const TextStyle(
                                    fontFamily: AppFonts.garamond,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                child: const Text('Batal'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(999),
                                  gradient: const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0xFFB8403A),
                                      Color(0xFF8A1B16),
                                    ],
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x4D8A1B16),
                                      blurRadius: 8,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: TextButton.icon(
                                  onPressed: () =>
                                      Navigator.of(context).pop(true),
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                    shape: const StadiumBorder(),
                                    textStyle: const TextStyle(
                                      fontFamily: AppFonts.garamond,
                                      fontSize: 21,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 26,
                                  ),
                                  label: const Text('Hapus Akun'),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Maskot menangis menempel di atas kartu.
          Positioned(
            top: 0,
            child: Container(
              width: 150,
              height: 150,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0xFFFFE2B0), Color(0x00FFE2B0)],
                ),
              ),
              child: Image.asset(AppAssets.cryingMascot, fit: BoxFit.contain),
            ),
          ),
          // Tombol tutup (X) di pojok kanan atas kartu.
          Positioned(
            top: 50,
            right: -4,
            child: Material(
              color: const Color(0xFFFFF3E0),
              shape: const CircleBorder(),
              elevation: 3,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.of(context).pop(false),
                child: const Padding(
                  padding: EdgeInsets.all(10),
                  child: Icon(Icons.close, size: 26, color: AppColors.storyInk),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TitleBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFBE4BE), Color(0xFFF1CF9B)],
        ),
        border: Border.all(color: AppColors.storyGoldDeep, width: 1.6),
      ),
      child: const Text(
        'Hapus Akun',
        style: TextStyle(
          fontFamily: AppFonts.garamond,
          fontSize: 32,
          fontWeight: FontWeight.w700,
          color: AppColors.storyInk,
        ),
      ),
    );
  }
}
