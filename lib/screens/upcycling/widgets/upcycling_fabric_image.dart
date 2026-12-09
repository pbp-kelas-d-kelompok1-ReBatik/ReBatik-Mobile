import 'package:flutter/material.dart';

import '../../../core/api_config.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';

class UpcyclingFabricImage extends StatelessWidget {
  const UpcyclingFabricImage({required this.path, super.key});

  final String? path;

  @override
  Widget build(BuildContext context) {
    final fallback = ColoredBox(
      color: AppColors.upcyclingSoft,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Image.asset(AppAssets.thinkingMascot, fit: BoxFit.contain),
      ),
    );
    final source = Uri.tryParse(path?.trim() ?? '');
    if (source == null || source.toString().isEmpty) return fallback;
    final uri = source.hasScheme
        ? source
        : Uri.parse(ApiConfig.baseUrl).resolveUri(source);
    if ((uri.scheme != 'https' && uri.scheme != 'http') ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      return fallback;
    }
    return Image.network(
      uri.toString(),
      fit: BoxFit.cover,
      semanticLabel: 'Foto kain',
      frameBuilder: (context, child, frame, loaded) =>
          loaded || frame != null ? child : fallback,
      errorBuilder: (context, error, stackTrace) => fallback,
    );
  }
}
