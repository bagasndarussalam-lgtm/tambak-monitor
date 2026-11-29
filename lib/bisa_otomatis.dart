/// Kemampuan peralatan untuk dinyalakan otomatis oleh sistem.
abstract interface class BisaOtomatis {
  /// Menyalakan peralatan secara otomatis karena [alasan].
  void nyalakanOtomatis(String alasan);
}
