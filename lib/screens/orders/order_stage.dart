import '../batik_custom/models/custom_models.dart';

// Tahap pesanan yang ditampilkan di "Pesanan Saya" dan notifikasi.
enum OrderStage { processing, shipped, completed, cancelled }

extension BatikOrderStage on BatikOrder {
  // Memetakan status dari server ke empat tahap. Status yang belum dikenal
  // (mis. `pending`) dianggap masih diproses.
  OrderStage get stage {
    if (isCancelled) return OrderStage.cancelled;
    final s = status.toLowerCase();
    const done = [
      'complete',
      'done',
      'finish',
      'selesai',
      'terima',
      'delivered',
    ];
    if (done.any(s.contains)) return OrderStage.completed;
    const sent = ['ship', 'kirim', 'deliver'];
    if (sent.any(s.contains)) return OrderStage.shipped;
    return OrderStage.processing;
  }

  // Label status sesuai status di server (biar ubahan dari admin kelihatan).
  String get stageLabel => switch (stage) {
    OrderStage.processing => switch (status.toLowerCase()) {
      'pending' => 'Menunggu',
      'confirmed' => 'Dikonfirmasi',
      _ => 'Diproses',
    },
    OrderStage.shipped => 'Dikirim',
    OrderStage.completed => 'Selesai',
    OrderStage.cancelled => 'Dibatalkan',
  };
}
