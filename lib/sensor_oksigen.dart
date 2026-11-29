import 'alat_ukur.dart';
import 'jenis_ukur.dart';

/// Alat ukur oksigen terlarut.
class SensorOksigen extends AlatUkur {
  /// Nilai yang dikembalikan sensor ini (simulasi).
  final double nilaiSimulasi;

  /// Membuat sensor oksigen dengan [id].
  SensorOksigen(super.id, {this.nilaiSimulasi = 5.5, super.jeda});

  @override
  JenisUkur get jenis => JenisUkur.oksigen;

  @override
  Future<double> bacaMentah() async {
    await tungguRespons();
    return nilaiSimulasi;
  }
}
