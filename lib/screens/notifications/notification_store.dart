import 'package:flutter/material.dart';

import '../../widgets/left_drawer.dart' show DrawerCounters;
import '../batik_custom/models/custom_models.dart';
import '../orders/order_stage.dart';

/// Jenis notifikasi; menentukan tab dan ikonnya.
enum NotificationKind { order, points, promo, info }

class AppNotification {
  const AppNotification({
    required this.key,
    required this.kind,
    required this.icon,
    required this.title,
    required this.message,
    required this.createdAt,
    this.read = false,
    this.orderId,
  });

  /// Kunci unik supaya notifikasi yang sama tidak tercatat dua kali.
  final String key;
  final NotificationKind kind;
  final IconData icon;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool read;
  final int? orderId;

  AppNotification copyWith({bool? read}) => AppNotification(
    key: key,
    kind: kind,
    icon: icon,
    title: title,
    message: message,
    createdAt: createdAt,
    read: read ?? this.read,
    orderId: orderId,
  );
}

/// Penyimpanan notifikasi di memori. Angka pada lonceng ([DrawerCounters.
/// notifications]) selalu mengikuti jumlah notifikasi yang belum dibaca.
/// Saat endpoint notifikasi tersedia, ganti isi store ini dengan data server.
class NotificationStore {
  NotificationStore._();

  static final ValueNotifier<List<AppNotification>> items =
      ValueNotifier<List<AppNotification>>(const []);

  static void _publish(List<AppNotification> list) {
    final sorted = [...list]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    items.value = List.unmodifiable(sorted);
    DrawerCounters.notifications.value = sorted.where((n) => !n.read).length;
  }

  static bool _has(String key) => items.value.any((n) => n.key == key);

  static void add(AppNotification notification) {
    if (_has(notification.key)) return;
    _publish([...items.value, notification]);
  }

  static AppNotification _forOrder(
    BatikOrder order, {
    required DateTime at,
    required bool read,
  }) {
    final stage = order.stage;
    final (icon, title, message) = switch (stage) {
      OrderStage.processing => (
        Icons.inventory_2_outlined,
        'Pesanan Diproses',
        'Pesanan ${order.code} sedang diproses dan akan segera dikirim.',
      ),
      OrderStage.shipped => (
        Icons.local_shipping_outlined,
        'Pesanan Dalam Pengiriman',
        'Pesanan ${order.code} sedang dalam perjalanan ke alamatmu.',
      ),
      OrderStage.completed => (
        Icons.check_circle_outline_rounded,
        'Pesanan Selesai',
        'Pesanan ${order.code} telah selesai. Terima kasih sudah memesan!',
      ),
      OrderStage.cancelled => (
        Icons.cancel_outlined,
        'Pesanan Dibatalkan',
        'Pesanan ${order.code} telah dibatalkan.',
      ),
    };
    return AppNotification(
      key: 'order-${order.id}-${stage.name}',
      kind: NotificationKind.order,
      icon: icon,
      title: title,
      message: message,
      createdAt: at,
      read: read,
      orderId: order.id,
    );
  }

  /// Mencatat notifikasi untuk tahap pesanan saat ini. [fresh] = true berarti
  /// kejadian baru (pesanan baru dibuat atau dibatalkan) sehingga belum dibaca.
  static void recordOrder(BatikOrder order, {bool fresh = false}) {
    final n = _forOrder(order, at: DateTime.now(), read: !fresh);
    if (_has(n.key)) return;
    // Satu pesanan = satu notifikasi: tahap lama diganti tahap terbaru,
    // supaya pesanan yang sudah dibatalkan tidak lagi tertulis "Diproses".
    _publish([
      for (final x in items.value)
        if (x.orderId != order.id) x,
      n,
    ]);
  }

  /// Menyelaraskan notifikasi dengan daftar pesanan dari server: perubahan
  /// tahap dianggap baru, pesanan lama (lebih dari sehari) langsung dibaca.
  static void syncOrders(List<BatikOrder> orders) {
    final list = [...items.value];
    var changed = false;
    for (final order in orders) {
      final key = 'order-${order.id}-${order.stage.name}';
      if (list.any((n) => n.key == key)) continue;
      final hadBefore = list.any((n) => n.orderId == order.id);
      list.removeWhere((n) => n.orderId == order.id);
      final created = order.createdAt;
      final recent =
          created != null && DateTime.now().difference(created).inHours < 24;
      final fresh = hadBefore || recent;
      list.add(
        _forOrder(
          order,
          at: fresh ? DateTime.now() : (created ?? DateTime.now()),
          read: !fresh,
        ),
      );
      changed = true;
    }
    if (changed) _publish(list);
  }

  static void markRead(String key) {
    _publish([
      for (final n in items.value) n.key == key ? n.copyWith(read: true) : n,
    ]);
  }

  static void markAllRead() {
    _publish([for (final n in items.value) n.copyWith(read: true)]);
  }

  /// Dipanggil saat keluar akun.
  static void clear() => _publish(const []);

  /// "5 menit yang lalu", "Kemarin, 16.42", atau "12 Des, 11.20".
  static String timeLabel(DateTime t, {DateTime? now}) {
    now ??= DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    final clock = '${two(t.hour)}.${two(t.minute)}';
    final diff = now.difference(t);
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(t.year, t.month, t.day);
    final dayGap = today.difference(day).inDays;
    if (dayGap == 0) {
      if (diff.inMinutes < 1) return 'Baru saja';
      if (diff.inMinutes < 60) return '${diff.inMinutes} menit yang lalu';
      return '${diff.inHours} jam yang lalu';
    }
    if (dayGap == 1) return 'Kemarin, $clock';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '${t.day} ${months[t.month - 1]}, $clock';
  }
}
