import 'alat_ukur.dart';
import 'bacaan.dart';
import 'hasil_pembacaan.dart';
import 'tambak_exception.dart';

/// Membaca banyak alat ukur secara bersamaan dengan batas waktu.
class PembacaPetak {
  /// Batas waktu tunggu untuk setiap alat.
  final Duration batasWaktu;

  /// Membuat pembaca dengan [batasWaktu] bawaan 500 milidetik.
  PembacaPetak({this.batasWaktu = const Duration(milliseconds: 500)});

  /// Membaca semua alat di [daftar] sekaligus.
  ///
  /// Alat yang gagal atau terlalu lambat dicatat di hasil, dan tidak
  /// menghentikan pembacaan alat lain.
  Future<HasilPembacaan> bacaSemua(Iterable<AlatUkur> daftar) async {
    final hasil = HasilPembacaan();
    await Future.wait(daftar.map((alat) => _bacaSatu(alat, hasil)));
    return hasil;
  }

  Future<void> _bacaSatu(AlatUkur alat, HasilPembacaan hasil) async {
    try {
      hasil.tambahBerhasil(await alat.bacaDenganBatas(batasWaktu));
    } on TambakException catch (e) {
      hasil.tambahGagal(alat.id, e);
    }
  }

  /// Membaca [alat] terus-menerus sebanyak [jumlah] kali, tiap [interval].
  ///
  /// Pembacaan yang gagal dilewati, dan pemantauan tetap berlanjut.
  Stream<Bacaan> pantau(
    AlatUkur alat, {
    Duration interval = const Duration(milliseconds: 200),
    int jumlah = 3,
  }) async* {
    for (var i = 0; i < jumlah; i++) {
      await Future<void>.delayed(interval);
      try {
        yield await alat.bacaDenganBatas(batasWaktu);
      } on TambakException {
        // Pembacaan ini gagal; lanjut ke putaran berikutnya.
      }
    }
  }
}
