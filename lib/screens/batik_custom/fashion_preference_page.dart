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
      useGradientBackground: false,
      backgroundColor: AppColors.homeCreamLight,
      body: WizardLayout(
        bottom: PrimaryActionButton(
          label: 'Lanjutkan',
          trailingIcon: Icons.arrow_forward,
          expand: true,
          onPressed: _selected == null ? null : _next,
        ),
        children: [
          const WizardHeader(
            step: 1,
            title: 'Pilih Kategori Fashion',
            subtitle: 'Pilih kategori outfit yang ingin kamu eksplorasi.',
          ),
          const SizedBox(height: 18),
          for (final entry in kFashionPreferences.entries) ...[
            ChoiceTile(
              selected: _selected == entry.key,
              onTap: () => setState(() => _selected = entry.key),
              title: _titles[entry.key]!,
              subtitle: entry.value,
              image: Image.asset(
                _images[entry.key]!,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                errorBuilder: (context, error, stackTrace) => const ColoredBox(
                  color: AppColors.cream,
                  child: Icon(Icons.checkroom_outlined, size: 36),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
