import 'alat_ukur.dart';
import 'jenis_ukur.dart';

/// Alat ukur suhu air.
class SensorSuhu extends AlatUkur {
  /// Nilai yang dikembalikan sensor ini (simulasi).
  final double nilaiSimulasi;

  /// Membuat sensor suhu dengan [id].
  SensorSuhu(super.id, {this.nilaiSimulasi = 29.0, super.jeda});

  @override
  JenisUkur get jenis => JenisUkur.suhu;

  @override
  Future<double> bacaMentah() async {
    await tungguRespons();
    return nilaiSimulasi;
  }
}
