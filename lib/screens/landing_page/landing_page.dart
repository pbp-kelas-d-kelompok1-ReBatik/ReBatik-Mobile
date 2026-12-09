import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/widgets/rebatik_scaffold.dart';
import '../impact_tracker/impact_tracker_page.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final _aboutKey = GlobalKey();

  void _scrollToAbout() {
    final aboutContext = _aboutKey.currentContext;
    if (aboutContext == null) return;

    Scrollable.ensureVisible(
      aboutContext,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
      alignment: 0.08,
    );
  }

  void _openImpactTracker() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const ImpactTrackerPage()));
  }

  @override
  Widget build(BuildContext context) {
    return ReBatikScaffold(
      title: 'Tentang ReBatik',
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xFF986047),
              Color(0xFFBD8061),
              Color(0xFFDDA989),
              Color(0xFFD9BE98),
            ],
            stops: [0, 0.38, 0.68, 1],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.only(bottom: 28),
          children: [
            _hero(),
            _aboutSection(),
            _problemSection(),
            _impactSection(),
          ],
        ),
      ),
    );
  }

  Widget _hero() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 35, 24, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'UPCYCLE  •  CULTURE  •  VALUE',
                style: TextStyle(
                  color: Color(0xFFFFFAF4),
                  fontFamily: AppFonts.plusJakartaSans,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Re-Batik',
                style: TextStyle(
                  color: Color(0xFFFFFAF4),
                  fontFamily: AppFonts.garamond,
                  fontSize: 64,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w700,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Menghidupkan Kembali Kain Tak Terpakai',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: AppFonts.garamond,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Platform upcycling yang memadukan kain tak '
                'terpakai dengan seni dan budaya batik Nusantara.',
                style: TextStyle(
                  color: Color(0xFFFFFAF4),
                  fontFamily: AppFonts.garamond,
                  fontSize: 17,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _scrollToAbout,
                icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
                label: const Text('More About ReBatik'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF100C09),
                  foregroundColor: const Color(0xFFFFFAF4),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 11,
                  ),
                  shape: const StadiumBorder(),
                  textStyle: const TextStyle(
                    fontFamily: AppFonts.garamond,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _aboutSection() {
    final cards = [
      const _ValueCard(
        icon: Icons.recycling_rounded,
        title: 'UPCYCLE',
        description: 'Memanfaatkan kembali kain yang sudah tidak digunakan.',
      ),
      const _ValueCard(
        icon: Icons.local_florist_outlined,
        title: 'CULTURE',
        description: 'Melestarikan seni dan budaya batik Nusantara.',
      ),
      const _ValueCard(
        icon: Icons.auto_awesome_outlined,
        title: 'VALUE',
        description: 'Menciptakan nilai baru melalui kreativitas dan inovasi.',
      ),
    ];

    return Center(
      key: _aboutKey,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: const Color(0xFFF1E6D5),
            border: Border.all(color: const Color(0xA6FFF8ED)),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionLabel('ABOUT REBATIK'),
              const SizedBox(height: 5),
              const Text(
                'What Is ReBatik?',
                style: TextStyle(
                  color: Color(0xFF4A2E23),
                  fontFamily: AppFonts.garamond,
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'ReBatik adalah platform yang memadukan konsep '
                'upcycling dengan kreativitas seni dan warisan '
                'budaya Indonesia. Kain dan pakaian yang sudah '
                'tidak terpakai dapat diolah kembali menjadi karya '
                'yang memiliki nilai estetika, budaya, dan ekonomi.',
                style: TextStyle(
                  color: Color(0xFF624735),
                  fontFamily: AppFonts.garamond,
                  fontSize: 16,
                  height: 1.65,
                ),
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth >= 620) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (int i = 0; i < cards.length; i++)
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: i == cards.length - 1 ? 0 : 10,
                              ),
                              child: cards[i],
                            ),
                          ),
                      ],
                    );
                  }

                  return Column(
                    children: [
                      for (int i = 0; i < cards.length; i++) ...[
                        _ValueCard(
                          icon: cards[i].icon,
                          title: cards[i].title,
                          description: cards[i].description,
                          horizontal: true,
                        ),
                        if (i != cards.length - 1) const SizedBox(height: 10),
                      ],
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _problemSection() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
          decoration: BoxDecoration(
            color: const Color(0xFFF1E6D5),
            border: Border.all(color: const Color(0xA6FFF8ED)),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Stack(
            children: [
              Positioned(
                top: -12,
                right: -14,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 0.48,
                    child: Image.asset(
                      AppAssets.cloudRight,
                      width: 86,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -22,
                left: -17,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 0.42,
                    child: Transform.flip(
                      flipX: true,
                      child: Image.asset(
                        AppAssets.cloudRight,
                        width: 100,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth >= 720) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(child: _problemText()),
                        const SizedBox(width: 30),
                        Expanded(child: _problemImage()),
                      ],
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _problemText(),
                      const SizedBox(height: 20),
                      _problemImage(),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _problemText() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel('THE PROBLEM'),
        const SizedBox(height: 8),
        const Text(
          'Limbah Tekstil Yang Terus Bertambah',
          style: TextStyle(
            color: Color(0xFF4A2E23),
            fontFamily: AppFonts.garamond,
            fontSize: 32,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Setiap pakaian dan kain memiliki proses serta sumber daya '
          'di balik pembuatannya. Namun, ketika tidak lagi digunakan, '
          'banyak kain hanya tersimpan, dibuang, atau berakhir sebagai '
          'limbah tekstil. Tanpa pengelolaan yang tepat, material '
          'tersebut terus menumpuk dan semakin kehilangan kesempatan '
          'untuk dimanfaatkan kembali.',
          textAlign: TextAlign.justify,
          style: TextStyle(
            color: Color(0xFF624735),
            fontFamily: AppFonts.garamond,
            fontSize: 15,
            height: 1.65,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Padahal, kain yang sudah tidak terpakai belum tentu '
          'kehilangan nilainya. Melalui pemilahan, kreativitas, '
          'dan pengolahan kembali, material tersebut masih dapat '
          'memiliki fungsi dan kehidupan baru.',
          textAlign: TextAlign.justify,
          style: TextStyle(
            color: Color(0xFF624735),
            fontFamily: AppFonts.garamond,
            fontSize: 15,
            height: 1.65,
          ),
        ),
      ],
    );
  }

  Widget _problemImage() {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Image.asset(
            'assets/images/home/limbah-kain.jpg',
            width: double.infinity,
            height: 225,
            fit: BoxFit.cover,
            semanticLabel:
                'Kumpulan limbah kain yang dapat dimanfaatkan kembali',
            errorBuilder: (context, error, stackTrace) => Container(
              height: 225,
              width: double.infinity,
              color: const Color(0xFFD8C0AA),
              alignment: Alignment.center,
              child: const Icon(
                Icons.image_not_supported_outlined,
                color: Color(0xFF624735),
                size: 42,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Melalui donasi dan upcycling, ReBatik mengajak masyarakat '
          'mengubah kain tak terpakai menjadi karya baru yang '
          'memadukan kreativitas dengan keindahan budaya batik Nusantara.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF624735),
            fontFamily: AppFonts.garamond,
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _impactSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      child: Center(
        child: FilledButton.icon(
          onPressed: _openImpactTracker,
          icon: const Icon(Icons.insights_rounded, size: 19),
          label: const Text('View Our Impact Tracker'),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF100C09),
            foregroundColor: const Color(0xFFFFFAF4),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            shape: const StadiumBorder(),
            textStyle: const TextStyle(
              fontFamily: AppFonts.garamond,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: Color(0xFF795238),
        fontFamily: AppFonts.plusJakartaSans,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
    );
  }
}

class _ValueCard extends StatelessWidget {
  const _ValueCard({
    required this.icon,
    required this.title,
    required this.description,
    this.horizontal = false,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final iconWidget = Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(
        color: Color(0xFFBD987E),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 22, color: const Color(0xFFF9ECDD)),
    );

    final textWidget = Column(
      crossAxisAlignment: horizontal
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Text(
          title,
          textAlign: horizontal ? TextAlign.start : TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF704F3C),
            fontFamily: AppFonts.plusJakartaSans,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          description,
          textAlign: horizontal ? TextAlign.start : TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF5D4231),
            fontFamily: AppFonts.garamond,
            fontSize: 13,
            height: 1.4,
          ),
        ),
      ],
    );

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: horizontal ? 76 : 145),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFD8C0AA),
        border: Border.all(color: const Color(0xFFD9C4B1)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: horizontal
          ? Row(
              children: [
                iconWidget,
                const SizedBox(width: 12),
                Expanded(child: textWidget),
              ],
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [iconWidget, const SizedBox(height: 9), textWidget],
            ),
    );
  }
}
