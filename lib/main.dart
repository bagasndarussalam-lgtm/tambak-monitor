import 'aerator.dart';
import 'alat_ukur.dart';
import 'pompa.dart';
import 'sensor_oksigen.dart';
import 'sensor_ph.dart';
import 'sensor_suhu.dart';
import 'tambak_exception.dart';

Future<void> main() async {
  final daftarAlat = <AlatUkur>[
    SensorSuhu('SUH-1'),
    SensorPh('PH-1'),
    SensorOksigen('OKS-1'),
  ];
  for (final alat in daftarAlat) {
    print(await alat.baca());
  }

  final phAneh = SensorPh('PH-2', nilaiSimulasi: -3);
  try {
    await phAneh.baca();
  } on BacaanDitolakException catch (e) {
    print(e);
  }

  final oksigenMati = SensorOksigen('OKS-2')..matikan();
  for (var i = 1; i <= 3; i++) {
    try {
      await oksigenMati.baca();
    } on AlatTidakMeresponsException catch (e) {
      print('Percobaan $i gagal: $e');
    }
  }
  print('OKS-2 bermasalah? ${oksigenMati.bermasalah}');

  final aerator = Aerator('AER-1');
  final pompa = Pompa('POM-1');
  aerator.nyalakanOtomatis('Oksigen 3.2 di bawah ambang 4.0');
  pompa.nyalakan();
  pompa.matikan();
  print('Aerator aktif? ${aerator.aktif}');
  aerator.riwayat.forEach(print);
  pompa.riwayat.forEach(print);
}
