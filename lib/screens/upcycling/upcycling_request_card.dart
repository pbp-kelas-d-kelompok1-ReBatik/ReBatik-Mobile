import 'package:flutter/material.dart';

import '../../core/api_config.dart';
import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/widgets/primary_action_button.dart';
import 'upcycling_request.dart';

class UpcyclingRequestCard extends StatelessWidget {
  const UpcyclingRequestCard({
    required this.request,
    required this.onOpen,
    super.key,
  });

  final UpcyclingRequest request;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = MaterialLocalizations.of(context)
        .formatShortDate(request.createdAt.toLocal());
    return Card(
      margin: EdgeInsets.zero,
      color: AppColors.upcyclingSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.upcyclingCardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 76,
                  height: 62,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _FabricThumbnail(path: request.fabricPhoto),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.product,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontFamily: AppFonts.garamond,
                          fontWeight: FontWeight.bold,
                          color: AppColors.brownDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _StatusBadge(request: request),
                      const SizedBox(height: 6),
                      Text(request.fabric),
                      const SizedBox(height: 4),
                      Text(
                        '${request.code} · $date',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.brownMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            PrimaryActionButton(
              label: 'Lihat Detail',
              fontSize: 14,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              trailingIcon: Icons.arrow_forward,
              expand: true,
              onPressed: onOpen,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.request});

  final UpcyclingRequest request;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (request.statusCode) {
      'COMPLETED' => (AppColors.statusCompleted, AppColors.statusCompletedText),
      'REJECTED' ||
      'CANCELLED' ||
      'EXPIRED' => (AppColors.statusCancelled, AppColors.statusCancelledText),
      'INSPECTION' ||
      'IN_PROGRESS' ||
      'READY' => (AppColors.statusProcessing, AppColors.statusProcessingText),
      _ => (AppColors.statusPending, AppColors.statusPendingText),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        request.status,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: foreground, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _FabricThumbnail extends StatelessWidget {
  const _FabricThumbnail({required this.path});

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
