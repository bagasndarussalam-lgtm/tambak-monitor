/// Komoditas budidaya beserta ambang batas kualitas airnya.
class Komoditas {
  /// Nama komoditas.
  final String nama;

  /// Oksigen terlarut minimum (mg/L).
  final double oksigenMin;

  /// Suhu aman minimum (°C).
  final double suhuMin;

  /// Suhu aman maksimum (°C).
  final double suhuMax;

  /// pH aman minimum.
  final double phMin;

  /// pH aman maksimum.
  final double phMax;

  /// Konstruktor utama; semua ambang bisa diatur.
  const Komoditas({
    required this.nama,
    required this.oksigenMin,
    this.suhuMin = 25,
    this.suhuMax = 33,
    this.phMin = 7,
    this.phMax = 9,
  });

  /// Ambang bawaan untuk udang.
  const Komoditas.udang()
    : this(
        nama: 'Udang',
        oksigenMin: 4,
        suhuMin: 26,
        suhuMax: 32,
        phMin: 7.5,
        phMax: 8.5,
      );

  /// Ambang bawaan untuk bandeng.
  const Komoditas.bandeng() : this(nama: 'Bandeng', oksigenMin: 3);
}
