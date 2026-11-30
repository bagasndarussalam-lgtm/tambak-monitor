import 'bacaan.dart';
import 'beridentitas.dart';
import 'jenis_ukur.dart';
import 'tambak_exception.dart';

/// Dasar semua alat ukur kualitas air.
///
/// Subclass cukup menyebutkan [jenis] dan cara membaca nilai mentah lewat
/// [bacaMentah]; validasi dan penghitungan kegagalan dilakukan di sini.
abstract class AlatUkur implements Beridentitas {
  /// Jumlah kegagalan beruntun yang membuat alat ditandai bermasalah.
  static const int batasGagal = 3;

  /// Kode unik alat.
  @override
  final String id;

  /// Lama alat butuh waktu untuk merespons (disimulasikan).
  final Duration jeda;

  int _gagalBeruntun = 0;
  bool _mati = false;

  /// Membuat alat dengan [id] dan waktu respons [jeda].
  AlatUkur(this.id, {this.jeda = const Duration(milliseconds: 100)});

  /// Besaran yang diukur alat ini.
  JenisUkur get jenis;

  /// Membaca nilai mentah dari alat.
  ///
  /// Melempar [AlatTidakMeresponsException] jika alat tidak merespons.
  Future<double> bacaMentah();

  /// Jumlah kegagalan merespons berturut-turut sampai saat ini.
  int get gagalBeruntun => _gagalBeruntun;

  /// Bernilai true jika alat gagal merespons [batasGagal] kali berturut-turut.
  bool get bermasalah => _gagalBeruntun >= batasGagal;

  /// Mematikan alat (simulasi alat rusak).
  void matikan() => _mati = true;

  /// Menghidupkan kembali alat dan menghapus catatan kegagalannya.
  void hidupkan() {
    _mati = false;
    _gagalBeruntun = 0;
  }

  /// Menunggu [jeda], lalu melempar exception jika alat sedang mati.
  Future<void> tungguRespons() async {
    await Future<void>.delayed(jeda);
    if (_mati) {
      throw AlatTidakMeresponsException(id, 'Alat $id tidak merespons.');
    }
  }

  /// Membaca alat, memvalidasi nilainya, lalu mengembalikan [Bacaan].
  ///
  /// Melempar [AlatTidakMeresponsException] jika alat tidak merespons dan
  /// [BacaanDitolakException] jika nilai di luar rentang fisik.
  Future<Bacaan> baca() async {
    final double nilai;
    try {
      nilai = await bacaMentah();
    } on AlatTidakMeresponsException {
      _gagalBeruntun++;
      rethrow;
    }
    _gagalBeruntun = 0;
    if (nilai < jenis.batasBawah || nilai > jenis.batasAtas) {
      throw BacaanDitolakException(
        id,
        nilai,
        'Nilai $nilai di luar rentang fisik '
        '${jenis.batasBawah} sampai ${jenis.batasAtas}.',
      );
    }
    return Bacaan(id, jenis, nilai);
  }

  /// Seperti [baca], tetapi gagal jika tidak selesai dalam [batas].
  ///
  /// Melempar [AlatTidakMeresponsException] jika melewati [batas], dan
  /// kegagalan itu dihitung sebagai kegagalan beruntun.
  Future<Bacaan> bacaDenganBatas(Duration batas) {
    return baca().timeout(
      batas,
      onTimeout: () {
        _gagalBeruntun++;
        throw AlatTidakMeresponsException(
          id,
          'Alat $id melewati batas waktu ${batas.inMilliseconds} ms.',
        );
      },
    );
  }
}
