import 'package:flutter/material.dart';

import '../../../core/api_config.dart';
import '../../../core/theme/app_colors.dart';
import '../models/donasi.dart';

class DonasiCard extends StatelessWidget {
  final Donasi donation;

  const DonasiCard({super.key, required this.donation});

  Color get _statusBackground {
    switch (donation.status) {
      case 'SELESAI':
        return AppColors.statusCompleted;
      case 'DIKONFIRMASI':
        return AppColors.statusProcessing;
      default:
        return AppColors.statusPending;
    }
  }

  Color get _statusText {
    switch (donation.status) {
      case 'SELESAI':
        return AppColors.statusCompletedText;
      case 'DIKONFIRMASI':
        return AppColors.statusProcessingText;
      default:
        return AppColors.statusPendingText;
    }
  }

  Widget _placeholder() {
    return Container(
      color: AppColors.cream,
      child: const Center(
        child: Icon(Icons.checkroom_rounded, color: AppColors.button, size: 32),
      ),
    );
  }

  Widget _photo() {
    final photo = donation.photo;

    if (photo == null || photo.isEmpty) {
      return _placeholder();
    }

    final url = Uri.parse(ApiConfig.baseUrl).resolve(photo).toString();

    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => _placeholder(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final date = donation.createdAt.toLocal();

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(width: 84, height: 84, child: _photo()),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      donation.itemName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                        color: AppColors.brown,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${donation.donationTypeDisplay}'
                      ' • ${donation.quantity} pcs',
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _statusBackground,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        donation.statusDisplay,
                        style: TextStyle(
                          color: _statusText,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 26),
          Text('Kondisi: ${donation.conditionDisplay}'),
          const SizedBox(height: 6),
          Text('Lokasi: ${donation.city}'),
          const SizedBox(height: 6),
          Text(
            'Diajukan: '
            '${date.day}/${date.month}/${date.year}',
          ),
          const SizedBox(height: 10),
          Text(
            donation.description,
            style: const TextStyle(color: AppColors.brownMuted, height: 1.5),
          ),
        ],
      ),
    );
  }
}
