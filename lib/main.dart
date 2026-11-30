import 'aerator.dart';
import 'bacaan.dart';
import 'jenis_ukur.dart';
import 'komoditas.dart';
import 'laporan_tambak.dart';
import 'petak_tambak.dart';
import 'registri.dart';
import 'sensor_oksigen.dart';
import 'sensor_ph.dart';
import 'sensor_suhu.dart';
import 'tambak_exception.dart';

Future<void> main() async {
  final registri = Registri<PetakTambak>();
  final p1 = PetakTambak('P-1', const Komoditas.udang());
  final p2 = PetakTambak('P-2', const Komoditas.bandeng());
  final p3 = PetakTambak('P-3', const Komoditas.udang());

  p1.tambahAlat(SensorSuhu('SUH-1'));
  p1.tambahAlat(SensorPh('PH-1'));
  p1.tambahAlat(SensorOksigen('OKS-1'));
  p2.tambahAlat(SensorOksigen('OKS-2', nilaiSimulasi: 3.5));
  p3.tambahAlat(SensorOksigen('OKS-3', nilaiSimulasi: 2.0));

  for (final petak in [p1, p2, p3]) {
    petak.tambahPeralatan(Aerator('AER-${petak.id}'));
    registri.tambah(petak);
    for (final alat in petak.alat) {
      petak.terimaBacaan(await alat.baca());
    }
  }
  p1.terimaBacaan(Bacaan('OKS-1', JenisUkur.oksigen, 6.5));

  print('Jumlah petak: ${registri.semua.length}');
  registri.semua.forEach(print);

  final laporan = LaporanTambak();
  print('--- Perlu perhatian ---');
  laporan.perluPerhatian(registri.semua).forEach(print);
  print(laporan.ringkasan(registri.semua));

  print('--- Statistik P-1 ---');
  laporan.statistik(p1).forEach((jenis, s) => print('${jenis.name}: $s'));
  print('Komoditas: ${registri.petakan((p) => p.komoditas.nama).toSet()}');

  try {
    registri.ambil('P-9');
  } on DataTidakDitemukanException catch (e) {
    print(e);
  }
  try {
    registri.tambah(p1);
  } on IdGandaException catch (e) {
    print(e);
  }
}
