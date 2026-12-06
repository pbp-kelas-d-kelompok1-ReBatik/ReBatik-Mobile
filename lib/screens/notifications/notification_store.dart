import 'dart:async';

import 'package:flutter/material.dart';

import '../../widgets/left_drawer.dart' show DrawerCounters;
import '../auth/services/auth_service.dart';
import '../batik_custom/services/batik_custom_service.dart';
import '../batik_custom/models/custom_models.dart';
import '../orders/order_stage.dart';

// Jenis notifikasi (nentuin tab & ikon).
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

  // Kunci unik biar gak dobel.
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

// Penyimpanan notifikasi di memori, angka lonceng = jumlah belum dibaca.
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

  // kunci per status server, jadi tiap perubahan status = notifikasi baru
  static String _keyFor(BatikOrder order) =>
      'order-${order.id}-${order.status.toLowerCase()}';

  static AppNotification _forOrder(
    BatikOrder order, {
    required DateTime at,
    required bool read,
  }) {
    final stage = order.stage;
    final (icon, title, message) = switch (stage) {
      OrderStage.processing => switch (order.status.toLowerCase()) {
        'pending' => (
          Icons.hourglass_empty_rounded,
          'Pesanan Menunggu Konfirmasi',
          'Pesanan ${order.code} menunggu konfirmasi dari admin.',
        ),
        'confirmed' => (
          Icons.thumb_up_alt_outlined,
          'Pesanan Dikonfirmasi',
          'Pesanan ${order.code} sudah dikonfirmasi dan segera diproses.',
        ),
        _ => (
          Icons.inventory_2_outlined,
          'Pesanan Diproses',
          'Pesanan ${order.code} sedang diproses.',
        ),
      },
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
      key: _keyFor(order),
      kind: NotificationKind.order,
      icon: icon,
      title: title,
      message: message,
      createdAt: at,
      read: read,
      orderId: order.id,
    );
  }

  // Catat notifikasi sesuai tahap pesanan, fresh = kejadian baru.
  static void recordOrder(BatikOrder order, {bool fresh = false}) {
    final n = _forOrder(order, at: DateTime.now(), read: !fresh);
    if (_has(n.key)) return;
    // Satu pesanan satu notifikasi, tahap lama diganti.
    _publish([
      for (final x in items.value)
        if (x.orderId != order.id) x,
      n,
    ]);
  }

  // Samakan notifikasi dengan daftar pesanan dari server.
  static void syncOrders(List<BatikOrder> orders) {
    final list = [...items.value];
    var changed = false;
    for (final order in orders) {
      final key = _keyFor(order);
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

  static Timer? _watch;
  static bool _watching = false;

  // Cek status pesanan tiap 30 detik, biar perubahan dari admin jadi
  // notifikasi walau user lagi di halaman lain. Aman dipanggil berkali-kali.
  static void startOrderWatch() {
    if (_watch != null) return;
    _watch = Timer.periodic(const Duration(seconds: 30), (_) => _poll());
    _poll();
  }

  static Future<void> _poll() async {
    if (_watching || !AuthSession.isLoggedIn) return;
    _watching = true;
    try {
      syncOrders(await BatikCustomService().fetchOrders());
    } catch (_) {
      // gagal sinkron, coba lagi 30 detik berikutnya
    } finally {
      _watching = false;
    }
  }

  // Dipanggil saat logout.
  static void clear() => _publish(const []);

  // Format waktu, mis. "5 menit yang lalu".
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
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${t.day} ${months[t.month - 1]}, $clock';
  }
}
