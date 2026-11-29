/// Kemampuan mencatat riwayat peristiwa beserta waktunya.
mixin PencatatRiwayat {
  final List<String> _riwayat = [];

  /// Salinan riwayat yang tidak bisa diubah dari luar.
  List<String> get riwayat => List.unmodifiable(_riwayat);

  /// Menambahkan [catatan] ke riwayat dengan waktu saat ini.
  void catat(String catatan) {
    _riwayat.add('${DateTime.now().toIso8601String()} $catatan');
  }
}
