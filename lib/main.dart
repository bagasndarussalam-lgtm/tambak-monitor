import 'aerator.dart';
import 'bacaan.dart';
import 'jenis_ukur.dart';
import 'komoditas.dart';
import 'laporan_tambak.dart';
import 'pembaca_petak.dart';
import 'pemberi_peringatan.dart';
import 'petak_tambak.dart';
import 'registri.dart';
import 'sensor_oksigen.dart';
import 'sensor_ph.dart';
import 'sensor_suhu.dart';
import 'tambak_exception.dart';

Future<void> main() async {
  final pembaca = PembacaPetak(batasWaktu: const Duration(milliseconds: 300));
  final pemberi = PeringatanKonsol();
  final registri = Registri<PetakTambak>();
  final p1 = PetakTambak('P-1', const Komoditas.udang(), pemberi: pemberi);
  final p2 = PetakTambak('P-2', const Komoditas.bandeng(), pemberi: pemberi);
  final p3 = PetakTambak('P-3', const Komoditas.udang(), pemberi: pemberi);

  p1.tambahAlat(SensorSuhu('SUH-1'));
  p1.tambahAlat(SensorPh('PH-1'));
  p1.tambahAlat(SensorOksigen('OKS-1'));
  p2.tambahAlat(SensorOksigen('OKS-2', nilaiSimulasi: 3.5));
  p3.tambahAlat(SensorOksigen('OKS-3', nilaiSimulasi: 2.0));

  for (final petak in [p1, p2, p3]) {
    petak.tambahPeralatan(Aerator('AER-${petak.id}'));
    registri.tambah(petak);
    final hasil = await pembaca.bacaSemua(petak.alat);
    hasil.berhasil.forEach(petak.terimaBacaan);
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

  print('--- Pembacaan serentak ---');
  final sehat = SensorOksigen('OKS-OK');
  final lambat = SensorSuhu('SUH-LAMBAT', jeda: const Duration(seconds: 1));
  final rusak = SensorPh('PH-RUSAK')..matikan();
  final stopwatch = Stopwatch()..start();
  final hasil = await pembaca.bacaSemua([sehat, lambat, rusak]);
  stopwatch.stop();
  print('Berhasil: ${hasil.berhasil.length}, gagal: ${hasil.gagal.length}');
  hasil.gagal.forEach((id, e) => print('$id -> $e'));
  print('Selesai di bawah 900 ms? ${stopwatch.elapsedMilliseconds < 900}');

  print('--- Pemantauan berkelanjutan ---');
  final pemantau = SensorOksigen('OKS-STREAM', nilaiSimulasi: 4.2);
  var nomor = 0;
  await for (final bacaan in pembaca.pantau(pemantau, jumlah: 3)) {
    nomor++;
    print('Bacaan ke-$nomor: $bacaan');
  }

  print('--- Kalibrasi ---');
  final phKalibrasi = SensorPh('PH-KAL')..kalibrasi(7.5);
  print(await phKalibrasi.baca());
}
