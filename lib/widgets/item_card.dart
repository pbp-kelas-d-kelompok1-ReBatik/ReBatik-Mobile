import 'package:flutter/material.dart';
import 'package:rebatik_mobile/screens/batik_custom/batik_custom_page.dart';
import 'package:rebatik_mobile/screens/batik_story/batik_story_page.dart';
import 'package:rebatik_mobile/screens/donasi/donasi_page.dart';

// Model data untuk satu tombol menu di halaman utama.
class ItemHomepage {
  final String name;
  final IconData icon;
  final Color color;

  ItemHomepage(this.name, this.icon, this.color);
}

// Kartu tombol menu dengan efek sentuh (InkWell) dan SnackBar.
class ItemCard extends StatelessWidget {
  final ItemHomepage item;

  const ItemCard(this.item, {super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: item.color,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          // Menampilkan SnackBar sebagai umpan balik visual.
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text('Kamu telah menekan tombol ${item.name}!'),
              ),
            );

          // Navigasi ke halaman yang sesuai.
          if (item.name == 'Batik Story') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const BatikStoryPage()),
            );
          } else if (item.name == 'Batik Custom') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const BatikCustomPage()),
            );
          } else if (item.name == 'Donasi') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const DonasiPage()),
            );
          }
        },
        child: Container(
          padding: const EdgeInsets.all(8),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(item.icon, color: Colors.white, size: 30.0),
                const Padding(padding: EdgeInsets.all(3)),
                Text(
                  item.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
