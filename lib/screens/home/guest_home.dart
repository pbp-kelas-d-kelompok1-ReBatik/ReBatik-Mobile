part of '../menu.dart';

class _GuestHome extends StatelessWidget {
  const _GuestHome({required this.onSignIn, required this.onSignUp});

  final VoidCallback onSignIn;
  final VoidCallback onSignUp;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 360;
    return Padding(
      padding: EdgeInsets.fromLTRB(24, compact ? 28 : 40, 24, 28),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(
                width: 18,
                child: Divider(color: AppColors.homeGold),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'WARISAN BUDAYA, KREASI MASA KINI',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: compact ? 10 : 11,
                    letterSpacing: compact ? 1.15 : 1.7,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navbarCopperDark,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const SizedBox(
                width: 18,
                child: Divider(color: AppColors.homeGold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Selamat Datang di',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.brownDark,
              fontSize: compact ? 27 : 30,
            ),
          ),
          Semantics(
            header: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text.rich(
                const TextSpan(
                  text: 'ReBatik',
                  children: [
                    TextSpan(
                      text: '.',
                      style: TextStyle(color: AppColors.homeGold),
                    ),
                  ],
                ),
                style: TextStyle(
                  color: AppColors.brown,
                  fontSize: compact ? 61 : 70,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -3,
                  height: 1.12,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _art('divider', width: 242, height: 18),
          const SizedBox(height: 12),
          Text(
            'Jelajahi keindahan motif batik Nusantara, temukan ceritanya, dan ciptakan gaya batik versimu sendiri.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.homeText,
              fontSize: compact ? 18 : 20,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _GuestButton(
                  label: 'Sign In',
                  prominent: true,
                  onTap: onSignIn,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _GuestButton(
                  label: 'Sign Up',
                  prominent: false,
                  onTap: onSignUp,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _art('tagline-sparkle', width: 14, height: 14),
              const SizedBox(width: 8),
              const Flexible(
                child: Text(
                  'Kenali motifnya, ceritakan maknanya,\nciptakan gayamu.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.brownDark,
                    fontSize: 15,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 18 : 24),
          Container(
            constraints: const BoxConstraints(maxWidth: 304),
            padding: EdgeInsets.symmetric(
              horizontal: 18,
              vertical: compact ? 14 : 18,
            ),
            decoration: BoxDecoration(
              color: AppColors.homeCreamLight,
              border: Border.all(color: AppColors.homeGold, width: 2),
              borderRadius: BorderRadius.circular(46),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.cardShadow,
                  blurRadius: 10,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Text(
              'Hai, aku Kapy! Yuk, jelajahi batik Nusantara bareng aku.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.brownDark,
                fontSize: compact ? 18 : 21,
                height: 1.19,
                fontWeight: FontWeight.bold,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Semantics(
            image: true,
            label: 'Kapy, maskot ReBatik',
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: 342,
                height: 228,
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    Positioned(
                      left: 41,
                      top: -14,
                      child: ImageFiltered(
                        imageFilter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: _art('kapy-glow', width: 260, height: 257),
                      ),
                    ),
                    Positioned(
                      left: -36,
                      top: -63,
                      child: Image.asset(
                        '$_asset/kapy.png',
                        width: 350,
                        height: 350,
                        cacheWidth: 1050,
                      ),
                    ),
                    Positioned(
                      left: 32,
                      top: 58,
                      child: _art('kapy-star-left', width: 21, height: 21),
                    ),
                    Positioned(
                      left: 284,
                      top: 120,
                      child: _art('kapy-star-right', width: 15, height: 15),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.creamLight.withValues(alpha: 0.8),
              border: Border.all(color: AppColors.upcyclingCardBorder),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
              child: Text(
                'Kenali. Lestarikan. Kreasikan.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.homeText,
                  fontSize: 15,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GuestButton extends StatelessWidget {
  const _GuestButton({
    required this.label,
    required this.prominent,
    required this.onTap,
  });

  final String label;
  final bool prominent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final prefix = prominent ? 'sign-in' : 'sign-up';
    return Material(
      color: prominent ? AppColors.brown : AppColors.homeCream,
      shape: StadiumBorder(
        side: BorderSide(
          color: prominent ? AppColors.homeGold : AppColors.homeBrownLight,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: prominent ? AppGradients.primaryAction : null,
        ),
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 54),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  _art('$prefix-flower', width: 20, height: 20),
                  const SizedBox(width: 4),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        style: TextStyle(
                          color: prominent
                              ? AppColors.creamLight
                              : AppColors.brownDark,
                          fontSize: 24,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  _art('$prefix-arrow', width: 20, height: 14),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
