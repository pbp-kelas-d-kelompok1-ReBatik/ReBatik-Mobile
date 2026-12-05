import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/primary_action_button.dart';
import '../../core/widgets/rebatik_scaffold.dart';
import 'models/custom_models.dart';
import 'style_quiz_page.dart';
import 'widgets/custom_widgets.dart';

/// Langkah 1 dari 3: memilih kategori fashion (women, men, unisex).
class FashionPreferencePage extends StatefulWidget {
  const FashionPreferencePage({super.key});

  @override
  State<FashionPreferencePage> createState() => _FashionPreferencePageState();
}

class _FashionPreferencePageState extends State<FashionPreferencePage> {
  String? _selected;

  static const _titles = {'women': 'Women', 'men': 'Men', 'unisex': 'Unisex'};
  static const _images = {
    'women': 'assets/images/custom/fashion-women.jpg',
    'men': 'assets/images/custom/fashion-men.jpg',
    'unisex': 'assets/images/custom/fashion-unisex.png',
  };

  void _next() {
    final preference = _selected;
    if (preference == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StyleQuizPage(flow: CustomFlow(preference: preference)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ReBatikScaffold(
      title: 'Batik Custom',
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const CustomHeader(
            eyebrow: 'LANGKAH 1 DARI 3',
            title: 'Pilih Kategori Fashion',
            subtitle: 'Pilih kategori outfit yang ingin kamu eksplorasi.',
          ),
          const SizedBox(height: 20),
          for (final entry in kFashionPreferences.entries) ...[
            OptionCard(
              selected: _selected == entry.key,
              onTap: () => setState(() => _selected = entry.key),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      _images[entry.key]!,
                      width: 96,
                      height: 120,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const SizedBox(
                        width: 96,
                        height: 120,
                        child: Icon(Icons.checkroom_outlined, size: 36),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _titles[entry.key]!,
                          style: const TextStyle(
                            color: AppColors.brownDark,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          entry.value,
                          style: const TextStyle(color: AppColors.brownMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
          PrimaryActionButton(
            label: 'Lanjutkan',
            trailingIcon: Icons.arrow_forward,
            expand: true,
            onPressed: _selected == null ? null : _next,
          ),
        ],
      ),
    );
  }
}
