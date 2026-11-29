import 'aerator.dart';
import 'bacaan.dart';
import 'jenis_ukur.dart';
import 'komoditas.dart';
import 'petak_tambak.dart';
import 'pompa.dart';
import 'sensor_oksigen.dart';
import 'sensor_ph.dart';
import 'sensor_suhu.dart';
import 'tambak_exception.dart';

Future<void> main() async {
  final petak = PetakTambak('P-1', const Komoditas.udang(), luasM2: 200);
  petak.tambahAlat(SensorSuhu('SUH-1'));
  petak.tambahAlat(SensorPh('PH-1'));
  petak.tambahAlat(SensorOksigen('OKS-1'));
  final aerator = Aerator('AER-1');
  petak.tambahPeralatan(aerator);
  petak.tambahPeralatan(Pompa('POM-1'));

  try {
    petak.tambahAlat(SensorOksigen('OKS-9'));
  } on AturanBisnisException catch (e) {
    print(e);
  }

  for (final alat in petak.alat) {
    petak.terimaBacaan(await alat.baca());
  }
  print(petak);
  petak.tebarBenih(5000);
  print('Kepadatan: ${petak.kepadatan}');

  petak.terimaBacaan(Bacaan('OKS-1', JenisUkur.oksigen, 3.2));
  print(petak);
  print('Aerator aktif? ${aerator.aktif}');

  try {
    petak.tebarBenih(1000);
  } on AturanBisnisException catch (e) {
    print(e);
  }
  try {
    petak.matikanPeralatan(aerator);
  } on AturanBisnisException catch (e) {
    print(e);
  }
  try {
    petak.luasM2 = -5;
  } on ArgumentError catch (e) {
    print('Error pemrograman: ${e.message}');
  }
}
