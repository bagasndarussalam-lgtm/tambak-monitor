import 'jenis_ukur.dart';

/// Satu catatan hasil pengukuran.
class Bacaan {
  /// Id alat ukur asal bacaan.
  final String idAlat;

  /// Jenis besaran yang diukur.
  final JenisUkur jenis;

  /// Nilai yang terbaca.
  final double nilai;

  /// Waktu bacaan dicatat.
  final DateTime waktu;

  /// Membuat bacaan yang dicatat pada saat ini.
  Bacaan(this.idAlat, this.jenis, this.nilai) : waktu = DateTime.now();

  /// Membuat bacaan dengan [waktu] yang ditentukan (berguna untuk pengujian).
  Bacaan.pada(this.idAlat, this.jenis, this.nilai, this.waktu);

  @override
  String toString() => '$idAlat: $nilai ${jenis.satuan}';
}
