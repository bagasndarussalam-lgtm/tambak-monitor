/// Jenis besaran yang bisa diukur di tambak.
enum JenisUkur {
  /// Suhu air.
  suhu('°C', -5, 60),

  /// Derajat keasaman.
  ph('', 0, 14),

  /// Oksigen terlarut.
  oksigen('mg/L', 0, 20);

  /// Satuan tampilan.
  final String satuan;

  /// Batas bawah yang masuk akal secara fisik.
  final double batasBawah;

  /// Batas atas yang masuk akal secara fisik.
  final double batasAtas;

  const JenisUkur(this.satuan, this.batasBawah, this.batasAtas);
}
