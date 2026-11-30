/// Ringkasan statistik dari sekumpulan nilai bacaan.
class StatistikBacaan {
  /// Nilai terkecil.
  final double minimum;

  /// Nilai terbesar.
  final double maksimum;

  /// Rata-rata nilai.
  final double rataRata;

  /// Banyaknya bacaan.
  final int jumlah;

  const StatistikBacaan._(
    this.minimum,
    this.maksimum,
    this.rataRata,
    this.jumlah,
  );

  /// Menghitung statistik dari [nilai].
  ///
  /// Melempar [ArgumentError] jika [nilai] kosong.
  factory StatistikBacaan.dari(List<double> nilai) {
    if (nilai.isEmpty) {
      throw ArgumentError('Daftar nilai tidak boleh kosong');
    }
    final total = nilai.fold<double>(0, (jumlah, n) => jumlah + n);
    return StatistikBacaan._(
      nilai.reduce((a, b) => a < b ? a : b),
      nilai.reduce((a, b) => a > b ? a : b),
      total / nilai.length,
      nilai.length,
    );
  }

  @override
  String toString() =>
      'min ${minimum.toStringAsFixed(2)}, '
      'maks ${maksimum.toStringAsFixed(2)}, '
      'rata-rata ${rataRata.toStringAsFixed(2)} ($jumlah bacaan)';
}
