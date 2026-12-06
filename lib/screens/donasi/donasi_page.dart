import 'package:flutter/material.dart';
import 'package:rebatik_mobile/widgets/rebatik_bottom_nav.dart';

import 'package:rebatik_mobile/core/theme/app_colors.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_app_bar.dart';
import 'package:rebatik_mobile/core/widgets/rebatik_backdrop.dart';
import 'package:rebatik_mobile/widgets/left_drawer.dart';

class DonasiPage extends StatelessWidget {
  const DonasiPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const ReBatikBottomNav(),
      appBar: AppBar(
        leading: const ReBatikDrawerButton(),
        title: const Text(
          'Donasi',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.marketplaceBrown,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(active: DrawerDestination.donasi),

      body: ReBatikBackdrop(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.volunteer_activism,
                  size: 90,
                  color: AppColors.marketplaceBrown,
                ),

                const SizedBox(height: 25),

                const Text(
                  'Donasi ReBatik',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.marketplaceBrownDark,
                  ),
                ),

                const SizedBox(height: 15),

                const Text(
                  'Terima kasih telah mendukung pelestarian batik Indonesia. '
                  'Halaman donasi sedang dalam tahap pengembangan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.6,
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 30),

                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                  },

                  icon: const Icon(Icons.arrow_back, color: Colors.white),

                  label: const Text(
                    'Kembali ke ReBatik',
                    style: TextStyle(color: Colors.white),
                  ),

                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.marketplaceBrown,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 25,
                      vertical: 15,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
