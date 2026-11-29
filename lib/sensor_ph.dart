import 'alat_ukur.dart';
import 'jenis_ukur.dart';

/// Alat ukur derajat keasaman (pH) air.
class SensorPh extends AlatUkur {
  /// Nilai yang dikembalikan sensor ini (simulasi).
  final double nilaiSimulasi;

  /// Membuat sensor pH dengan [id].
  SensorPh(super.id, {this.nilaiSimulasi = 8.0, super.jeda});

  @override
  JenisUkur get jenis => JenisUkur.ph;

  @override
  Future<double> bacaMentah() async {
    await tungguRespons();
    return nilaiSimulasi;
  }
}
