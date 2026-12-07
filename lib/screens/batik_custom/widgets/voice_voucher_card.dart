import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../models/voice_voucher.dart';

// Kartu "Diskon Spesial": pengguna menekan mic lalu mengucapkan kalimat
// voucher untuk mengklaim potongan harga.
class VoiceVoucherCard extends StatefulWidget {
  const VoiceVoucherCard({
    required this.voucher,
    required this.claimed,
    required this.onClaimed,
    super.key,
  });

  final VoiceVoucher voucher;
  final bool claimed;
  final VoidCallback onClaimed;

  @override
  State<VoiceVoucherCard> createState() => _VoiceVoucherCardState();
}

class _VoiceVoucherCardState extends State<VoiceVoucherCard>
    with SingleTickerProviderStateMixin {
  final SpeechToText _speech = SpeechToText();
  late final AnimationController _wave = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  Timer? _ticker;
  bool _ready = false;
  bool _listening = false;
  int _seconds = 0;
  String _heard = '';
  String? _message;

  @override
  void dispose() {
    _ticker?.cancel();
    _wave.dispose();
    _speech.cancel();
    super.dispose();
  }

  Future<bool> _ensureReady() async {
    if (_ready) return true;
    try {
      _ready = await _speech.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') _stop();
        },
        onError: (error) {
          if (!mounted) return;
          _stop();
          setState(() => _message = 'Suara belum terdengar. Coba lagi ya.');
        },
      );
    } catch (_) {
      _ready = false;
    }
    if (!_ready && mounted) {
      setState(
        () => _message =
            'Mikrofon tidak bisa dipakai. Izinkan akses mikrofon di pengaturan.',
      );
    }
    return _ready;
  }

  Future<void> _toggle() async {
    if (widget.claimed) return;
    if (_listening) {
      await _speech.stop();
      _stop();
      _check();
      return;
    }
    if (!await _ensureReady() || !mounted) return;
    setState(() {
      _listening = true;
      _seconds = 0;
      _heard = '';
      _message = null;
    });
    _wave.repeat();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _seconds++);
    });
    await _speech.listen(
      // ignore: deprecated_member_use
      pauseFor: const Duration(seconds: 3),
      listenOptions: SpeechListenOptions(
        listenFor: const Duration(seconds: 12),
        localeId: 'id_ID',
        partialResults: true,
        cancelOnError: true,
      ),
      onResult: (result) {
        if (!mounted) return;
        setState(() => _heard = result.recognizedWords);
        if (matchesVoucher(result.recognizedWords, widget.voucher)) {
          _speech.stop();
          _stop();
          _claim();
        } else if (result.finalResult) {
          _stop();
          _check();
        }
      },
    );
  }

  void _stop() {
    _ticker?.cancel();
    _wave.stop();
    if (mounted && _listening) setState(() => _listening = false);
  }

  void _check() {
    if (!mounted || widget.claimed) return;
    if (matchesVoucher(_heard, widget.voucher)) {
      _claim();
    } else if (_heard.trim().isNotEmpty) {
      setState(
        () => _message = 'Terdengar "$_heard". Ucapkan persis kalimat voucher ya.',
      );
    } else {
      setState(() => _message = 'Belum ada suara terdengar. Coba lagi ya.');
    }
  }

  void _claim() {
    setState(() => _message = null);
    widget.onClaimed();
  }

  String get _time {
    final m = (_seconds ~/ 60).toString();
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.creamLight,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33603B29),
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _header(),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 14),
            child: Column(
              children: [
                _steps(),
                const SizedBox(height: 12),
                if (widget.claimed) _claimedBanner() else _recorderBar(),
                if (_message != null && !widget.claimed)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _message!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.danger,
                        fontSize: 12.5,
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

  Widget _header() {
    return Container(
      height: 132,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.homeBrownLight, AppColors.homeBrown],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 4,
            bottom: -6,
            child: Image.asset(AppAssets.happyMascot, height: 112),
          ),
          Positioned(
            left: 118,
            right: 12,
            top: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Diskon Spesial Menantimu! ✨',
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: AppFonts.garamond,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 6),
                Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(
                        text:
                            'Klaim voucher ReBatik sekarang dengan voice note '
                            'dan dapatkan diskon ',
                      ),
                      TextSpan(
                        text: ' ${widget.voucher.percent}% ',
                        style: const TextStyle(
                          backgroundColor: AppColors.homeGoldLight,
                          color: AppColors.homeBrownDark,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const TextSpan(text: ' untuk pesanan ini!'),
                    ],
                  ),
                  style: const TextStyle(
                    color: AppColors.navbarCream,
                    fontFamily: AppFonts.garamond,
                    fontSize: 14,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _steps() {
    return Row(
      children: [
        Expanded(
          child: _step(1, Icons.mic_none_rounded, 'Rekam\nVoice Note'),
        ),
        _arrow(),
        Expanded(
          child: _step(
            2,
            Icons.graphic_eq_rounded,
            'Ucapkan\n“${widget.voucher.phrase}”',
          ),
        ),
        _arrow(),
        Expanded(
          child: _step(3, Icons.local_offer_outlined, 'Voucher\nDiklaim!'),
        ),
      ],
    );
  }

  Widget _arrow() => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 2),
    child: Icon(Icons.chevron_right, color: AppColors.button, size: 20),
  );

  Widget _step(int number, IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFBE9C8),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 9,
                backgroundColor: AppColors.homeGold,
                child: Text(
                  '$number',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(icon, color: AppColors.homeBrownDark, size: 22),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.homeBrownDark,
              fontFamily: AppFonts.garamond,
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _recorderBar() {
    return Container(
      height: 56,
      padding: const EdgeInsets.only(left: 14, right: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.button.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          _Waveform(animation: _wave, active: _listening),
          const SizedBox(width: 8),
          Text(
            _time,
            style: const TextStyle(
              color: AppColors.homeBrownDark,
              fontWeight: FontWeight.w600,
            ),
          ),
          Container(
            width: 1,
            height: 28,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            color: AppColors.button,
          ),
          Expanded(
            child: Text(
              _listening
                  ? (_heard.isEmpty ? 'Mendengarkan...' : _heard)
                  : 'Tekan untuk merekam',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.homeBrownDark,
                fontFamily: AppFonts.garamond,
                fontSize: 14,
              ),
            ),
          ),
          Semantics(
            button: true,
            label: _listening ? 'Berhenti merekam' : 'Mulai merekam voucher',
            child: GestureDetector(
              onTap: _toggle,
              child: Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFE5574B), Color(0xFFB8342C)],
                  ),
                ),
                child: Icon(
                  _listening ? Icons.stop_rounded : Icons.mic,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _claimedBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.statusCompleted,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: AppColors.statusCompletedText),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Voucher diklaim! 🎉\nKamu mendapatkan diskon '
              '${widget.voucher.percent}% untuk pesanan ini.',
              style: const TextStyle(
                color: AppColors.statusCompletedText,
                fontWeight: FontWeight.bold,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Batang gelombang suara; bergerak saat merekam.
class _Waveform extends StatelessWidget {
  const _Waveform({required this.animation, required this.active});

  final Animation<double> animation;
  final bool active;

  static const _heights = [8.0, 16.0, 24.0, 14.0, 20.0, 10.0, 6.0];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return Row(
          children: [
            for (var i = 0; i < _heights.length; i++)
              Container(
                width: 3,
                height: active
                    ? 6 +
                          _heights[i] *
                              (0.4 +
                                  0.6 *
                                      sin(
                                        animation.value * 2 * pi + i,
                                      ).abs())
                    : _heights[i],
                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                decoration: BoxDecoration(
                  color: AppColors.homeBrownDark,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
          ],
        );
      },
    );
  }
}