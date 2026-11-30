/// Kemampuan alat ukur untuk dikalibrasi terhadap nilai acuan.
abstract interface class BisaDikalibrasi {
  /// Menyesuaikan alat agar membaca [acuan] pada kondisi saat ini.
  void kalibrasi(double acuan);
}
