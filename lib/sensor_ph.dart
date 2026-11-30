import 'alat_ukur.dart';
import 'bisa_dikalibrasi.dart';
import 'jenis_ukur.dart';

/// Alat ukur derajat keasaman (pH) air.
class SensorPh extends AlatUkur implements BisaDikalibrasi {
  /// Nilai yang dikembalikan sensor ini sebelum dikoreksi (simulasi).
  final double nilaiSimulasi;

  double _koreksi = 0;

  /// Membuat sensor pH dengan [id].
  SensorPh(super.id, {this.nilaiSimulasi = 8.0, super.jeda});

  @override
  JenisUkur get jenis => JenisUkur.ph;

  /// Menyesuaikan koreksi sensor agar membaca [acuan].
  ///
  /// Melempar [ArgumentError] jika [acuan] di luar rentang fisik pH.
  @override
  void kalibrasi(double acuan) {
    if (acuan < jenis.batasBawah || acuan > jenis.batasAtas) {
      throw ArgumentError.value(acuan, 'acuan', 'Di luar rentang pH');
    }
    _koreksi = acuan - nilaiSimulasi;
  }

  @override
  Future<double> bacaMentah() async {
    await tungguRespons();
    return nilaiSimulasi + _koreksi;
  }
}
