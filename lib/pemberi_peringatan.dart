/// Kontrak pengirim peringatan kepada pengelola tambak.
abstract interface class PemberiPeringatan {
  /// Mengirim [pesan] peringatan.
  void kirim(String pesan);
}

/// Mencetak peringatan ke konsol.
class PeringatanKonsol implements PemberiPeringatan {
  @override
  void kirim(String pesan) => print('[PERINGATAN] $pesan');
}

/// Menyimpan peringatan tanpa mencetaknya.
///
/// Dipakai saat pengujian untuk memeriksa pesan yang terkirim.
class PeringatanPerekam implements PemberiPeringatan {
  /// Seluruh pesan yang pernah dikirim, sesuai urutan.
  final List<String> pesanTerkirim = [];

  @override
  void kirim(String pesan) => pesanTerkirim.add(pesan);
}
