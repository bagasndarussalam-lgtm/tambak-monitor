import 'bacaan.dart';
import 'tambak_exception.dart';

/// Hasil membaca sekumpulan alat ukur: yang berhasil dan yang gagal.
class HasilPembacaan {
  final List<Bacaan> _berhasil = [];
  final Map<String, TambakException> _gagal = {};

  /// Bacaan yang berhasil, sesuai urutan selesai.
  List<Bacaan> get berhasil => List.unmodifiable(_berhasil);

  /// Kegagalan per id alat.
  Map<String, TambakException> get gagal => Map.unmodifiable(_gagal);

  /// Bernilai true jika ada alat yang gagal dibaca.
  bool get adaKegagalan => _gagal.isNotEmpty;

  /// Mencatat [bacaan] yang berhasil.
  void tambahBerhasil(Bacaan bacaan) => _berhasil.add(bacaan);

  /// Mencatat kegagalan alat ber-[idAlat] dengan penyebab [sebab].
  void tambahGagal(String idAlat, TambakException sebab) {
    _gagal[idAlat] = sebab;
  }
}
