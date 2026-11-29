/// Tingkat kondisi kualitas air sebuah petak.
enum KondisiPetak {
  /// Semua bacaan terbaru masih dalam batas aman.
  aman('Aman', 0),

  /// Ada bacaan yang mendekati batas aman.
  waspada('Waspada', 1),

  /// Ada bacaan yang melewati batas aman.
  bahaya('Bahaya', 2);

  /// Teks untuk ditampilkan di laporan.
  final String label;

  /// Makin besar, makin buruk.
  final int tingkat;

  const KondisiPetak(this.label, this.tingkat);
}
