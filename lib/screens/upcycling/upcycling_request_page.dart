import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/rebatik_app_bar.dart';
import '../../core/widgets/rebatik_backdrop.dart';
import '../../widgets/rebatik_bottom_nav.dart';
import '../marketplace/widgets/async_states.dart';
import 'upcycling_request.dart';
import 'upcycling_service.dart';

class UpcyclingRequestPage extends StatefulWidget {
  const UpcyclingRequestPage({super.key, required this.requestId});

  final String requestId;

  @override
  State<UpcyclingRequestPage> createState() => _UpcyclingRequestPageState();
}

class _UpcyclingRequestPageState extends State<UpcyclingRequestPage> {
  final _service = const UpcyclingService();
  late Future<UpcyclingRequestDetail> _detail = _service.fetchRequest(
    widget.requestId,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: rebatikAppBar('Detail Permintaan'),
      bottomNavigationBar: const ReBatikBottomNav(),
      body: ReBatikBackdrop(
        child: FutureBuilder<UpcyclingRequestDetail>(
          future: _detail,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return ErrorRetry(
                message: snapshot.error.toString(),
                onRetry: () => setState(() {
                  _detail = _service.fetchRequest(widget.requestId);
                }),
              );
            }
            return _RequestDetails(detail: snapshot.requireData);
          },
        ),
      ),
    );
  }
}

class _RequestDetails extends StatelessWidget {
  const _RequestDetails({required this.detail});

  final UpcyclingRequestDetail detail;

  @override
  Widget build(BuildContext context) {
    final request = detail.request;
    final theme = Theme.of(context);
    final dates = MaterialLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  color: AppColors.upcyclingSurface,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(request.code, style: theme.textTheme.labelLarge),
                        Text(
                          request.product,
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(request.status),
                        Text('${request.fabric} · ${request.quantity} buah'),
                        Text(
                          dates.formatMediumDate(request.createdAt.toLocal()),
                        ),
                      ],
                    ),
                  ),
                ),
                if (detail.timeline.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text('Riwayat Status', style: theme.textTheme.titleLarge),
                  for (final step in detail.timeline) _StatusTile(step: step),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusTile extends StatelessWidget {
  const _StatusTile({required this.step});

  final UpcyclingStatusStep step;

  @override
  Widget build(BuildContext context) {
    final (icon, status) = switch (step.state) {
      'done' => (Icons.check_circle_outline, 'Selesai'),
      'current' => (Icons.timelapse_outlined, 'Tahap saat ini'),
      'cancelled' => (Icons.cancel_outlined, 'Berakhir'),
      _ => (Icons.radio_button_unchecked, 'Tahap berikutnya'),
    };
    final date = step.recordedAt;
    return ListTile(
      leading: Icon(icon, semanticLabel: status),
      title: Text(step.label),
      subtitle: date == null
          ? null
          : Text(
              MaterialLocalizations.of(context)
                  .formatMediumDate(date.toLocal()),
            ),
    );
  }
}
